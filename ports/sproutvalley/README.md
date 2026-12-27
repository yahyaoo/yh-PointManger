# Sprout Valley PortMaster 端口

本 port 为 ZeFrost 的 Sprout Valley 提供安伯尼克 RG35XX Pro（魔改原厂系统）启动脚本。Sprout Valley 是 Godot 4.7.2 的 2D 像素养成游戏，玩家扮演猫 Nico，在 Ostara 岛上种植、采集、交易和建造，包含季节内容与 Friends Forever 扩展。商店地址为 https://zefrost.itch.io/sprout-valley。本仓库不附带游戏本体、PCK 或美术。

## 需要准备

- 已购买的 Sprout Valley Linux 版本 ZIP，内含 `Sprout Valley.x86_64`。
- TF1 系统卡与 TF2 游戏卡。TF1 在掌机中挂载为 `/mnt/mmc`，电脑上通常显示为 `E:`；TF2 挂载为 `/mnt/sdcard`。两张卡需同时插在掌机中，才能从 Ports 菜单启动游戏。
- Windows 电脑上的 PowerShell 7、仓库文件和可读取两张 TF 卡的读卡器。
- Godot 4.7.1 PortMaster 运行库。电脑下载运行库时需要本机 `socks5h://127.0.0.1:10808` 代理可用。
- 标准 PortMaster 若已在其 `libs` 目录中安装此 Godot 运行库，可跳过 TF1 运行库安装，不要为了本 port 重复安装。

下文 TF1/TF2 盘符、`Roms\APPS` 与 `/mnt/mmc`、`/mnt/sdcard` 路径只描述 RG35XX Pro 魔改原厂系统布局。其他固件请按其自身的卡片与 PortMaster 布局操作。

## 从零开始安装

