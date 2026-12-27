# Sprout Valley 与 Kazura 的 PortMaster 适配

本仓库为 Sprout Valley 和 Kazura 提供 PortMaster 端口、按键配置及辅助脚本。游戏是 ZeFrost 发布的 Godot 游戏。仓库不含付费游戏本体、PCK、可执行文件或游戏美术。

## 端口状态

| 游戏 | 作者 | 状态 | 静态资料 |
| --- | --- | --- | --- |
| Sprout Valley | ZeFrost | 已进入游戏界面；长时间游玩等未验证 | Godot 4.7.2；2D 像素养成；PCK 含 input/ 项 |
| Kazura | ZeFrost | 实验性，未在掌机上测试 | Godot 4.7.2；低多边形 3D 数独；Forward Plus 项目特征 |

## 仓库目录

- `ports/sproutvalley/`：Sprout Valley 启动脚本、PortMaster 元数据和说明。[完整安装与测试说明](ports/sproutvalley/README.md)
- `ports/kazura/`：Kazura 启动脚本、PortMaster 元数据和说明。[完整安装与测试说明](ports/kazura/README.md)
- `tools/`：PCK 提取、端口安装、运行库准备、验收和打包脚本。
- `tools/device/`：在掌机运行的 PortMaster 运行库安装脚本。
- `docs/TESTING.md`：掌机测试清单与失败信息收集说明。

踩坑记录：[docs/EXPERIENCE.md](docs/EXPERIENCE.md)

仓库许可证由仓库所有者决定。
