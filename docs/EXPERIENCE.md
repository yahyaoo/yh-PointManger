# 踩坑记录与经验

本文记录把 Godot 4 游戏移植到安伯尼克 RG35XX Pro（魔改原厂系统，PortMaster 适配版 2026-05-10-1332-MOD）时遇到的问题。每条标明依据：**已验证**是在掌机上看到了结果，**推断**是从脚本或日志读出来的，没有单独验证。

## 1. 这台机器的特点

- 屏幕 640x480，内存约 1 GB，系统是 Ubuntu 22.04 风格的魔改系统，内核 4.9.170。
- 没有 `/dev/dri`，显示走 Mali 的 fbdev（已验证：`/dev/fb0` 和 `/dev/mali0` 存在，`/sys/class/drm` 不存在）。标准 Weston 靠 DRM 出画面，所以 Weston 类 port 默认会失败。
- PortMaster 本体和运行库在掌机内部 `/roms/ports/PortMaster`，电脑看不到；TF1（系统卡）挂载 `/mnt/mmc`，TF2 挂载 `/mnt/sdcard`。游戏目录按启动脚本所在的卡计算（已验证：游戏装在 TF2 能启动）。
- 掌机直连 GitHub 会失败（已验证返回 403）。PortMaster 商店入口脚本启动了 xray 代理，但 port 启动脚本里的运行库下载（`harbourmaster runtime_check`）没有代理（推断，来自脚本）。所以运行库要提前装好。

## 2. Weston/Godot 类 port 的显示修复

- **现象**：游戏启动后一直停在系统的“加载中”界面。日志（`Roms\PORTS\<游戏>\log.txt` 和 `conf\godot\app_userdata\<游戏>\logs\godot.log`）里有 `ERROR: Can't get a valid initial EGL display`。
- **原因**：`westonwrap.sh` 里 `CRUSTY_LIBEGL` 取到的是 `/lib/aarch64-linux-gnu/libEGL.so`（glvnd 版），`CRUSTY_LIBSDL` 取到的是别的库，都不是这台机器 Mali 用的那份。
- **做法**：让它们指向系统自带的 Mali 版：`CRUSTY_LIBEGL=/usr/lib/libEGL.so.1`、`CRUSTY_LIBSDL=/usr/lib/libSDL2-2.0.so.0`，写进 `/roms/ports/PortMaster/mod_Ubuntu.txt` 末尾。所有 port 的 `westonwrap.sh` 都会读这个文件，不用逐个改游戏脚本。（已验证：先用独立测试脚本在 Shattered Pixel Dungeon 上找到这组变量，再写进 mod_Ubuntu.txt 后，Sprout Valley 进入游戏界面。）
- **商店升级会覆盖这个文件**（已验证：Sprout Valley 第一次启动卡住，升级过商店且没重新写入）。这是 RG35XX Pro 魔改 StockOS 且使用 PortMaster 适配版时的显示修复。更新后在 TF1 运行适配版仓库现有的 `PM_repair.sh`，恢复 `mod_Ubuntu.txt` 中原先的两项设置。当前仓库的公共 `PM_install_runtime.sh` 只安装运行库，不改 `mod_Ubuntu.txt`；标准 PortMaster 用户按所用固件的显示配置排查，无需运行 RG35XX Pro 专用修复脚本。
- 掌机上 `pm_platform_helper` 会创建假的 `/dev/dri/card0`，但 Sprout Valley 的日志里仍然出现 `libdrm.so` 找不到的提示。这个提示在两个 port 上都出现过，游戏仍能进入界面，**我没有确认它有没有影响**。

## 3. Godot 版本与运行库

- PortMaster 的 Godot 运行库只有 4.7.1，游戏是 4.7.2 导出的。**已验证**：4.7.2 的 pck 能被 4.7.1 运行库加载并进入 Sprout Valley 游戏界面。没有验证长时间游玩和存档。
- 运行库里的可执行文件名是 `godot471.$DEVICE_ARCH`（已验证：日志里是 `/tmp/godot/godot471.aarch64`，`godot.log` 首行是 Godot 4.7.1）。
- Linux 包里只有一个 x86_64 的可执行文件，pck 嵌在文件尾部：最后 12 字节是 8 字节 pck 大小加 `GDPC`，pck 起点等于文件长度减 12 减 pck 大小。`tools/extract_pck.ps1` 就是这样抽出来的。

## 4. 移植流程里学到的

1. **先读商店页面，再下结论。** 我最初只看 pck 里的场景节点（有 Node3D、Camera3D），把 Kazura 写成“3D 园艺建造”，实际是低多边形的数独游戏，用鼠标或触控操作。pck 里没有 `input/` 动作也是这个原因。页面上的标签和描述比反推可靠。
2. **区分设备适配和公共安装流程。** EGL/SDL 的全局覆盖只适用于这台无 `/dev/dri` 的 RG35XX Pro 魔改系统，应由该适配版的恢复工具管理。公共运行库安装器只根据已有 `control.txt` 定位 PortMaster 并复制运行库，不替标准系统改写图形配置。
3. **看日志，不凭印象。** 每次失败先读 `log.txt` 和 `godot.log`，不要先改脚本。
4. **按键映射有一个已验证的参考。** Shattered Pixel Dungeon 的 `.gptk` 在这台机器上能用（gptokeyb2、右摇杆控制鼠标、R1/L1 点击）。本仓库的默认映射参照它的语法。Start 映射成 Esc 在 Shattered Pixel Dungeon 的标题画面会直接退出游戏（已验证），所以默认不映射 Start，除非确认游戏里 Esc 只是暂停。
5. **映射要能让用户改。** 在 port 目录放 `custom.gptk` 就会代替默认映射，重新运行安装脚本不会覆盖它。需要试原生手柄时，建一个空文件 `native_pad`，启动脚本就不启动 gptokeyb2（实验，未验证）。
6. **封面不进公开仓库。** 游戏美术有版权，用 `tools/fetch_art.ps1` 从商店页面下载到本地，安装时复制到卡里。

## 5. 文件和工具的坑

- 卡上的 `.sh` 必须是 LF 换行。Windows 上用 git 克隆会把文件改成 CRLF，所以仓库有 `.gitattributes` 固定 LF。
- `pwsh -File x.ps1 -Name a,b` 会把逗号当成一个字符串，传多个值要用 `pwsh -Command "& .\x.ps1 -Name a,b"`。
- GitHub 的细粒度令牌创建时，**Repository permissions 里 Contents 默认是 No access**，要改成 Read and write 才能推送。症状是令牌能读仓库、推送返回 403、API 报 `Resource not accessible by personal access token`。令牌不要写进文件，用完到 GitHub 撤销。
- 公开仓库的提交邮箱用 GitHub 的 noreply 地址，不要用真实邮箱。
- 强制关机会让掌机内部的 PortMaster 配置文件变成 0 字节（已发生过一次）。商店升级和下载期间不要强制关机；出了问题先运行恢复脚本。

## 6. 还没验证的

- Kazura 在掌机上的启动和显示（3D，GLES3 兼容渲染器下是否正常）。
- 两个游戏的长时间游玩、存档、退出后再次启动。
- `native_pad` 原生手柄模式，以及默认按键映射是否顺手。
- 封面在掌机系统菜单里的显示位置。
