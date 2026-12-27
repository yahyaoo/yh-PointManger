# Sprout Valley PortMaster 端口

本 port 为 ZeFrost 的 Sprout Valley 提供安伯尼克 RG35XX Pro（魔改原厂系统）启动脚本。PCK 项目设置与场景条目表明这是 Godot 4.7.2 的 2D 游戏，游戏商店位于 https://zefrost.itch.io/sprout-valley。本仓库不附带游戏本体、PCK 或美术。

## 需要准备

- 已购买的 Sprout Valley Linux 版本 ZIP，内含 `Sprout Valley.x86_64`。
- TF1 系统卡与 TF2 游戏卡。TF1 在掌机中挂载为 `/mnt/mmc`，电脑上通常显示为 `E:`；TF2 挂载为 `/mnt/sdcard`。两张卡需同时插在掌机中，才能从 Ports 菜单启动游戏。
- Windows 电脑上的 PowerShell 7、仓库文件和可读取两张 TF 卡的读卡器。
- Godot 4.7.1 PortMaster 运行库。电脑下载运行库时需要本机 `socks5h://127.0.0.1:10808` 代理可用。

## 从零开始安装

1. **电脑**：从商店购买游戏并下载 Linux ZIP。保留原 ZIP，不要把游戏文件提交到仓库。
2. **电脑**：把游戏 ZIP、仓库和 TF2 接入电脑。确认 TF2 的盘符，例如 `F:\`。将 TF1 也接入电脑，确认它的 `Roms\APPS` 已存在，例如 `E:\Roms\APPS`。盘符只是举例，后续命令要使用实际盘符。
3. **电脑**：在仓库根目录打开 PowerShell，提取 PCK，输出放在临时目录：

   ```powershell
   pwsh -NoProfile -File tools/extract_pck.ps1 -Zip 'D:\Games\SproutValley-Linux.zip' -Out "$env:TEMP\sproutvalley.pck"
   ```

   脚本检查 Linux 文件尾部封装、PCK 的 GDPC 魔数和 format 4，并报告 PCK 引擎版本。

4. **电脑，TF1**：仍在仓库根目录配置系统卡运行库安装文件。以下命令会检查或下载 Godot 运行库，然后将运行库与掌机安装脚本复制到 TF1。将 `E:\` 改成 TF1 的实际盘符：

   ```powershell
   pwsh -NoProfile -File tools/setup_runtime_card.ps1 -Card 'E:\'
   ```

   若缓存缺失或校验不符，命令会通过本机 SOCKS5H 代理下载。Weston 运行库已随目标设备系统提供，默认不复制。

5. **电脑，TF2**：仍在仓库根目录把端口脚本和 PCK 安装到游戏卡。将 TF2 盘符与购买包路径改为实际路径：

   ```powershell
   pwsh -NoProfile -File tools/install_to_card.ps1 -Card 'F:\' -Port sproutvalley -Zip 'D:\Games\SproutValley-Linux.zip'
   ```

   每个复制文件都会比对 SHA256。PCK 会写到 TF2 的 `Roms\PORTS\sproutvalley\gamedata\sproutvalley.pck`。port README 不会复制到卡上。

6. **掌机，TF1 与 TF2**：安全弹出电脑上的两张卡，同时插入掌机。TF1 是系统卡，TF2 是放置端口的游戏卡。系统中打开 APPS，运行 `PM_install_runtime.sh`。

7. **掌机**：查看 TF1 的 `Roms\APPS\pm_install_runtime.txt`。确认显示运行库已安装或因目标文件大小相同而跳过。运行库复制到掌机内部 `/roms/ports/PortMaster/libs`，之后启动游戏不再从 TF1 读取运行库文件；TF1 仍作为系统卡与 TF2 一起插入，以便使用系统的 Ports 菜单。

8. **掌机**：在 Ports 菜单启动 Sprout Valley。首次进入后检查画面、声音、方向、确认、返回和存档。

## 按键

PCK 的 input/ 配置包含方向键与原生手柄方向事件。确认事件绑定 Enter、空格、E 和手柄 A，取消绑定 Esc 和手柄 B。port 默认用 gptokeyb 把掌机按键映射为键盘输入。

| 掌机按键 | 初始映射 | 依据或状态 |
| --- | --- | --- |
| 十字键／左摇杆 | 方向键 | 对应 PCK 的方向键事件 |
| A | Enter | 对应确认事件与手柄 A |
| B | Esc | 对应取消事件与手柄 B |
| X | Q | 操作名待游戏内核对 |
| Y | Y | 对应 PCK 的表情键，实际效果待核对 |
| L1 | Shift | 对应 PCK 的 Shift 操作，实际效果待核对 |
| Start | 无映射 | PCK 将 Esc 同时用于取消和暂停，避免 Start 在标题界面触发退出 |
| Select | 无映射 | 初始配置未分配 |

游戏 PCK 还包含原生手柄动作，但 PortMaster 下能否直接使用尚未测试。可编辑 TF2 上 `Roms\PORTS\sproutvalley\sproutvalley\sproutvalley.gptk` 调整 gptokeyb 映射。

## TF2 上的目录结构

```text
TF2 根目录/
└── Roms/
    └── PORTS/
        ├── Sprout Valley.sh
        └── sproutvalley/
            ├── port.json
            ├── gameinfo.xml
            ├── sproutvalley.md
            ├── sproutvalley.gptk
            ├── log.txt                 # 启动后生成
            ├── conf/                   # 游戏配置与存档
            └── gamedata/
                └── sproutvalley.pck
