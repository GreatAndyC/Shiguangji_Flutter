# iOS 截图目录说明

本目录用于存放 `../ShiguangJi` 原生 iOS 项目的截图基线。

建议目录结构：

```text
docs/ui-baseline/ios/
  onboarding/
  main-tabs/
  subflows/
  modals-and-overlays/
```

建议命名：

```text
01-onboarding-welcome.png
02-onboarding-gender.png
03-home-top.png
04-home-middle.png
05-home-bottom.png
06-home-fab-expanded.png
07-stats-default.png
08-history-calendar.png
09-ai-consent.png
10-ai-welcome.png
11-settings-top.png
12-settings-bottom.png
```

长页面补图规则：

```text
同一个页面至少保留：
- top
- middle
- bottom

可交互状态额外保留：
- fab-expanded
- drawer-open
- consent-modal
- date-picker
- detail-sheet
```

当前状态：

- 页面清单与交互清单已整理到
  - `/Users/andycao/Documents/Project/shiguangji_flutter/docs/ios_project_architecture_and_pages.md`
- 当前已采的主页面截图：
  - `onboarding/01-onboarding-welcome.png`
  - `onboarding/02-onboarding-gender.png`
  - `onboarding/03-onboarding-birthday.png`
  - `onboarding/04-onboarding-height-weight.png`
  - `onboarding/05-onboarding-activity-level.png`
  - `onboarding/06-onboarding-goal.png`
  - `onboarding/07-onboarding-target-weight.png`
  - `onboarding/08-onboarding-result.png`
  - `onboarding/09-onboarding-speed.png`
  - `onboarding/10-onboarding-notification.png`
  - `onboarding/10-onboarding-notification-system-prompt.png`
  - `onboarding/11-onboarding-generating-start.png`
  - `onboarding/11-onboarding-generating-finished.png`
  - `onboarding/12-onboarding-complete.png`
  - `onboarding/13-onboarding-plan-summary-top.png`
  - `onboarding/13-onboarding-plan-summary-middle.png`
  - `onboarding/13-onboarding-plan-summary-bottom.png`
  - `onboarding/14-login-view-top.png`
  - `main-tabs/01-home-top.png`
  - `main-tabs/01-home-middle.png`
  - `main-tabs/01-home-bottom.png`
  - `main-tabs/01-home-fab-expanded.png`
  - `main-tabs/02-main-stats.png`
  - `main-tabs/03-main-history.png`
  - `main-tabs/04-main-ai-advisor.png`
  - `main-tabs/04-ai-after-consent.png`
  - `main-tabs/05-main-settings.png`
  - `main-tabs/05-settings-scrolled.png`
  - `subflows/02-add-record-food-tab.png`
  - `subflows/03-add-record-exercise-tab.png`
  - `subflows/04-add-record-weight-tab.png`
  - `subflows/05-add-record-water-tab.png`
  - `subflows/06-food-record-photo-picker.png`
  - `subflows/07-settings-health-top.png`
  - `subflows/07-settings-health-bottom.png`
  - `subflows/08-settings-app-settings-section.png`
  - `subflows/09-settings-apple-login-alert.png`
  - `subflows/10-settings-ai-service-top.png`
  - `subflows/11-settings-general-top.png`
  - `subflows/12-settings-about-top.png`
  - `subflows/13-settings-paywall-sheet.png`
  - `subflows/14-food-database-search-top.png`
  - `subflows/15-food-quantity-top.png`
  - `subflows/16-selected-foods-top.png`
  - `subflows/17-food-database-meals-tab-empty.png`
  - `subflows/18-create-food-sheet-top.png`
- 原生 iOS 截图仍在持续补采，未完成项见主文档第 7 节

补充规则：

- 长页面不仅要保留首屏，还要尽量补到滚动后的下半段。
- 可交互按钮要同时记录：
  - 按钮或入口名称
  - 点按后的结果类型
  - 对应状态截图
- 结果类型统一标记为：
  - `Push`
  - `Sheet`
  - `FullScreen`
  - `Drawer`
  - `Menu`
  - `System Prompt`
  - `External Link`

当前已验证的设置页交互结果：

- `通过 Apple 登录` -> `System Prompt`
- `健康信息` -> `Push`
- `AI 服务设置` -> `Push`
- `通用设置` -> `Push`
- `关于 & 帮助` -> `Push`
- `立即升级` -> `Sheet`

当前已验证的食物数据库交互结果：

- `搜索食物数据库` -> `Push`
- `餐品` 页签 -> `Tab 切换`
- `创建餐品` -> `Sheet`
- `我的食物` 页签中的 `创建食物` -> `Sheet`
- `食物列表项` -> `Push`
- `添加到列表` -> `本地状态更新`
- `已选 n 项` -> `Push`

当前已验证的引导流通知交互结果：

- 通知页 `允许` -> `System Prompt`

当前已验证的引导流账号入口结果：

- 欢迎页 `登录` -> `FullScreen`

当前已补齐的长页面滚动态：

- `OnboardingPlanSummaryView` -> `top / middle / bottom`
