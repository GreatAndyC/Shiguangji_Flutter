# 食光机 iOS 项目架构与页面整理

本文档基于当前 iOS 工程 `../ShiguangJi` 的真实代码结构整理，用于：

1. 明确 iOS 原生版本的架构层次。
2. 盘点所有主流程、主页面和独立子页面。
3. 给截图采集建立统一索引，方便后续 Flutter 对照复刻。

## 1. 工程基线

- iOS 工程路径：`/Users/andycao/Documents/Project/ShiguangJi`
- Xcode Project：`/Users/andycao/Documents/Project/ShiguangJi/ShiguangJi.xcodeproj`
- 主 Scheme：`Shiguangji`
- 主 App Target：`ShiguangJi`
- Bundle ID：`org.caoyueyang.shiguangji`
- 当前主入口：`ShiguangJi/ShiguangJiApp.swift`

## 2. 当前架构结论

### 2.1 总体技术栈

- UI：`SwiftUI`
- 本地持久化：`SwiftData`
- 云同步：`CloudKit private database`
- 后端基础设施：`Supabase`
- AI：`LLMService` 统一调度，分 `Gemini / OpenAI / Supabase / DeepSeek / 自定义`
- 订阅：`RevenueCat`
- 本地化：`LocalizationStore + L10n + AppLanguage`

### 2.2 实际分层

#### App 与根导航

- `ShiguangJi/ShiguangJiApp.swift`
  - App 启动入口
  - 初始化通知、RevenueCat、Supabase 游客身份
  - 创建全局 `ModelContainer`
- `Views/Main/LocalizedAppRootView.swift`
  - 根据 `AppSettings` 注入 `locale`
- `Views/Main/ContentView.swift`
  - 判断是否进入 `OnboardingFlowView` 或 `MainTabView`
  - 首次初始化 `AppSettings` / `UserProfile`
  - 启动数据迁移、食物库导入、恢复模式修复
- `Views/Main/MainTabView.swift`
  - 5 个主 Tab 的统一容器

#### 数据模型

- `Models/User/`
  - `AppSettings.swift`
  - `UserProfile.swift`
- `Models/Core/`
  - `FoodRecord.swift`
  - `ExerciseRecord.swift`
  - `HealthRecords.swift`（含 `WeightRecord`、`WaterLog`）
- `Models/`
  - `ChatModels.swift`
  - `FoodLibraryItem.swift`
  - `MealTemplate.swift`
  - `UserFoodItem.swift`
  - `SelectedFoodItem.swift`
  - `TokenUsageLog.swift`

#### 服务层

- AI 与聊天
  - `Services/LLMService.swift`
  - `Services/LLMService+Gemini.swift`
  - `Services/LLMService+OpenAI.swift`
  - `Services/LLMService+Supabase.swift`
  - `Services/LLMService+NutrientEstimation.swift`
  - `Services/ChatSessionRepository.swift`
- 后端与账号
  - `Services/SupabaseManager.swift`
  - `Services/SupabaseManager+Recognition.swift`
  - `Services/SupabaseManager+Premium.swift`
  - `Services/SupabaseManager+Redeem.swift`
  - `Services/KeychainHelper.swift`
- 订阅与权益
  - `Services/RevenueCatManager.swift`
- 同步与系统能力
  - `Services/CloudSyncService.swift`
  - `Services/NotificationManager.swift`
  - `Services/ExportService.swift`
  - `Services/ShareService.swift`
  - `Services/AppDataResetService.swift`
- 识图与营养处理
  - `Services/SmartRecognitionService.swift`
  - `Services/BatchRecognitionManager.swift`
  - `Services/BatchRecognitionManagerProcessing.swift`
  - `Services/BatchRecognitionSupport.swift`
  - `Services/FoodDetailFineTuneService.swift`
  - `Services/HealthBriefingService.swift`

#### 视图模型

- `ViewModels/HomeViewModel.swift`
- `ViewModels/AddRecordViewModel.swift`
- `Views/Stats/StatsViewModel.swift`

