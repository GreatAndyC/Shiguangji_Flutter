<div align="center">

<img src="assets/images/app_icon.png" alt="食光机 App icon" width="96">

# 食光机 Flutter

**AI-assisted food logging, nutrition tracking, and daily health records in a cross-platform Flutter app.**

食光机的 Flutter 实现，覆盖引导、饮食与健康记录、统计、历史和 AI 顾问界面。

![Flutter](https://img.shields.io/badge/Flutter-stable-02569B)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2)
![Stage](https://img.shields.io/badge/stage-active%20prototype-f59e0b)
![Targets](https://img.shields.io/badge/targets-iOS%20%7C%20Android-2563eb)

</div>

<table>
  <tr>
    <td><img src="docs/ui-baseline/flutter/generated/01-home-main.png" alt="食光机首页"></td>
    <td><img src="docs/ui-baseline/flutter/generated/03-main-stats.png" alt="食光机统计页"></td>
    <td><img src="docs/ui-baseline/flutter/generated/05-main-ai.png" alt="食光机 AI 顾问页"></td>
  </tr>
</table>

> [!IMPORTANT]
> 这是持续开发中的跨平台原型。核心 UI、本地记录和部分业务流程已经存在，但远程 AI、Supabase、订阅与生产发布配置仍需完成和验证，不能把当前仓库视为已上线产品。

## Current Capabilities

| 领域 | 当前实现 |
|---|---|
| Onboarding | 性别、生日、身高体重、活动水平、目标与计划生成流程 |
| Daily records | 饮食、饮水、运动和体重记录 |
| Home | 每日摘要、营养素、时间线和快速录入 |
| History & stats | 历史记录、筛选、体重与摄入趋势界面 |
| AI advisor | 顾问会话、快捷问题、授权提示和本地建议 |
| Settings | 健康、AI 服务、通用设置和关于页面 |
| Storage | Hive 本地数据与 SharedPreferences 配置 |

## Integration Status

| 集成 | 状态 |
|---|---|
| 本地 Hive 数据 | 已接入 |
| 本地规则顾问 | 已接入 |
| Supabase | 存在接口与占位配置，需要真实环境验证 |
| 火山引擎识别 | 请求签名和返回解析仍待完成，不应视为可用完成态 |
| 第三方 AI 对话 | 已有 UI、Provider 和授权边界，需按环境配置并联调 |
| In-app purchase | 已有依赖与服务层，需商店环境验证 |

## Quick Start

需要 Flutter stable 和 Dart 3：

```bash
flutter pub get
flutter run
```

指定设备：

```bash
flutter devices
flutter run -d <device-id>
```

## Configuration

仓库中的 Supabase 与远程 AI 配置不能直接用于生产。接入外部服务时：

- 使用本地或平台安全配置提供 URL、匿名 Key 和模型凭据；
- 不要把真实 Key 写入 Dart 源码或提交到 Git；
- 在发送图片、对话或健康上下文前保留清晰的用户授权；
- 分别验证开发、测试和生产环境。

## Architecture

```mermaid
flowchart TD
    UI["Screens & Widgets"] --> STATE["Riverpod ViewModels"]
    STATE --> LOCAL["Hive / Preferences"]
    STATE --> SERVICES["AI · Supabase · Purchase Services"]
    LOCAL --> MODELS["Domain Models"]
    SERVICES --> REMOTE["Optional Third-party Services"]
```

```text
lib/
  models/             饮食、运动、体重、用户与 AI 会话模型
  providers/          Riverpod providers
  viewmodels/         页面状态与业务流程
  screens/            Onboarding 和页面入口
  widgets/            首页、记录、统计和 AI 组件
  services/           本地数据、AI、Supabase 与订阅服务
  config/             设计系统、主题和路由配置
```

## Quality

快速检查：

```bash
bash scripts/qa_check.sh
```

基础 Flutter 检查：

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

完整流程见 [`docs/qa/qa-playbook.md`](docs/qa/qa-playbook.md)。UI 基线保存在 `docs/ui-baseline/`，用于跨平台视觉对照。

## Data and Privacy

- 饮食、饮水、运动和体重记录默认保存在本地 Hive；
- 启用远程 AI 后，图片、提示词或健康上下文可能发送给所选第三方服务；
- AI 页面包含授权提示，但正式发布前仍需完成端到端隐私审查；
- AI 营养估算只应作为记录辅助，不能替代医疗或营养专业意见；
- 清除、导出、云端删除和账号生命周期需要在生产发布前分别验证。

## Relationship to the Native iOS App

本仓库是食光机的 Flutter 跨平台实现，与原生 SwiftUI 版本分开维护。两者可以共享产品目标和视觉基线，但代码、数据迁移、云端配置和发布流程不能假定完全兼容。

## Roadmap

- [x] 主要页面和核心本地记录流程
- [x] 跨平台 UI 基线
- [ ] 完成可复现的远程 AI 配置
- [ ] 完成火山引擎签名与返回解析
- [ ] 验证 Supabase、订阅和账号生命周期
- [ ] 建立稳定的 Android / iOS CI
- [ ] 完成真机隐私、性能和发布测试

## License

仓库目前没有开源许可证。除非维护者另行授权，不授予复制、修改或分发项目代码与资源的权利。
