# VS Code Codex Launcher

在 Windows 上从资源管理器打开工程，让每个工程使用独立的 Codex 本地会话目录和 VS Code 用户数据，同时共用已安装的扩展。

**V2.0** · Windows PowerShell 5.1 · VS Code 稳定版 · 中文界面

例如，`D:\Work\SampleApp` 和 `E:\Archive\SampleApp` 虽然同名，启动器会根据完整路径为它们分配不同的数据目录。打开工程时只需右键选择 **用独立 Codex 环境打开**。

## 快速开始

1. 先在常规 VS Code 中安装 Codex 扩展，配置好公共设置和需要的语言包。
2. 从 GitHub 的 **Code → Download ZIP** 下载并解压。把仓库里的 [codex-launch](codex-launch) 文件夹复制到 `D:\Tools`，确认入口是 `D:\Tools\codex-launch\open_codex.bat`。
3. 可先双击 [check_launcher.bat](codex-launch/check_launcher.bat) 自检。它在临时目录中模拟同名工程、旧版绑定和错误的路径记录，预期显示三行 `PASS`。
4. 核对 [install_context_menu.reg](codex-launch/install_context_menu.reg) 中两处脚本路径，再双击导入。若换了安装目录，请同时修改这两处路径，保留双反斜杠。
5. 右键工程根目录或目录内空白处，选择 **用独立 Codex 环境打开**。Windows 11 中可在“显示更多选项”中查找。

**切换工程时请重新运行启动器。** 在已经隔离的窗口直接打开另一个文件夹，可能会沿用上一个工程的环境。

### 通过 CMD 使用

如果不需要右键菜单，可以跳过注册表安装。将下面的示例路径替换为实际目录。

```bat
cd /d D:\Tools\codex-launch
open_codex.bat "D:\Work\SampleApp" --check
open_codex.bat "D:\Work\SampleApp"
```

`--check` 只预览目录和配置，不启动 VS Code。无参数时打开当前目录。自定义安装的 VS Code 可在 [open_codex.bat](codex-launch/open_codex.bat) 顶部设置 `CODEX_VSCODE_EXE`，填写可信的 `Code.exe` 绝对路径。

## 从 V1 升级

关闭相关窗口，在本机备份旧脚本及 `%LOCALAPPDATA%\CodexProjects` 下对应的数据目录。备份可能包含凭据，请勿提交到仓库。已有右键菜单且路径不变时，只需更新启动器。

发现尚未绑定的旧目录时，先核对 `Project` 和 `Unbound V1 data`。

| 输入 | 适用情况 | 结果 |
| --- | --- | --- |
| `1` | 当前目录是原工程 | 记录路径，继续使用原有数据 |
| `2` | 当前目录是同名副本 | 创建独立目录，把旧数据留给原工程 |
| 回车 | 无法确定归属 | 取消本次启动 |

已有混合对话无法自动拆分。原先单独设置过 `CODEX_SQLITE_HOME` 的用户请先检查数据库路径，启动器不会迁移外部数据库。

## 数据与配置

新工程 ID 由目录名和路径的 12 位短哈希组成。移动、改名或改用路径别名可能生成不同 ID。数据放在 `%LOCALAPPDATA%\CodexProjects\工程ID` 下。

| 项目 | 行为 |
| --- | --- |
| `project.json` | 校验工程 ID 与根目录。若带哈希的已有目录缺少绑定记录或记录不符，停止启动 |
| `codex\` | 将启动进程的 `CODEX_HOME` 和 `CODEX_SQLITE_HOME` 指向此处 |
| `vscode\` | 通过 `--user-data-dir` 隔离 VS Code 用户数据 |
| 主 VS Code 配置 | 每次从 `%APPDATA%\Code\User` 单向复制 `settings.json`、`keybindings.json`、`tasks.json` 和代码片段 |
| 已安装扩展 | 使用 `%USERPROFILE%\.vscode\extensions`，各工程可以分别初始化插件状态 |

隔离窗口里的同名用户设置可能在下次启动时被覆盖。公共设置在主窗口修改，工程设置放入工作区。若脚本提示 `sqlite_home` 覆盖，先确认其指向本工程专用目录。启动器只检测两份配置文件中的常见写法，其他配置层仍可能影响实际路径。

## 验证和卸载

- 在两个同名工程分别运行 `--check`，核对不同的工程 ID 和数据目录。再各建一条本地对话，关闭后从右键重新打开，确认列表符合预期。
- 退出码 `0` 表示检查完成或已发出启动请求，`1` 表示错误，`2` 表示取消，`3` 表示检查发现未绑定的旧数据。
- 双击 [uninstall_context_menu.reg](codex-launch/uninstall_context_menu.reg) 仅移除当前用户的两个菜单项。会话、工程和工具目录都保留。

本工具面向 Windows 本机安装版，便携模式会停止启动。它用于整理本地会话，不限制文件访问权限。云端对话、WSL、容器和远程扩展宿主需单独验证。已完成静态检查和目录映射模拟，Windows 上的实际登录和会话隔离仍需实机验证。