结论：
- 这个项目大体是 `SwiftUI + SwiftData + Services + 局部 ViewModel` 的混合 MVVM。
- 首页、录入页、统计页有较明确的数据组织层。
- 也有不少页面直接在 View 里持有 `@Query` 和交互状态，所以更接近“服务驱动 + 视图内编排”的工程风格，而不是完全统一的纯 MVVM。

## 3. 根流程

### 3.1 启动流程

1. `ShiguangJiApp` 创建全局 `ModelContainer`
2. 初始化通知、订阅、Supabase 游客身份
3. `LocalizedAppRootView` 根据 `AppSettings` 注入语言
4. `ContentView` 判断：
   - `hasSeenOnboarding == false` → `OnboardingFlowView`
   - `hasSeenOnboarding == true` → `MainTabView`

### 3.2 主导航

`MainTabView.swift`

1. `HomeView`
2. `StatsView`
3. `HistoryView`
4. `AIAdvisorTabView`
5. `SettingsView`

## 4. 页面分组与职责

下面只记录“独立页面 / 独立流”，不把所有纯展示小组件逐个当成页面。

### 4.1 Main

#### `Views/Main/ContentView.swift`

- 根入口控制页
- 决定进引导还是进主壳

#### `Views/Main/MainTabView.swift`

- 主壳 Tab 容器
- 统一切换首页、统计、历史、AI、设置

### 4.2 Onboarding

#### `Views/Onboarding/OnboradingFlowView.swift`

- 引导总控制器
- 管理 `currentStep`

#### 各步骤页面

1. `01_OnboardingView.swift`
   - 欢迎页
2. `02_OnboardingGenderView.swift`
   - 性别选择
3. `03_OnboardingActivityLevelView.swift`
   - 活动水平
4. `04_OnboardingHeightWeightView.swift`
   - 身高体重
5. `05_OnboardingBirthdayView.swift`
   - 生日
6. `06_OnboardingGoalView.swift`
   - 目标选择
7. `07_OnboardingTargetWeightView.swift`
   - 目标体重
8. `08_OnboardingResultView.swift`
   - 计算结果页
9. `09_OnboardingSpeedView.swift`
   - 速度选择
10. `10_OnboardingNotificationView.swift`
   - 通知授权引导
11. `11_OnboardingCompleteView.swift`
   - 完成页
12. `12_OnboardingGeneratingView.swift`
   - 生成动画页
13. `13_OnboardingPlanSummaryView.swift`
   - 最终计划总结页

### 4.3 Home

#### `Views/Home/HomeView.swift`

- 主首页
- 组合：
  - `HomeGreetingHeader`
  - `SummaryCard`
  - `DailyActivityCarouselView`
  - `DietTimelineView`
  - 浮动菜单

#### `Views/AddRecord/AddRecordView.swift`

- 首页四个浮动入口共用的记录总页
- 内含 4 个分页：
  - 饮食
  - 运动
  - 体重
  - 饮水

#### `Views/Home/ExerciseDetailView.swift`

- 当天运动明细

#### 首页关键子组件

- `Views/Components/HomeGreetingHeader.swift`
- `Views/Home/DietTimelineView.swift`
- `Views/Home/TimelineItemCard.swift`
- `Views/Components/DailyActivityCarouselView.swift`
- `Views/Home/WaterTrackerCard.swift`
- `Views/Home/NutrientRatioRing.swift`

### 4.4 Stats

#### `Views/Stats/StatsView.swift`

- 统计主页面
- 以体重趋势图为核心
- 带分享导出入口

#### `Views/Stats/SharePreviewView.swift`

- 分享预览页

### 4.5 History

#### `Views/History/HistoryView.swift`

- 历史主页面
- 月历为主视图
- 支持日期切换、月份切换、按天查看

#### `Views/History/HistoryDetailView.swift`

- 历史详情页
- 承载单条记录明细

### 4.6 AI Advisor

#### `Views/Home/AIAdvisorTabView.swift`

- AI Tab 入口壳
- 真实内容直接进入 `ChatDetailView`

#### `Views/Home/ChatDetailView.swift`

- AI 顾问主页面
- 包含：
  - `ChatTopNavigationBar`
  - `ChatContentView`
  - `ChatSidebarView`
  - `InputSection`
  - `AIUserConsentView`

#### 相关页面 / 组件

