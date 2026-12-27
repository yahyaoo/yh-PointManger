# Sprout Valley 与 Kazura 的 PortMaster 适配

本仓库为两个 Godot 4 Linux 游戏提供 PortMaster 启动脚本、控制映射和安装辅助工具。游戏本体、PCK、可执行文件与美术资源均由用户从已购买的 Linux 包自行提取，本仓库不包含这些文件。

## 端口状态

| 游戏 | 状态 | 资料依据 |
| --- | --- | --- |
| Sprout Valley | 未在掌机上测试 | ZeFrost；PCK 项目设置与 input/ 项 |
| Kazura | 实验性，未在掌机上测试 | ZeFrost；PCK 项目特征及 3D 场景资源 |

## 快速开始

1. 购买游戏并下载对应 Linux ZIP。Sprout Valley 商店为 https://zefrost.itch.io/sprout-valley，Kazura 商店为 https://zefrost.itch.io/kazura。
2. 在仓库根目录运行 `pwsh -NoProfile -File tools/extract_pck.ps1 -Zip '游戏 Linux ZIP 路径' -Out '临时输出路径'`，从游戏 Linux 包中抽取 PCK。脚本校验尾部封装、GDPC 头部和 format 4。
3. 下载 Godot 4.7.1 PortMaster 运行库，按下方说明复制到 TF 卡上的 `APPS/pm_runtimes/`，运行 `PM_install_runtime.sh` 安装至掌机内部 PortMaster libs。
4. 运行 `pwsh -NoProfile -File tools/install_to_card.ps1 -Card 'E:\' -Port sproutvalley -Zip 'Sprout Valley Linux ZIP 路径'` 安装 Sprout Valley。Kazura 把 `-Port` 改为 `kazura` 并传入其 Linux ZIP。
5. 将卡放回掌机，在 PortMaster 启动游戏。也可先用 `tools/build_zip.ps1` 生成不含游戏文件的 port ZIP，再自行复制 port 包和 PCK。

安装脚本会把 PCK 命名为 `sproutvalley.pck` 或 `kazura.pck`。两款游戏都请求 Godot 4.7.1 运行库，但游戏 PCK 来自 Godot 4.7.2 导出，4.7.1 能否加载尚未验证。启动脚本使用 `godot471.$DEVICE_ARCH`，该 squashfs 内部可执行文件名尚未核对。

Kazura 的 PCK 包含 Forward Plus 项目特征、Node3D、Camera3D、MeshInstance3D 和体积雾资源。使用 OpenGL ES 3 启动时画面能否正常显示尚未验证，因此此 port 标为实验性。PCK 索引没有 input/ 项，也未发现 .NET 程序集或 C# 脚本条目，GDScript 判断为静态数据推断。

## 按键

Sprout Valley 的 PCK 输入项目明确包含方向键与手柄方向事件，确认事件对应 Enter、空格、E 和手柄 A，取消事件对应 Esc 和手柄 B。port 使用 gptokeyb 初始映射。PCK 把 Esc 用作取消和暂停，考虑到标题界面可能用它退出，Start 暂不映射。X、Y 和肩键功能需要在游戏中确认。游戏也配置了原生手柄事件，是否可直接使用尚未在设备上验证。

Kazura 没有 PCK input/ 项，暂用 WASD 移动、Enter 确认、Esc 返回、方向键映射右摇杆的试验映射。具体功能均待掌机核实。两款游戏均可通过各自 port 目录的 `.gptk` 文件调整映射。

## 运行库安装

`tools/get_runtime.ps1` 通过 `socks5h://127.0.0.1:10808` 代理下载 `godot_4.7.1.squashfs`，并按仓库内 PortMaster `ports.json` 记录校验大小和 MD5。运行库只写入被忽略的 `out/runtimes/`。Weston 运行库在目标设备已有，脚本默认不下载。

将运行库放到 TF 卡 `APPS/pm_runtimes/`，并将 `tools/device/PM_install_runtime.sh` 放入 TF 卡 `APPS/` 根目录后在掌机执行。脚本会把 `APPS/pm_runtimes/` 中的 squashfs 复制到 `/roms/ports/PortMaster/libs`。已有且大小相同的文件会跳过，结果记录在 `APPS/pm_install_runtime.txt`。这样预装运行库可绕过掌机启动 port 时不能经代理下载的限制。`godot471.$DEVICE_ARCH` 内部文件名尚未核对。

## 排查

游戏启动日志位于对应 port 目录的 `log.txt`。失败后请带回该文件、游戏对应的 `.sh` 与 `.gptk`、PortMaster 的 `control.txt`，以及运行库安装结果 `pm_install_runtime.txt`。若日志显示 PCK 无效，也请提供 PCK 的大小和 `extract_pck.ps1` 输出，不要公开分享 PCK 或游戏 ZIP。

## 版权与许可

本仓库不包含游戏文件、游戏美术、截图或封面。请自行购买游戏并只在有权使用的设备上提取数据。仓库许可证由仓库所有者决定。
