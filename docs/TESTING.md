# 掌机测试清单

当前两个端口均未在掌机上测试。请使用安伯尼克 RG35XX Pro 魔改原厂系统，记录 PortMaster 版本、TF 卡挂载路径和测试日期。

## 安装前

1. 确认两个游戏 PCK 已从各自购买的 Linux ZIP 抽取，文件名分别为 `sproutvalley.pck` 和 `kazura.pck`。
2. 确认 `godot_4.7.1.squashfs` 已安装到 `/roms/ports/PortMaster/libs`，并查看 APPS 脚本生成的 `pm_install_runtime.txt`。
3. 在 PortMaster 菜单启动 Sprout Valley，确认窗口出现、声音正常、方向移动、确认、取消和暂停可用。
4. 退出后重启 Sprout Valley，确认存档目录可写且保存数据仍在。
5. 启动 Kazura，确认是否能进入游戏、3D 场景是否完整显示、灯光/雾效是否异常、是否有崩溃或性能问题。
6. 检查 Kazura 的方向、确认、返回、暂停和视角控制，并记录实际按键。
7. 两款游戏分别退出并再次启动，检查 PortMaster 能否正常收尾并重新挂载运行库。

## 失败时带回

- 对应游戏 port 目录中的完整 `log.txt`。
- 对应的启动脚本与 `.gptk` 文件，以及 `pm_install_runtime.txt`。
- PortMaster `control.txt` 中的设备、挂载和运行库相关信息，移除个人路径或敏感内容后再提供。
- 游戏名、失败步骤、屏幕现象、是否有声音、设备系统与 PortMaster 版本。
- 若提示 PCK 无效，提供 PCK 文件大小和电脑端 `extract_pck.ps1` 校验输出，不要发送 PCK、Linux ZIP 或游戏美术。
- 若 Kazura 黑屏或画面异常，提供 `log.txt` 中渲染器、shader、Forward Plus 相关完整错误上下文。