- `Views/Home/ChatSearchResultsView.swift`
- `Views/Home/AIAdvisorComponents.swift`
- `Views/Components/AIUserConsentView.swift`

### 4.7 Settings

#### `Views/Settings/SettingsView.swift`

- 设置主页面
- 账号、语言、AI、同步、订阅等总入口

#### 独立子页面

- `Views/Settings/DataExportView.swift`
  - 数据导出
- `Views/Settings/TokenUsageStatsView.swift`
  - Token 使用统计
- `Views/RedeemCodeView.swift`
  - 兑换码
- `Views/PaywallView.swift`
  - 订阅付费墙

### 4.8 Food Database

#### `Views/FoodDatabase/FoodDatabaseSearchView.swift`

- 食物数据库总入口
- 含：
  - 官方食物库
  - 我的食物
  - 餐品模板

#### 相关独立页面

- `CreateMealView.swift`
- `CreateUserFoodView.swift`
- `FoodDetailEditView.swift`
- `MealDetailView.swift`
- `SelectedFoodsView.swift`
- `FoodQuantityView.swift`
- `GlobalSearchResultsView.swift`

### 4.9 Auth

#### `Views/Auth/LoginView.swift`

- Apple 登录 / 游客模式登录

## 5. 当前截图整理策略

截图统一归档到当前 Flutter 仓库，方便后续 Flutter 对照复刻：

- 目录：`/Users/andycao/Documents/Project/shiguangji_flutter/docs/ui-baseline/ios/`

建议按下面 4 类整理：

1. `onboarding/`
2. `main-tabs/`
3. `subflows/`
4. `modals-and-overlays/`

### 5.1 本轮采集规则

为了避免只停留在“首屏一张图”，后续采集统一按下面规则执行：

1. 长页面至少补 `顶部 / 中段 / 底部` 三段截图。
2. 弹窗、抽屉、悬浮菜单、sheet 作为独立状态单独截图。
3. 每个页面都要补一份“可交互入口清单”。
4. 交互说明要写清楚：
   - 入口控件是什么
   - 点按后去哪
   - 是 `NavigationPush / Sheet / FullScreen / Drawer / Menu / 外链`
5. 文档中区分：
   - `已手动截图验证`
   - `已从源码确认交互`
   - `仍待补采`

## 6. 推荐截图清单

### 6.1 Onboarding

1. 欢迎页
2. 性别页
3. 活动水平页
4. 身高体重页
5. 生日页
6. 目标页
7. 目标体重页
8. 结果页
9. 速度页
10. 通知页
11. 生成页
12. 完成页
13. 计划总结页

### 6.2 Main Tabs

1. 首页默认态
2. 首页浮动菜单展开态
3. 首页饮食时间线有数据态
4. 首页饮水卡
5. 首页运动卡
6. 统计页
7. 历史页月历
8. 历史页日期详情
9. AI 顾问欢迎态
10. AI 顾问对话态
11. AI 历史侧栏
12. 设置主页

### 6.3 Subflows

1. 添加饮食
2. 添加运动
3. 添加体重
4. 添加饮水
5. 食物数据库首页
6. 食物搜索结果
7. 已选食物页
8. 餐品详情页
9. 自定义食物编辑页
10. 登录页
11. 兑换码页
12. 数据导出页
13. 付费墙页

### 6.4 Modals / Overlays

1. AI 用户授权弹窗
2. 运动详情弹层
3. 分享预览页
4. 设置中的调试 Fresh Start 预览

## 7. 当前截图状态

### 7.1 已完成截图索引

#### Onboarding

