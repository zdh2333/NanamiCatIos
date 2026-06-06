# NanamiCat iOS 高保真原型

按 `design-taste-frontend` + `imagegen-frontend-mobile` 重设的三套视觉方向；**C 方向定稿**含 6 屏（含图片题与 Tab 总览）。

| 方向 | 文件夹 | 说明 |
|------|--------|------|
| A Native Instrument | [A-native-instrument](./A-native-instrument/) | SF Pro、系统分组、克制 Material |
| B Ink & Signal | [B-ink-signal](./B-ink-signal/) | 高对比编辑风、单一 emerald accent |
| **C Soft Geometry** | [C-soft-geometry](./C-soft-geometry/) | **定稿基线**：Soft Geometry + **Nanami 黑猫**点缀 + **Morandi 锌雾灰**色盘（SwiftUI 默认） |

## C 方向要点（2025 定稿）

- **Morandi：** 原型统一展示 **Zinc Mist（锌雾灰）** preset；设置屏可见四款 swatch（锌雾灰 / 玫瑰尘 / 鼠尾草 / 薄雾蓝）
- **黑猫：** Header 小头像、解锁庆祝、空态插图；不铺满界面
- **全页一致：** 六屏共用同一 token（canvas / accent / surface）
- **生成方式：** Figma MCP 配额耗尽，改用 `design-taste-frontend` + `imagegen-frontend-mobile` 逐屏出图

## 每套文件

| 文件 | 画面 |
|------|------|
| `*-01-game.png` | 主游戏 / 文字题棋盘 |
| `*-02-unlock.png` | 组解锁中间态（含猫庆祝） |
| `*-03-leaderboard.png` | 排行榜 |
| `*-04-settings.png` | 设置（Morandi 主题选择） |
| `C-05-image-game.png` | **C 专用** 图片题 4×4 棋盘（独立切片，不重叠） |
| `C-06-tab-overview.png` | **C 专用** 四 Tab 导航总览 |

定稿：**方向 C** + Morandi 可调主题 + 黑猫层。Token 见 [DESIGN.md](../DESIGN.md)，代码见 `AppPalette` / `AppThemeID` / `NanamiCatMascot`。