```

`install_to_card.ps1` 将启动脚本和游戏目录放入 TF2 的 `Roms\PORTS`。启动脚本根据自身所在的 TF2 路径计算游戏目录。TF1 的准备文件结构如下：

```text
TF1 根目录/
└── Roms/
    └── APPS/
        ├── PM_install_runtime.sh
        ├── pm_install_runtime.txt     # 掌机执行后生成
        └── pm_runtimes/
            └── godot_4.7.1.squashfs
```

## 未验证事项

- 尚未在 RG35XX Pro 上运行。Godot 4.7.2 导出的 PCK 能否由 Godot 4.7.1 运行库加载，尚未验证。
- 运行库中的可执行文件名按参考 port 配为 `godot471.$DEVICE_ARCH`，未能从 squashfs 内核对。
- 默认 gptokeyb 映射及原生手柄事件均待掌机实测，尤其是暂停和标题画面的取消行为。

## 失败排查

- 启动日志在 TF2 `Roms\PORTS\sproutvalley\log.txt`。检查日志末尾的 PCK、运行库挂载、渲染器和音频错误。
- 运行库安装记录在 TF1 `Roms\APPS\pm_install_runtime.txt`。确认目标 `/roms/ports/PortMaster/libs` 中存在 `godot_4.7.1.squashfs`。
- 若 port 没出现在 Ports 菜单，确认 TF1 和 TF2 同时插入，并确认 TF2 上 `.sh` 与 `sproutvalley` 目录都在 `Roms\PORTS` 下。
- 向维护者反馈时附上 `log.txt`、`pm_install_runtime.txt`、本 port 的启动脚本与 `.gptk`、设备系统和 PortMaster 版本、复现步骤。PCK 错误还可附 PCK 文件大小和电脑端提取输出。不要发送或公开 PCK、Linux ZIP 和游戏美术。

## 更新与卸载

- **更新 port**：在电脑用较新的仓库文件再次运行 `install_to_card.ps1`，覆盖 TF2 上的启动脚本和 port 文件，再按购买包版本重新安装 PCK。若更新运行库，先在电脑运行 `get_runtime.ps1`，再运行 `setup_runtime_card.ps1 -Card 'E:\'`，将卡放回掌机并再次运行 TF1 上的安装脚本。
- **卸载 port**：关机后从 TF2 的 `Roms\PORTS` 删除 `Sprout Valley.sh` 和 `sproutvalley` 目录。
- **移除运行库**：通常无需卸载。若确定不再使用任何依赖该运行库的 port，可在掌机端移除 `/roms/ports/PortMaster/libs/godot_4.7.1.squashfs`。这不会删除 TF2 上的游戏存档。