| 页面 | 覆盖状态 | 截图 |
| --- | --- | --- |
| 欢迎页 | 已截图，首屏 | `docs/ui-baseline/ios/onboarding/01-onboarding-welcome.png` |
| 性别页 | 已截图，首屏 | `docs/ui-baseline/ios/onboarding/02-onboarding-gender.png` |
| 生日页 | 已截图，首屏 | `docs/ui-baseline/ios/onboarding/03-onboarding-birthday.png` |
| 身高体重页 | 已截图，首屏 | `docs/ui-baseline/ios/onboarding/04-onboarding-height-weight.png` |
| 活动水平页 | 已截图，首屏 | `docs/ui-baseline/ios/onboarding/05-onboarding-activity-level.png` |
| 目标页 | 已截图，首屏 | `docs/ui-baseline/ios/onboarding/06-onboarding-goal.png` |
| 目标体重页 | 已截图，首屏 | `docs/ui-baseline/ios/onboarding/07-onboarding-target-weight.png` |
| 结果页 | 已截图，首屏 | `docs/ui-baseline/ios/onboarding/08-onboarding-result.png` |
| 速度页 | 已截图，首屏 | `docs/ui-baseline/ios/onboarding/09-onboarding-speed.png` |
| 通知页 | 已截图，首屏 | `docs/ui-baseline/ios/onboarding/10-onboarding-notification.png` |
| 通知页 - 系统权限弹窗 | 已截图，点击允许后的系统弹窗 | `docs/ui-baseline/ios/onboarding/10-onboarding-notification-system-prompt.png` |
| 生成页 | 已截图，开始态 | `docs/ui-baseline/ios/onboarding/11-onboarding-generating-start.png` |
| 生成页 | 已截图，完成态 | `docs/ui-baseline/ios/onboarding/11-onboarding-generating-finished.png` |
| 完成页 | 已截图，首屏 | `docs/ui-baseline/ios/onboarding/12-onboarding-complete.png` |
| 计划总结页 | 已截图，顶部 | `docs/ui-baseline/ios/onboarding/13-onboarding-plan-summary-top.png` |
| 计划总结页 | 已截图，中段 | `docs/ui-baseline/ios/onboarding/13-onboarding-plan-summary-middle.png` |
| 计划总结页 | 已截图，底部 | `docs/ui-baseline/ios/onboarding/13-onboarding-plan-summary-bottom.png` |
| 登录页 | 已截图，首屏 | `docs/ui-baseline/ios/onboarding/14-login-view-top.png` |

### 7.1.1 Onboarding 交互清单

- 源码：
  - `Views/Onboarding/OnboradingFlowView.swift`
  - `Views/Onboarding/01_OnboardingView.swift` 到 `13_OnboardingPlanSummaryView.swift`
- 流程顺序：
  1. 欢迎页
  2. 性别页
  3. 生日页
  4. 身高体重页
  5. 活动水平页
  6. 目标页
  7. 目标体重页
  8. 结果页
  9. 速度页
  10. 通知页
  11. 生成页
  12. 完成页
  13. 计划总结页
- 关键交互：
  - 欢迎页 `开始使用`
    - 效果：进入性别页
  - 欢迎页 `先体验，不填资料`
    - 效果：直接把 `hasSeenOnboarding` 置为 `true`
  - 欢迎页 `登录`
    - 效果：全屏打开 `LoginView`
  - 性别页
    - 效果：二选一卡片选中后解锁继续按钮
  - 生日页
    - 效果：三列滚轮选择年月日，继续后写入 `birthday` 和 `age`
  - 身高体重页
    - 效果：支持公制/英制切换，继续后写入 `height`、`weight` 并保存初始体重记录
  - 活动水平页
    - 效果：四档活动卡片，选中后解锁继续
  - 目标页
    - 效果：减重 / 维持 / 增重 三选一
  - 目标体重页
    - 效果：公英制切换 + 双滚轮选择目标体重
  - 结果页
    - 效果：根据当前体重与目标体重动态切换增重 / 减重 / 维持文案
  - 速度页
    - 效果：维持模式显示固定状态；增减重模式显示滑杆并计算目标热量
  - 通知页
    - `不允许`
      - 效果：直接进入生成页
    - `允许`
      - 效果：触发系统通知权限请求，然后进入生成页
      - 截图：`docs/ui-baseline/ios/onboarding/10-onboarding-notification-system-prompt.png`
    - 底部 `继续`
      - 效果：同样会触发权限请求逻辑
  - 生成页
    - 效果：10 秒内逐步从 1% 到 100%，逐个点亮热量/蛋白质/碳水/脂肪/健康评分
  - 完成页
    - 效果：点击继续进入计划总结页
  - 计划总结页
    - 效果：点击继续执行 `completeOnboarding()`，把 `hasSeenOnboarding` 置为 `true`
