# 掌机测试清单

设备为安伯尼克 RG35XX Pro 魔改原厂系统。TF1 系统卡挂载为 `/mnt/mmc`，TF2 游戏卡挂载为 `/mnt/sdcard`。从 Ports 菜单启动时，两张卡都要插在掌机里。

## 当前验证状态

- **已验证**：Sprout Valley 在设备上进入游戏界面。运行日志显示执行文件 `/tmp/godot/godot471.aarch64`，引擎首行是 `Godot Engine v4.7.1.stable`。Godot 4.7.1 运行库已加载 Godot 4.7.2 导出的 PCK。
- **未验证**：Sprout Valley 长时间游玩、存档、各项按键和原生手柄实验模式。Kazura 尚未在设备上测试。`native_pad` 与 PortMaster 菜单 `Roms/PORTS/Imgs/<脚本名>.png` 封面约定均未验证。
- **已定位并修复**：商店升级覆盖 `mod_Ubuntu.txt` 会使 Weston 使用默认 EGL/SDL 配置，可能报 `ERROR: Can't get a valid initial EGL display` 并卡在系统加载界面。TF1 的 `PM_install_runtime.sh` 现在会检测并补回显示配置。

## 安装与启动测试

1. 确认 TF1 与 TF2 同时插入，运行时安装结果在 TF1 `Roms/APPS/pm_install_runtime.txt`，两个 port 与各自 PCK 位于 TF2 `Roms/PORTS`。
2. 启动 Sprout Valley，记录界面出现时间、声音、按键响应和是否有错误。现有证据只覆盖进入游戏界面，不代表完整游玩已验证。
3. 实际游玩一段时间，测试方向移动、确认、取消、鼠标指针、R1/L1 点击和 Start 行为。检查保存、退出后重启及存档是否保留。
4. 测试 Sprout Valley 原生手柄实验模式：在 TF2 `Roms/PORTS/sproutvalley/` 新建空文件 `native_pad`，启动后检查日志是否显示跳过 gptokeyb2。删除该文件后确认恢复自定义或默认 gptokeyb2 配置。
5. 启动 Kazura，检查能否进入数独、场景与低多边形模型、灯光/雾效和性能。逐项测试左摇杆指针、右摇杆慢速、A 左键、B 右键、十字键和 Start。
6. 测试 Kazura 的 `native_pad` 标记和 `custom.gptk` 优先级。记录 native 模式下鼠标与游戏手柄是否可操作。
7. 下载封面后重新运行电脑端安装脚本，检查 port 目录中的 `cover.png`、`screenshot.png` 和 `Roms/PORTS/Imgs/Sprout Valley.png` / `Kazura.png` 是否复制成功。`Imgs` 路径与命名约定待设备核实。
8. 两款游戏分别退出并重新启动，确认 Weston cleanup、运行库卸载/重挂载以及 PortMaster 返回菜单正常。

## 商店升级后卡在加载界面

**现象**是启动一直停在系统加载界面，游戏日志出现 `ERROR: Can't get a valid initial EGL display`。PortMaster 商店升级覆盖 `/roms/ports/PortMaster/mod_Ubuntu.txt` 后，westonwrap 找不到原来配置的 `/usr/lib/libEGL.so.1` 与 `/usr/lib/libSDL2-2.0.so.0`，转而使用默认值。两卡插入掌机后，在 APPS 运行 TF1 上的 `PM_install_runtime.sh`，或运行 `PM_repair.sh`，再重新启动。检查 `pm_install_runtime.txt` 中 Weston display fix 部分的 `FIXED` 或 `ok` 结果。

## 失败时带回

- 对应游戏 port 目录中的完整 `log.txt`，特别保留首条 EGL、PCK、shader、Forward Plus 错误及其上下文。
- TF1 `Roms/APPS/pm_install_runtime.txt`。
- 对应的启动脚本、默认 `.gptk` 和存在时的 `custom.gptk` 内容。
- 游戏名、失败步骤、屏幕现象、声音情况、TF1/TF2 是否同时插入、设备系统和 PortMaster 版本。
- PCK 错误时提供 PCK 字节数和电脑端提取输出，不要发送 PCK、Linux ZIP、游戏美术或封面原图。
- 显示修复失败时，提供 `/roms/ports/PortMaster/mod_Ubuntu.txt` 中带 `PM_repair weston fix` 的相关行，并隐藏不相关个人信息。
