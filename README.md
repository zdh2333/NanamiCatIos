# NanamiCatIos

NanamiCat 原生 iOS 客户端（SwiftUI），对接 [nanamicat.com](https://nanamicat.com) 后端。

## 打开项目

```bash
open NanamiCat-iOS/NanamiCat.xcodeproj
```

新增 Swift 或资源文件后，重新生成 Xcode 工程：

```bash
python3 NanamiCat-iOS/generate_xcodeproj.py
```

## 要求

- Xcode 16+
- iOS 17+
- 后端：`https://nanamicat.com`

## 目录结构

- `NanamiCat-iOS/NanamiCat/App` — 入口与 Tab 壳
- `NanamiCat-iOS/NanamiCat/Features` — 游戏、排行榜、贡献、设置
- `NanamiCat-iOS/NanamiCat/Core` — 谜题引擎、API、持久化
- `NanamiCat-iOS/NanamiCat/DesignSystem` — 配色、触觉、文案
- `NanamiCat-iOS/NanamiCat/Resources` — `puzzle-data.json`、奖励图、赞助图

## 文档

- [docs/ios-requirements.md](docs/ios-requirements.md)
- [docs/DESIGN.md](docs/DESIGN.md)
- [docs/puzzle-port-spec.md](docs/puzzle-port-spec.md)
- 原型图：[docs/prototypes/](docs/prototypes/)

## 同步谜题数据

Web 端 `src/main.jsx` 题库变更后：

```bash
node scripts/export-puzzle-data.mjs
node scripts/export-puzzle-port-spec.mjs
python3 NanamiCat-iOS/generate_xcodeproj.py
```

## TestFlight 清单

- [ ] 在 Xcode 签名中设置 Development Team
- [ ] 配置 Assets.xcassets App Icon
- [ ] App Store Connect 填写隐私政策 URL
- [ ] 使用 Soft Geometry（方向 C）或选定设计截屏