- 当前进展：
  - `Onboarding` 主线页面当前已补齐欢迎页、登录页、通知系统弹窗、计划总结页顶部/中段/底部三个滚动态

#### Main Tabs

| 页面 | 覆盖状态 | 截图 |
| --- | --- | --- |
| 首页 | 已截图，顶部 | `docs/ui-baseline/ios/main-tabs/01-home-top.png` |
| 首页 | 已截图，中段 | `docs/ui-baseline/ios/main-tabs/01-home-middle.png` |
| 首页 | 已截图，底部 | `docs/ui-baseline/ios/main-tabs/01-home-bottom.png` |
| 首页 | 已截图，悬浮菜单展开态 | `docs/ui-baseline/ios/main-tabs/01-home-fab-expanded.png` |
| 统计页 | 已截图，主视图 | `docs/ui-baseline/ios/main-tabs/02-main-stats.png` |
| 历史页 | 已截图，月历主视图 | `docs/ui-baseline/ios/main-tabs/03-main-history.png` |
| AI 顾问页 | 已截图，授权弹窗态 | `docs/ui-baseline/ios/main-tabs/04-main-ai-advisor.png` |
| AI 顾问页 | 已截图，授权后欢迎态 | `docs/ui-baseline/ios/main-tabs/04-ai-after-consent.png` |
| 设置页 | 已截图，顶部 | `docs/ui-baseline/ios/main-tabs/05-main-settings.png` |
| 设置页 | 已截图，下半段 | `docs/ui-baseline/ios/main-tabs/05-settings-scrolled.png` |

### 7.2 主页面交互清单

下面优先记录已经截图或已经从源码确认的交互。目标是后续直接拿这份表对照 Flutter 行为。

#### HomeView

- 源码：`Views/Home/HomeView.swift`
- 已截图：
  - 顶部、中段、底部
  - 悬浮菜单展开态
- 关键交互：
  - 顶部日期胶囊：打开 `DateNavigator` 的日期选择 sheet。
    - 交互来源：`Views/Components/DateNavigator.swift`
    - 效果：弹出图形化 `DatePicker`，支持修改 `selectedDate`
  - 非今日时出现回到今天按钮。
    - 效果：把 `selectedDate` 重置为 `Date()`
  - 首页下拉刷新。
    - 效果：触发 `CloudSyncService.shared.triggerSync(...)` 或本地保存
  - 运动卡中的入口。
    - 效果：打开 `DayExerciseDetailView` sheet
  - 悬浮 `+` 按钮。
    - 效果：展开 4 个入口，背景模糊并加遮罩
  - 悬浮菜单 `饮水`
    - 效果：进入 `AddRecordView(initialTab: 3)`
  - 悬浮菜单 `体重`
    - 效果：进入 `AddRecordView(initialTab: 2)`
  - 悬浮菜单 `运动`
    - 效果：进入 `AddRecordView(initialTab: 1)`
  - 悬浮菜单 `早餐/午餐/晚餐`
    - 效果：进入 `AddRecordView(preselectedMealType: ...)`
- 当前缺口：
  - 仍待补采 `DateNavigator` sheet
  - 仍待补采 `DayExerciseDetailView`

### 7.3 Subflows 截图状态

#### AddRecord 与设置子流程

