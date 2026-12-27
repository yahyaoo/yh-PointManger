## 说明

PCK 的项目特征包含 Godot 4.7 和 Forward Plus 字样，并含 Node3D、Camera3D、MeshInstance3D 资源。未发现 .NET 程序集或 C# 脚本条目，因此判断为 GDScript 项目，这是基于导出 PCK 条目的推断。PCK 没有 input/ 项，无法据此核实按键。

此端口实验性地使用 OpenGL ES 3 兼容渲染器。PCK 的 Forward Plus 特征与 3D 灯光、体积雾资源带来兼容风险，能否正常显示尚未验证。

## 按键

PCK 未包含 input/ 项。以下是待掌机核对的初始控制映射。

| 按键 | 操作 |
| --- | --- |
| 十字键／左摇杆 | 移动／导航（推断） |
| A | 确认／互动（推断） |
| B | 返回（推断） |
| Start | 暂停（推断） |
| 右摇杆 | 视角（推断） |

Start 不映射到 Esc，避免标题画面触发退出。运行后可在设置菜单核对实际按键。
