@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Codex launcher V2.0 for Windows. Run: open_codex.bat "D:\Project" [--check]
set "CL_ROOT=%~f1"
if not defined CL_ROOT set "CL_ROOT=%CD%"
set "CL_MODE=%~2"
set "CL_EXTRA=%~3"
rem Optional custom VS Code location (uncomment and edit the next line).
rem set "CODEX_VSCODE_EXE=D:\Apps\Microsoft VS Code\Code.exe"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -Command ^
  "$ErrorActionPreference='Stop';" ^
  "try {" ^
    "$check=$env:CL_MODE -eq '--check';" ^
    "if (($env:CL_MODE -and !$check) -or $env:CL_EXTRA) {throw 'Usage: open_codex.bat [folder] [--check]'};" ^
    "$item=Get-Item -LiteralPath $env:CL_ROOT -Force;" ^
    "if (!$item.PSIsContainer -or !$item.Parent) {throw 'Select a project folder, not a drive root.'};" ^
    "$root=$item.FullName.TrimEnd([char]92);" ^
    "$name=[IO.Path]::GetFileName($root);" ^
    "$base=Join-Path $env:LOCALAPPDATA 'CodexProjects';" ^
    "$sha=[Security.Cryptography.SHA256]::Create();" ^
    "try { $digest=$sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($root.ToUpperInvariant())) } finally { $sha.Dispose() };" ^
    "$hash=[BitConverter]::ToString($digest,0,6).Replace('-','').ToLowerInvariant();" ^
    "$old=Join-Path $base $name;" ^
    "$fresh=Join-Path $base ($name+'_'+$hash);" ^
    "function Owner($dir) {" ^
      "$file=Join-Path $dir 'project.json';" ^
      "if (![IO.File]::Exists($file)) {return};" ^
      "$m=[IO.File]::ReadAllText($file) | ConvertFrom-Json;" ^
      "if ($m.version -ne 2 -or $m.id -isnot [string] -or $m.id -ne [IO.Path]::GetFileName($dir) -or $m.root -isnot [string] -or ![IO.Path]::IsPathRooted($m.root)) {" ^
        "throw ('Invalid project.json: '+$file);" ^
      "};" ^
      "return $m.root;" ^
    "};" ^
    "$master=Join-Path $env:APPDATA 'Code\User';" ^
    "$ext=Join-Path $env:USERPROFILE '.vscode\extensions';" ^
    "if (![IO.Directory]::Exists($master)) {throw ('Open regular VS Code first: '+$master)};" ^
    "$exe=$env:CODEX_VSCODE_EXE;" ^
    "if (!$exe) {" ^
      "$paths=@(" ^
        "$env:LOCALAPPDATA+'\Programs\Microsoft VS Code\Code.exe';" ^
        "$env:ProgramFiles+'\Microsoft VS Code\Code.exe';" ^
        "${env:ProgramFiles(x86)}+'\Microsoft VS Code\Code.exe'" ^
      ");" ^
      "$exe=$paths | Where-Object { [IO.File]::Exists($_) } | Select-Object -First 1;" ^
    "};" ^
    "if (!$exe -or $exe -notmatch '^[A-Za-z]:\\' -or ![IO.File]::Exists($exe) -or [IO.Path]::GetFileName($exe) -ne 'Code.exe') {" ^
      "throw 'Set CODEX_VSCODE_EXE to the full installed Code.exe path.';" ^
    "};" ^
    "$bin=[IO.Path]::GetDirectoryName($exe);" ^
    "if ($env:VSCODE_PORTABLE -or [IO.Directory]::Exists((Join-Path $bin 'data'))) {throw 'Portable VS Code can override isolated data paths.'};" ^
    "$data=$fresh;" ^
    "$newOwner=Owner $fresh;" ^
    "$oldOwner=Owner $old;" ^
    "Write-Host 'Project:' $root;" ^
    "if ([IO.Directory]::Exists($fresh)) {" ^
      "if (!$newOwner -or $newOwner -ne $root) {throw ('Missing or mismatched project.json: '+$fresh)};" ^
      "if ($oldOwner -eq $root) {throw 'Two bindings for this project. Check project.json files.'};" ^
    "} elseif ($oldOwner -eq $root) {" ^
      "$data=$old;" ^
    "} elseif (!$oldOwner -and [IO.Directory]::Exists($old)) {" ^
      "Write-Host 'Unbound V1 data:' $old;" ^
      "Write-Host 'New V2 folder:' $fresh;" ^
      "if ($check) {Write-Host 'Pending choice. No changes.'; exit 3};" ^
      "$reply=Read-Host '1 = bind V1 to this project, 2 = create separate V2, Enter = cancel';" ^
      "if ($reply -eq '1') {" ^
        "if (![IO.Directory]::Exists((Join-Path $old 'codex')) -and ![IO.Directory]::Exists((Join-Path $old 'vscode'))) {" ^
          "throw 'No V1 codex or vscode subdirectory. Inspect this folder before binding.';" ^
        "};" ^
        "$data=$old;" ^
      "} elseif ($reply -ne '2') {exit 2};" ^
    "};" ^
    "$id=[IO.Path]::GetFileName($data);" ^
    "$env:CODEX_HOME=Join-Path $data 'codex';" ^
    "$env:CODEX_SQLITE_HOME=$env:CODEX_HOME;" ^
    "$vs=Join-Path $data 'vscode';" ^
    "$user=Join-Path $vs 'User';" ^
    "Write-Host 'ID:' $id;" ^
    "Write-Host 'CODEX_HOME:' $env:CODEX_HOME;" ^
    "Write-Host 'CODEX_SQLITE_HOME:' $env:CODEX_SQLITE_HOME;" ^
    "Write-Host 'User data:' $vs;" ^
    "Write-Host 'VS Code:' $exe;" ^
    "foreach ($cfg in @((Join-Path $env:CODEX_HOME 'config.toml'),(Join-Path $root '.codex\config.toml'))) {" ^
      "if ([IO.File]::Exists($cfg) -and (Select-String -LiteralPath $cfg -Pattern '^\s*sqlite_home\s*=' -Quiet)) {" ^
        "Write-Warning ('Check sqlite_home before starting: '+$cfg);" ^
        "if (!$check -and (Read-Host 'Is the SQLite path private to this project? [y/N]') -ne 'y') {exit 2};" ^
      "};" ^
    "};" ^
    "if ($check) {Write-Host 'Check only. No changes.'; exit 0};" ^
    "[void][IO.Directory]::CreateDirectory($data);" ^
    "$meta=Join-Path $data 'project.json';" ^
    "if (($data -eq $fresh -and !$newOwner) -or ($data -eq $old -and !$oldOwner)) {" ^
      "$tmp=$meta+'.'+[guid]::NewGuid().ToString('N')+'.tmp';" ^
      "$json=@{version=2; id=$id; root=$root} | ConvertTo-Json;" ^
      "try {" ^
        "[IO.File]::WriteAllText($tmp,$json);" ^
        "[IO.File]::Move($tmp,$meta);" ^
      "} finally {" ^
        "if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) };" ^
      "};" ^
    "};" ^
    "if ((Owner $data) -ne $root) {throw 'Project binding changed. Stopping.'};" ^
    "[void][IO.Directory]::CreateDirectory($env:CODEX_HOME);" ^
    "[void][IO.Directory]::CreateDirectory($user);" ^
    "foreach ($file in 'settings.json','keybindings.json','tasks.json') {" ^
      "$src=Join-Path $master $file;" ^
      "if ([IO.File]::Exists($src)) { [IO.File]::Copy($src,(Join-Path $user $file),$true) };" ^
    "};" ^
    "$snips=Join-Path $master 'snippets';" ^
    "if ([IO.Directory]::Exists($snips)) {" ^
      "& (Join-Path $env:SystemRoot 'System32\robocopy.exe') $snips (Join-Path $user 'snippets') /E /XJ /R:1 /W:1 /NFL /NDL /NJH /NJS /NP;" ^
      "if ($LASTEXITCODE -ge 8) {throw ('Robocopy failed: '+$LASTEXITCODE)};" ^
    "};" ^
    "$q=[char]34;" ^
    "$line='--user-data-dir '+$q+$vs+$q+' --extensions-dir '+$q+$ext+$q+' --locale zh-cn --new-window '+$q+$root+$q;" ^
    "Start-Process -FilePath $exe -ArgumentList $line -WorkingDirectory $bin;" ^
    "exit 0;" ^
  "} catch { [Console]::Error.WriteLine('[ERROR] '+$_.Exception.Message); exit 1 }"
set "CL_RC=%ERRORLEVEL%"
if not "%CL_RC%"=="0" if not "%CL_RC%"=="2" if /i not "%CL_MODE%"=="--check" pause
exit /b %CL_RC%