| 页面 / 状态 | 覆盖状态 | 截图 |
| --- | --- | --- |
| 添加记录 - 饮食页 | 已截图，首屏 | `docs/ui-baseline/ios/subflows/02-add-record-food-tab.png` |
| 添加记录 - 运动页 | 已截图，首屏 | `docs/ui-baseline/ios/subflows/03-add-record-exercise-tab.png` |
| 添加记录 - 体重页 | 已截图，首屏 | `docs/ui-baseline/ios/subflows/04-add-record-weight-tab.png` |
| 添加记录 - 饮水页 | 已截图，首屏 | `docs/ui-baseline/ios/subflows/05-add-record-water-tab.png` |
| 饮食页 - 相册/照片选择器 | 已截图，按钮点击后状态 | `docs/ui-baseline/ios/subflows/06-food-record-photo-picker.png` |
| 设置 - 健康数据页 | 已截图，顶部 | `docs/ui-baseline/ios/subflows/07-settings-health-top.png` |
| 设置 - 健康数据页 | 已截图，下半段 | `docs/ui-baseline/ios/subflows/07-settings-health-bottom.png` |
| 设置 - 应用设置分组区 | 已截图，滚动到分组位置 | `docs/ui-baseline/ios/subflows/08-settings-app-settings-section.png` |
| 设置 - Apple 登录提示弹窗 | 已截图，按钮点击后状态 | `docs/ui-baseline/ios/subflows/09-settings-apple-login-alert.png` |
| 设置 - AI 服务设置页 | 已截图，首屏 | `docs/ui-baseline/ios/subflows/10-settings-ai-service-top.png` |
| 设置 - 通用设置页 | 已截图，首屏 | `docs/ui-baseline/ios/subflows/11-settings-general-top.png` |
| 设置 - 关于与帮助页 | 已截图，首屏 | `docs/ui-baseline/ios/subflows/12-settings-about-top.png` |
| 设置 - 付费墙 | 已截图，会员卡点击后状态 | `docs/ui-baseline/ios/subflows/13-settings-paywall-sheet.png` |
| 食物数据库 - 搜索主页 | 已截图，首屏 | `docs/ui-baseline/ios/subflows/14-food-database-search-top.png` |
| 食物数据库 - 调整数量页 | 已截图，首屏 | `docs/ui-baseline/ios/subflows/15-food-quantity-top.png` |
| 食物数据库 - 已选食物页 | 已截图，首屏 | `docs/ui-baseline/ios/subflows/16-selected-foods-top.png` |
| 食物数据库 - 餐品页空状态 | 已截图，首屏 | `docs/ui-baseline/ios/subflows/17-food-database-meals-tab-empty.png` |
| 食物数据库 - 我的食物创建页 | 已截图，按钮点击后状态 | `docs/ui-baseline/ios/subflows/18-create-food-sheet-top.png` |

### 7.4 子流程交互清单

#### AddRecord

- 源码：
  - `Views/AddRecord/AddRecordView.swift`
  - `Views/AddRecord/FoodRecordSection.swift`
  - `Views/AddRecord/ExerciseRecordSection.swift`
  - `Views/AddRecord/WeightRecordSection.swift`
  - `Views/AddRecord/WaterRecordSection.swift`
- 已截图：
  - 饮食 / 运动 / 体重 / 饮水四个分页首屏
  - 饮食页点相册后的系统照片选择器
- 关键交互：
  - 顶部分页 `饮食 / 运动 / 体重 / 饮水`
    - 效果：切换 `TabView(.page)` 的当前记录页
  - 饮食页 `早餐 / 午餐 / 晚餐 / 加餐`
    - 效果：切换当前记录的 `mealType`
  - 饮食页 `相册`
    - 效果：打开系统照片选择器
    - 截图：`docs/ui-baseline/ios/subflows/06-food-record-photo-picker.png`
  - 饮食页 `拍照`
    - 效果：打开相机识别流程
    - 当前状态：已从源码确认，仍待真机/模拟器补采
  - 饮食页 `搜索食物数据库`
    - 效果：Push 到 `FoodDatabaseSearchView`
    - 截图：`docs/ui-baseline/ios/subflows/14-food-database-search-top.png`
  - 运动页 `选择运动类型`
    - 效果：打开 `SelectExerciseView` sheet
  - 运动页 `识别运动`
    - 效果：当前为禁用态按钮
  - 体重页 `+ / -` 与滑杆
    - 效果：实时修改体重值
  - 体重页 `保存记录`
    - 效果：保存体重记录并返回
  - 饮水页 `200 / 250 / 350 / 500 ml`
    - 效果：一键累加饮水量
  - 饮水页 `保存记录`
    - 效果：保存饮水记录并返回
- 当前缺口：
  - `SelectExerciseView` sheet 仍待补采

#### FoodDatabase

- 源码：
  - `Views/FoodDatabase/FoodDatabaseSearchView.swift`
  - `Views/FoodDatabase/SelectedFoodsView.swift`
  - `Views/FoodDatabase/FoodQuantityView.swift`
  - `Views/FoodDatabase/CreateFoodView.swift`
