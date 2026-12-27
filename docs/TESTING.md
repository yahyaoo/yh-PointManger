# 掌机测试清单

设备为安伯尼克 RG35XX Pro 魔改原厂系统。TF1 系统卡挂载为 `/mnt/mmc`，TF2 游戏卡挂载为 `/mnt/sdcard`。从 Ports 菜单启动时，两张卡都要插在掌机里。

## 当前验证状态

- **已验证**：Sprout Valley 在设备上进入游戏界面。运行日志显示执行文件 `/tmp/godot/godot471.aarch64`，引擎首行是 `Godot Engine v4.7.1.stable`。Godot 4.7.1 运行库已加载 Godot 4.7.2 导出的 PCK。
- **未验证**：Sprout Valley 长时间游玩、存档、默认按键和 `force_gptokeyb2` 回退模式。Kazura 尚未完整运行验证，最近设备反馈为 Select+A 确认、Select+B 取消，触发来源尚未确认。PortMaster 菜单 `Roms/PORTS/Imgs/<脚本名>.png` 封面约定未验证。
- **RG35XX Pro 专用历史问题**：商店升级会覆盖 `mod_Ubuntu.txt` 中此前由 PortMaster 适配版写入的 EGL/SDL 设置，可能报 `ERROR: Can't get a valid initial EGL display` 并卡在系统加载界面。公共 `PM_install_runtime.sh` 只负责运行库，不修改显示配置；该机按下方说明用已有 `PM_repair.sh` 恢复。

## 安装与启动测试

1. 确认 TF1 与 TF2 同时插入，运行时安装结果在 TF1 `Roms/APPS/pm_install_runtime.txt`，两个 port 与各自 PCK 位于 TF2 `Roms/PORTS`。
2. 启动 Sprout Valley，记录界面出现时间、声音、按键响应和是否有错误。现有证据只覆盖进入游戏界面，不代表完整游玩已验证。
3. 实际游玩 Sprout Valley，测试原生方向、A 确认/互动、B 取消、X 库存、Start 暂停、邮箱旁互动，以及菜单/背包 tab 切换。现有设备反馈是实体 L1 不起作用、L2 或 R2 可切换；核实前进/后退方向、优先使用 L2 还是 R2，以及 R1/Shift 冲突。
4. 测试 Sprout Valley 键鼠回退：在 TF2 `Roms/PORTS/sproutvalley/` 新建空文件 `force_gptokeyb2`，启动后确认日志选择 gptokeyb2 配置。检查 A/Enter、B/Esc、X/I、L3/E、Start/Esc 与指针。删除该文件后确认恢复默认原生模式；存在 `custom.gptk` 时再确认回退读取它。
5. 启动 Kazura，检查数独主菜单、设置和指针。分别尝试移动左摇杆或右摇杆，再按 A，以及 Select+A、Select+B。当前设备反馈组合键可确认/取消，记录此行为是否仍然有效，并确认 Select 单独按下和 A/B 点击如何影响鼠标。
6. 记录 Kazura 菜单打开方式、设置入口、指针可见性与速度。不要把 Select+A/B 的来源归因于游戏或 gptokeyb，除非日志/配置能确认。
7. 下载封面后重新运行电脑端安装脚本，检查 port 目录中的 `cover.png`、`screenshot.png` 和 `Roms/PORTS/Imgs/Sprout Valley.png` / `Kazura.png` 是否复制成功。`Imgs` 路径与命名约定待设备核实。
8. 两款游戏分别退出并重新启动，确认 Weston cleanup、运行库卸载/重挂载以及 PortMaster 返回菜单正常。

## 商店升级后卡在加载界面

出现 `ERROR: Can't get a valid initial EGL display` 时先看游戏 `log.txt`，核对是否为 Weston/EGL 初始化失败。`PM_install_runtime.sh` 只安装运行库，不会改 `mod_Ubuntu.txt`。

标准 PortMaster 用户按所用固件和 PortMaster 当前显示配置排查，无需 `PM_repair.sh`。仅 RG35XX Pro 魔改 StockOS 且此前使用 PortMaster 适配版、商店更新后出现同样错误时，运行 TF1 上该适配版现有的 `PM_repair.sh`，然后重试游戏。

## 失败时带回

- 对应游戏 port 目录中的完整 `log.txt`，特别保留首条 EGL、PCK、shader、Forward Plus 错误及其上下文。
- TF1 `Roms/APPS/pm_install_runtime.txt`。
- 对应的启动脚本、默认 `.gptk` 和存在时的 `custom.gptk` 内容。
- 游戏名、失败步骤、屏幕现象、声音情况、TF1/TF2 是否同时插入、设备系统和 PortMaster 版本。
- PCK 错误时提供 PCK 字节数和电脑端提取输出，不要发送 PCK、Linux ZIP、游戏美术或封面原图。
- 安装器报告失败时，提供 TF1 `Roms/APPS/pm_install_runtime.txt`。确认日志是否提示未找到含 `control.txt` 的 PortMaster、运行库目录缺失、没有 squashfs 或复制/大小校验失败。
- RG35XX Pro 的显示修复仍失败时，提供游戏 `log.txt` 与 `PM_repair.sh` 生成的 `pm_repair.txt`，并隐藏不相关个人信息。
