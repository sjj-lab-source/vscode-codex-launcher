VS Code · Codex 本地对话按工程隔离   V2.0
======================================

适用于 Windows 本机安装版 VS Code 稳定版与 Windows PowerShell 5.1。
只在工具目录放一份 open_codex.bat。无需向工程里添加文件。
脚本只影响本次启动的进程，不会改写系统环境变量或主动复制其他工程的登录凭据。

一、安装和升级

1. 退出旧隔离窗口。升级前在本机备份旧 BAT 和
   %LOCALAPPDATA%\CodexProjects 中对应的数据目录。备份可能包含登录凭据，请妥善保管。
2. 解压后把 codex-launch 文件夹放在 D:\Tools 下。确认启动器的最终路径为
   D:\Tools\codex-launch\open_codex.bat
   如果原右键菜单已经指向此路径，只需要替换启动器，不必重新导入注册表。
3. 首次使用先打开一次普通 VS Code，安装 Codex 及所需语言包，配置自己的公共设置。
   非默认安装路径可在 BAT 顶部去掉示例 set 行前的 rem 并填入本机 Code.exe 的完整路径。
4. 可选自检。双击 check_launcher.bat。它在随机临时目录中构造数据，调用 --check，
   结束时清理自己的测试目录。正常显示三行 PASS。不启动 VS Code，不访问实际对话。
5. 新装右键菜单时，先核对 install_context_menu.reg 中两处路径，再双击导入。
   若改用别的安装目录，两处路径都要改，反斜杠写成双反斜杠。
   在工程文件夹或文件夹空白处右键，选择“用独立 Codex 环境打开”。
   Windows 11 中可在“显示更多选项”里查找。

二、保留旧工程记录

在 CMD 里进入 D:\Tools\codex-launch，再将示例路径替换为实际工程根目录。

   open_codex.bat "D:\Work\SampleApp" --check
   open_codex.bat "D:\Work\SampleApp"

--check 只查看路径和环境，不建目录、不写文件、不打开 VS Code。省略工程参数时直接运行
open_codex.bat 会打开当前目录。如需检查当前目录，使用 open_codex.bat . --check。

发现未绑定的旧目录时，先核对 Project 和 Unbound V1 data。
   1  当前路径确为原工程。沿用旧目录并新增 project.json，保留旧会话。
   2  当前路径是同名副本。另建独立目录，保留未绑定的旧目录。
   Enter  不确定就取消。不要让备份工程抢先绑定原工程的旧记录。

绑定过的原工程会沿用旧目录。同名副本使用新 ID。已混在一起的旧对话无法自动拆分。
若过去另设过 CODEX_SQLITE_HOME，请先检查旧数据库的位置。启动器不会搬迁历史数据库。

三、日常使用

每次都从工程根目录右键启动。切换到另一个工程时重新运行启动器，避免在原隔离窗口
直接打开另一个文件夹或添加无关工作区。不同根目录、改名、移动、路径别名都可能改变 ID。
用户级 settings.json、keybindings.json、tasks.json 和 snippets 每次从主环境单向复制。
主环境缺失的文件不主动删除。工程专属配置写在工程的 .vscode 目录里。
不要整目录复制 state.vscdb、globalStorage、登录凭据或其他项目的 Codex 历史。

四、排查与验收

• 数据目录为 %LOCALAPPDATA%\CodexProjects\工程ID，内含 project.json、codex 和 vscode。
  发现 V2 的 project.json 缺失、损坏或路径冲突时先停止使用并核对备份，不要直接删除数据。
• 两个同名工程分别运行 --check，核对 ID、CODEX_HOME、CODEX_SQLITE_HOME 和 User data。
  在两个窗口内各建一条不同名称的本地对话，重开后检查历史列表，再确认原工程的旧对话仍在。
• 脚本只检查工程 .codex\config.toml 和工程 CODEX_HOME\config.toml 中常见的 sqlite_home 写法。
  出现提示时先确认目标是本工程专用目录，确认后按 y。直接回车会取消。其他配置层仍可能覆盖路径。
• 退出码 0 表示已请求启动或检查完成，1 表示错误，2 表示取消，3 表示检查发现未绑定的旧数据。
  检查和自检均无法代替 VS Code、Codex 登录和真实对话的端到端测试。
• 本方案用于本地历史整理，不保证云端会话、WSL、远程扩展宿主或文件访问权限彼此隔离。
• 双击 uninstall_context_menu.reg 只移除当前用户的两处菜单，不删除工程、对话和数据目录。