- 已截图：
  - 搜索主页
  - 食物数量调节页
  - 已选食物页
  - 餐品页空状态
  - 我的食物创建页
- 关键交互：
  - 顶部 `全部 / 我的食物 / 餐品`
    - 效果：切换搜索分类页签
  - `餐品` 页签中的 `创建餐品`
    - 效果：Sheet 打开 `CreateMealView`
    - 截图：`docs/ui-baseline/ios/subflows/17-food-database-meals-tab-empty.png`
    - 当前状态：入口已补采，`CreateMealView` 本体仍待补采
  - `我的食物` 页签中的 `创建食物`
    - 效果：Sheet 打开 `CreateFoodView`
    - 截图：`docs/ui-baseline/ios/subflows/18-create-food-sheet-top.png`
  - 列表项点击
    - 效果：Push 到 `FoodQuantityView`
    - 截图：`docs/ui-baseline/ios/subflows/15-food-quantity-top.png`
  - 单项右侧 `+`
    - 效果：把该食物加入购物车/已选列表
  - 底部左侧 `已选 n 项`
    - 效果：Push 到 `SelectedFoodsView`
    - 截图：`docs/ui-baseline/ios/subflows/16-selected-foods-top.png`
  - 底部右侧 `添加`
    - 效果：确认把当前购物车项目回传到记录页
- 当前缺口：
  - `CreateMealView` 仍待补采
  - `GlobalSearchResultsView` 仍待补采

#### Settings 子页面

- 源码：
  - `Views/Settings/SettingsView.swift`
  - `Views/Settings/SubPages/HealthDataEditView.swift`
  - `Views/Settings/SubPages/AiServiceSettingsView.swift`
  - `Views/Settings/SubPages/GeneralSettingsView.swift`
  - `Views/Settings/SubPages/AboutView.swift`
- 已截图：
  - `健康数据` 顶部与下半段
  - `应用设置` 分组区
  - `通过 Apple 登录` 按钮触发后的系统提示弹窗
  - `AI 服务设置`
  - `通用设置`
  - `关于 & 帮助`
  - `PaywallView`
- 关键交互：
  - `立即升级`
    - 效果：打开 `PaywallView` sheet
    - 截图：`docs/ui-baseline/ios/subflows/13-settings-paywall-sheet.png`
  - `通过 Apple 登录`
    - 效果：弹出系统提示，要求先在系统设置中登录 Apple 账户
    - 截图：`docs/ui-baseline/ios/subflows/09-settings-apple-login-alert.png`
  - `健康信息`
    - 效果：Push 到 `HealthDataEditView`
    - 截图：`docs/ui-baseline/ios/subflows/07-settings-health-top.png`
  - `AI 服务设置`
    - 效果：Push 到 `AiServiceSettingsView`
    - 截图：`docs/ui-baseline/ios/subflows/10-settings-ai-service-top.png`
  - `通用设置`
    - 效果：Push 到 `GeneralSettingsView`
    - 截图：`docs/ui-baseline/ios/subflows/11-settings-general-top.png`
  - `关于 & 帮助`
    - 效果：Push 到 `AboutView`
    - 截图：`docs/ui-baseline/ios/subflows/12-settings-about-top.png`
  - `关注小红书`
    - 效果：外链打开小红书主页
  - `预览空白数据`
    - 效果：打开调试预览 sheet
- 当前缺口：
  - `DataExportView`、`TokenUsageStatsView`、`RedeemCodeView` 仍待补采

#### StatsView

- 源码：`Views/Stats/StatsView.swift`
- 已截图：
  - 主视图
- 关键交互：
  - 时间范围 segmented picker：`周 / 月 / 年 / 全部`
    - 效果：切换 `selectedTimeRange`，刷新体重趋势图的数据窗口
  - 分享预览页入口目前在源码中保留导出逻辑，但主按钮被注释，属于待恢复能力
- 当前缺口：
  - 仍待补采不同时间范围切换后的图表差异
  - 仍待补采 `SharePreviewView`

#### HistoryView

- 源码：`Views/History/HistoryView.swift`
- 已截图：
  - 月历主视图
