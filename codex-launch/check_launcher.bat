@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem This optional Windows smoke test invokes --check only in a temporary directory.
set "CL_ENTRY=%~dp0open_codex.bat"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -Command ^
  "$ErrorActionPreference='Stop';" ^
  "$made=$false;" ^
  "$result=1;" ^
  "try {" ^
    "if (![IO.File]::Exists($env:CL_ENTRY)) {throw 'Keep this test next to open_codex.bat.'};" ^
    "$default=Join-Path $env:LOCALAPPDATA 'Programs\Microsoft VS Code\Code.exe';" ^
    "if (!$env:CODEX_VSCODE_EXE -and [IO.File]::Exists($default)) { $env:CODEX_VSCODE_EXE=$default };" ^
    "$tmp=Join-Path ([IO.Path]::GetTempPath()) ('CodexCheck-'+[guid]::NewGuid().ToString('N'));" ^
    "[void][IO.Directory]::CreateDirectory($tmp);" ^
    "$made=$true;" ^
    "$env:APPDATA=Join-Path $tmp 'roaming';" ^
    "$env:LOCALAPPDATA=Join-Path $tmp 'local';" ^
    "$base=Join-Path $env:LOCALAPPDATA 'CodexProjects';" ^
    "$a=Join-Path $tmp ('A & B [1] '+[char]0x6D4B+[char]0x8BD5+'\Board');" ^
    "$b=Join-Path $tmp 'other root\Board';" ^
    "foreach ($dir in @($a,$b,$env:LOCALAPPDATA,(Join-Path $env:APPDATA 'Code\User'))) { [void][IO.Directory]::CreateDirectory($dir) };" ^
    "function Probe($folder,$expected) {" ^
      "$ErrorActionPreference='Continue';" ^
      "$msg= & $env:CL_ENTRY $folder '--check' 2>&1;" ^
      "$rc=$LASTEXITCODE;" ^
      "if ($rc -ne $expected) {throw ('Unexpected exit '+$rc+', expected '+$expected+': '+($msg -join ' '))};" ^
      "return ($msg -join ' ');" ^
    "};" ^
    "function GetId($folder) {" ^
      "$log=Probe $folder 0;" ^
      "if ($log -notmatch 'ID:\s+(Board(?:_[0-9a-f]{12})?)\s') {throw ('Missing ID: '+$log)};" ^
      "return $Matches[1];" ^
    "};" ^
    "$idA=GetId $a;" ^
    "$idB=GetId $b;" ^
    "if ($idA -eq $idB -or $idA -ne (GetId $a) -or [IO.Directory]::Exists($base)) {throw 'ID collision, unstable ID, or check mode wrote data'};" ^
    "Write-Host 'PASS  Different roots, special characters, stable ID, read-only check';" ^
    "$old=Join-Path $base 'Board';" ^
    "[void][IO.Directory]::CreateDirectory((Join-Path $old 'codex'));" ^
    "$pending=Probe $a 3;" ^
    "if ($pending -notmatch 'Pending choice' -or [IO.File]::Exists((Join-Path $old 'project.json'))) {throw 'Unexpected legacy binding'};" ^
    "$record=@{version=2; id='Board'; root=$a} | ConvertTo-Json;" ^
    "[IO.File]::WriteAllText((Join-Path $old 'project.json'),$record);" ^
    "if ((GetId $a) -ne 'Board' -or (GetId $b) -ne $idB) {throw 'V1 routing failed'};" ^
    "Write-Host 'PASS  Unbound V1, bound V1, same-name copy';" ^
    "$new=Join-Path $base $idB;" ^
    "[void][IO.Directory]::CreateDirectory($new);" ^
    "$bad=Probe $b 1;" ^
    "if ($bad -notmatch 'project.json') {throw 'Missing marker was ignored'};" ^
    "$record=@{version=2; id=$idB; root=$a} | ConvertTo-Json;" ^
    "[IO.File]::WriteAllText((Join-Path $new 'project.json'),$record);" ^
    "$bad=Probe $b 1;" ^
    "if ($bad -notmatch 'project.json') {throw 'Wrong owner was ignored'};" ^
    "$record=@{version=2; id=$idB; root=$b} | ConvertTo-Json;" ^
    "[IO.File]::WriteAllText((Join-Path $new 'project.json'),$record);" ^
    "if ((GetId $b) -ne $idB) {throw 'V2 routing failed'};" ^
    "Write-Host 'PASS  Missing, mismatched, and valid V2 project.json';" ^
    "$result=0;" ^
  "} catch { [Console]::Error.WriteLine('[FAIL] '+$_.Exception.Message) }" ^
  "finally { if ($made) { [IO.Directory]::Delete($tmp,$true) } };" ^
  "exit $result"
set "CL_RC=%ERRORLEVEL%"
pause
exit /b %CL_RC%