1. **电脑**：从商店购买游戏并下载 Linux ZIP。保留原 ZIP，不要把游戏文件提交到仓库。
2. **电脑**：把游戏 ZIP、仓库和 TF2 接入电脑。确认 TF2 的盘符，例如 `F:\`。将 TF1 也接入电脑，确认它的 `Roms\APPS` 已存在，例如 `E:\Roms\APPS`。盘符只是举例，后续命令要使用实际盘符。
3. **电脑**：在仓库根目录打开 PowerShell，提取 PCK，输出放在临时目录：

   ```powershell
   pwsh -NoProfile -File tools/extract_pck.ps1 -Zip 'D:\Games\SproutValley-Linux.zip' -Out "$env:TEMP\sproutvalley.pck"
   ```

   脚本检查 Linux 文件尾部封装、PCK 的 GDPC 魔数和 format 4，并报告 PCK 引擎版本。

4. **电脑，可选美术**：仍在仓库根目录运行以下命令，把商店封面和首张静态 PNG 截图下载到被忽略的 `out\art\sproutvalley\`。美术只在本机使用，不提交到公开仓库。

   ```powershell
   pwsh -NoProfile -File tools/fetch_art.ps1 -Port sproutvalley
   ```

5. **电脑，TF1**：仍在仓库根目录配置系统卡运行库安装文件。以下命令会检查或下载 Godot 运行库，然后将运行库与掌机安装脚本复制到 TF1。将 `E:\` 改成 TF1 的实际盘符：

   ```powershell
   pwsh -NoProfile -File tools/setup_runtime_card.ps1 -Card 'E:\'
   ```

   若缓存缺失或校验不符，命令会通过本机 SOCKS5H 代理下载。Weston 运行库已随目标设备系统提供，默认不复制。

6. **电脑，TF2**：仍在仓库根目录把端口脚本和 PCK 安装到游戏卡。将 TF2 盘符与购买包路径改为实际路径：

   ```powershell
   pwsh -NoProfile -File tools/install_to_card.ps1 -Card 'F:\' -Port sproutvalley -Zip 'D:\Games\SproutValley-Linux.zip'
   ```

   每个复制文件都会比对 SHA256。PCK 会写到 TF2 的 `Roms\PORTS\sproutvalley\gamedata\sproutvalley.pck`。若已下载美术，封面和截图会复制进 `sproutvalley` 目录，封面也会复制到 `Roms\PORTS\Imgs\Sprout Valley.png`。port README 不会复制到卡上。

7. **掌机，TF1 与 TF2**：安全弹出电脑上的两张卡，同时插入掌机。TF1 是系统卡，TF2 是放置端口的游戏卡。系统中打开 APPS，运行 `PM_install_runtime.sh`。

8. **掌机**：查看 TF1 的 `Roms\APPS\pm_install_runtime.txt`。确认显示 `OK: installed` 或同尺寸的 `SKIP`。在这台设备上运行库会复制到掌机内部 `/roms/ports/PortMaster/libs`；之后启动游戏不再从 TF1 读取运行库文件。TF1 仍作为系统卡与 TF2 一起插入，以便使用系统的 Ports 菜单。

9. **掌机**：在 Ports 菜单启动 Sprout Valley。首次进入后检查画面、声音、方向、确认、返回和存档。

## 按键

PCK 的 input/ 配置同时定义了原生手柄和键盘动作。默认启动直接让 Godot 读取手柄，不运行 gptokeyb2。只有在 TF2 游戏目录新建 `force_gptokeyb2` 空文件才切换到键鼠兼容回退。

| 掌机按键 | 初始映射 | 依据或状态 |
| --- | --- | --- |
| 十字键／左摇杆 | 原生方向输入 | 对应 PCK 的方向动作 |
| A | 原生 A | 对应 `ui_accept`、`ui_interact` |
| B | 原生 B | 对应 `ui_cancel`；键盘动作是 Esc |
| X | 原生 X | 对应 `ui_inventory`；键盘动作是 I |
| Y | 原生 Y | 对应 PCK 的表情动作 |
| L1 | 原生手柄输入 | PCK 将 JoypadButton 9 绑定 `ui_pg_up`；设备反馈实体 L1 未触发标签切换 |
| R1 | 原生手柄输入 | PCK 将 JoypadButton 10 绑定 `ui_pg_down`，同时也绑定 `ui_shift` |
| L2／R2 | 原生手柄输入 | 设备反馈可用于切换标签；具体哪侧对应前/后页待复测 |
| L2（回退） | Tab | gptokeyb2 兼容配置 |
| R2（回退） | Shift | gptokeyb2 兼容配置 |
| L3（回退） | E | 对应 `ui_interact` |
| Start | 原生 Start | 对应 `ui_pause`，键盘动作是 Esc |

PCK 的 `ui_pg_up`、`ui_pg_down` 分别绑定 JoypadButton 9、10，`ui_shift` 也绑定 JoypadButton 10。RG35XX Pro 的设备反馈是实体 L1 不起作用，L2 或 R2 可以切换 tab；前进/后退方向和 L2、R2 中优先使用哪一个仍待确认。键鼠回退仍把 L1/R1 用作鼠标右/左键，未把 tab 切换映射到回退配置，因此 tab 应优先使用默认原生模式。菜单/背包的标签效果与 R1/Shift 复用仍需上机复测。

键盘 PCK 输入表中没有 M 键绑定。`ui_pause` 使用 Esc 与 Start，`ui_cancel` 使用 Esc 与 B。因此默认原生模式下 Start 触发暂停动作、B 负责取消；兼容回退中 B 与 Start 都发送 Esc。将 B 改成 M 缺少 PCK 输入动作依据。

## 修改按键

默认兼容映射文件在 TF2 `Roms\PORTS\sproutvalley\sproutvalley\sproutvalley.gptk`。复制它到同目录并命名为 `custom.gptk`，再编辑副本。只有创建 `force_gptokeyb2` 后才会加载 `custom.gptk`；重新运行电脑安装脚本不会覆盖卡上已有的自定义文件。启动日志会打印所选模式和配置路径。

| 配置项 | 作用 |
| --- | --- |
| `a`、`b`、`x`、`y`、`l1`、`l2`、`r1`、`r2`、`l3`、`r3`、`start`、`back`、`guide` | 手柄按键映射项 |
| `up`、`down`、`left`、`right` | 十字键映射项 |
| `left_analog_up`、`left_analog_down`、`left_analog_left`、`left_analog_right` | 左摇杆四方向项 |
| `left_analog`、`right_analog` | 整个摇杆映射项 |
| `right_analog_up`、`right_analog_down`、`right_analog_left`、`right_analog_right` | 右摇杆四方向项 |
| `esc`、`enter`、`space`、`tab`、`shift`、`q`、`e`、`w`、`a`、`s`、`d`、`p`、数字键、`f1`–`f12` | 已从 SPD 示例、PortMaster 文件或 gptokeyb2 字符串中确认的键盘值 |
| `mouse_left`、`mouse_right`、`mouse_movement`、`mouse_slow` | 已确认的鼠标值 |

默认模式就是 Godot 原生手柄输入，不启动 gptokeyb2。若原生输入不适用于当前环境，在 TF2 `Roms\PORTS\sproutvalley\` 下新建空文件 `force_gptokeyb2`，启动脚本会改用 `custom.gptk`（若存在）或默认 `sproutvalley.gptk`；删除该文件即可恢复原生模式。兼容配置中 X 映射 I、L3 映射 E、Start 映射 Esc，L1/R1 保留鼠标右/左键。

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
            ├── custom.gptk              # 用户自建，可选
            ├── force_gptokeyb2          # 空标记文件，可选回退开关
            ├── cover.png                # 可选，fetch_art 下载
            ├── screenshot.png           # 可选，fetch_art 下载
            ├── log.txt                 # 启动后生成
            ├── conf/                   # 游戏配置与存档
            └── gamedata/
                └── sproutvalley.pck
```