- 关键交互：
  - 左右箭头
    - 效果：切换 `monthOffset`，前后翻月
  - 年月标题按钮
    - 效果：打开 `YearMonthPickerSheet`
  - 非当前月时出现 `今日` 按钮
    - 效果：把 `monthOffset` 重置为 `0`
  - 日期格子
    - 效果：设置 `selectedDate`，通过 `navigationDestination` 进入 `HistoryDailyListView`
- 当前缺口：
  - 仍待补采 `YearMonthPickerSheet`
  - 仍待补采 `HistoryDailyListView`
  - 仍待补采 `HistoryDetailView`

#### AIAdvisorTabView / ChatDetailView

- 源码：
  - `Views/Home/AIAdvisorTabView.swift`
  - `Views/Home/ChatDetailView.swift`
- 已截图：
  - AI 授权弹窗态
  - 授权后的欢迎态
- 关键交互：
  - `AIUserConsentView`
    - `同意并继续`
      - 效果：写入 `hasUserConsentForThirdPartyAI = true`，关闭授权弹窗
    - `不同意`
      - 效果：清空输入，并通过 `NotificationCenter` 触发返回首页
  - 左上菜单按钮
    - 效果：切换 `showHistoryPanel`，打开/关闭会话侧栏
  - 右上新对话按钮
    - 效果：执行 `startNewChat()`，重置当前会话和滚动位置
  - 底部输入栏发送按钮
    - 效果：调用 `chatService.sendMessage(...)`
  - 快捷提问卡片
    - 效果：进入指定健康话题对话流程
- 当前缺口：
  - 仍待补采历史侧栏展开态
  - 仍待补采发送消息后的对话态

#### SettingsView

- 源码：`Views/Settings/SettingsView.swift`
- 已截图：
  - 顶部
  - 下半段
- 关键交互：
  - 右上语言菜单：`QuickLanguageMenu`
    - 交互来源：`Views/Components/QuickLanguageMenu.swift`
    - 效果：弹出语言 `Menu`，修改 `preferredAppLanguage`
  - 会员卡 `立即升级`
    - 效果：打开 `PaywallView` sheet
  - 账号区 Apple 登录按钮
    - 效果：触发 `SignInWithAppleButton`
  - 健康信息卡
    - 效果：跳转 `HealthDataEditView`
  - 应用设置区 `AI 服务设置`
    - 效果：跳转 `AiServiceSettingsView`
  - 应用设置区 `通用设置`
    - 效果：跳转 `GeneralSettingsView`
  - 应用设置区 `关于 & 帮助`
    - 效果：跳转 `AboutView`
  - 联系我们 `关注小红书`
    - 效果：优先打开小红书 App，失败则退回网页链接
  - 退出登录按钮
    - 效果：弹确认框，确认后执行 `logout()`
- 当前缺口：
  - 仍待补采 `QuickLanguageMenu` 弹出态
  - 仍待补采 `DataExportView`
  - 仍待补采 `AdvancedOptionsView`
  - 仍待补采 `MealTimeSettingsView`
  - 仍待补采 `NotificationsView`

### 已确认可运行的基础条件

- `ShiguangJi.xcodeproj` 可列出 Scheme
- 主 Scheme 为 `Shiguangji`
- 已识别主入口和 5 个主 Tab

### 当前仍需继续补齐的内容

- `FoodDatabase` 的 `CreateMealView / GlobalSearchResultsView`
- 历史详情、AI 侧栏、AI 对话态、运动详情、日期选择器等交互态
- 设置中的 `QuickLanguageMenu / DataExport / AdvancedOptions / MealTimeSettings / Notifications`
- 页面之间的跳转关系图

## 8. 下一步建议

1. 先把 `FoodDatabase` 和设置内部二级页补齐：
   - `DataExportView`
   - `AdvancedOptionsView`
   - `MealTimeSettingsView`
   - `NotificationsView`
   - `CreateMealView / GlobalSearchResultsView`
2. 再补 `main-tabs/` 下还缺的交互态：
   - `DateNavigator`
   - `DayExerciseDetailView`
   - `HistoryDailyListView`
   - AI 历史侧栏
   - AI 对话态
3. 继续补 `FoodDatabase` 剩余页和主 Tab 深层交互态，把页面文档从主流程覆盖推进到子流程全覆盖。