可选的 PortMaster 菜单封面路径为 `Roms\PORTS\Imgs\Sprout Valley.png`。这是待用户在设备上核实的系统约定。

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

## 已验证与未验证事项

- **已验证**：运行库中的程序名为 `/tmp/godot/godot471.aarch64`，与 `godot471.$DEVICE_ARCH` 相符。Godot 4.7.1 运行库成功加载 Godot 4.7.2 导出的 PCK，并进入 Sprout Valley 游戏界面。
- **已验证**：PCK 原生手柄输入含 tab 翻页动作；设备反馈实体 L1 不起作用，L2 或 R2 可以切换 tab。
- **未验证**：菜单/背包的完整 tab 行为、前进/后退方向、L2/R2 中优先使用哪一个、R1/Shift 复用，以及 `force_gptokeyb2` 回退模式。长时间游玩与存档也未验证。封面文件在 PortMaster 菜单 `Roms\PORTS\Imgs` 中的命名约定仍待核实。

## 失败排查

- 启动日志在 TF2 `Roms\PORTS\sproutvalley\log.txt`。检查日志末尾的 PCK、运行库挂载、渲染器和音频错误。
- 安装不上时先查看 TF1 `Roms\APPS\pm_install_runtime.txt`。`FAIL: no existing PortMaster installation with control.txt found` 表示脚本没有找到它支持的 PortMaster 路径；`FAIL: runtime directory missing` 或 `FAIL: no squashfs runtimes found` 表示 TF1 的 `APPS\pm_runtimes` 下没有可安装运行库；`FAIL: copy failed` 或 `FAIL: copied size mismatch` 表示目标目录写入或大小校验失败。标准 PortMaster 若已有 Godot 运行库，可跳过本安装脚本。
- 若 port 没出现在 Ports 菜单，确认 TF1 和 TF2 同时插入，并确认 TF2 上 `.sh` 与 `sproutvalley` 目录都在 `Roms\PORTS` 下。
- 向维护者反馈时附上 `log.txt`、`pm_install_runtime.txt`、本 port 的启动脚本与 `.gptk`、设备系统和 PortMaster 版本、复现步骤。PCK 错误还可附 PCK 文件大小和电脑端提取输出。不要发送或公开 PCK、Linux ZIP 和游戏美术。

## 商店升级后卡在加载界面

出现 `ERROR: Can't get a valid initial EGL display` 时，先看 TF2 游戏目录的 `log.txt`，确认错误来自 Weston/EGL。`PM_install_runtime.sh` 只安装运行库，不改 `mod_Ubuntu.txt` 或图形配置。

标准 PortMaster 用户应按当前固件和 PortMaster 的既有显示配置排查，无需运行 RG35XX Pro 专用的 `PM_repair.sh`。只有 RG35XX Pro 魔改 StockOS 且此前用过 PortMaster 适配版、商店更新后再次出现相同错误时，才运行该适配版中已有的 `PM_repair.sh`，确认显示配置恢复后重启。

## 更新与卸载

- **更新 port**：在电脑用较新的仓库文件再次运行 `install_to_card.ps1`，覆盖 TF2 上的启动脚本和 port 文件，再按购买包版本重新安装 PCK。若更新运行库，先在电脑运行 `get_runtime.ps1`，再运行 `setup_runtime_card.ps1 -Card 'E:\'`，将卡放回掌机并再次运行 TF1 上的安装脚本。
- **卸载 port**：关机后从 TF2 的 `Roms\PORTS` 删除 `Sprout Valley.sh` 和 `sproutvalley` 目录。
- **移除运行库**：通常无需卸载。若确定不再使用任何依赖该运行库的 port，可在掌机端移除 `/roms/ports/PortMaster/libs/godot_4.7.1.squashfs`。这不会删除 TF2 上的游戏存档。
