# 食光机 Flutter QA 手册

## 1. 目标

这份手册用于统一 `shiguangji_flutter` 的本地检查、回归测试、UI 基线验证和发布前 QA 口径。

适用范围：

- `lib/screens/`
- `lib/widgets/`
- `lib/viewmodels/`
- `integration_test/`
- `scripts/`

## 2. 当前可直接运行的检查

### 快速检查

适合日常开发、提交前自检：

```bash
bash scripts/qa_check.sh
```

它会依次执行：

1. `flutter pub get`
2. `dart format --output=none --set-exit-if-changed lib test integration_test`
3. `dart analyze lib test integration_test`
4. `flutter test`

### 带集成测试的完整检查

适合提测前、UI 大改后、发版前：

```bash
RUN_INTEGRATION=1 DEVICE_ID=emulator-5554 bash scripts/qa_check.sh
```

或 iOS 模拟器：

```bash
RUN_INTEGRATION=1 DEVICE_ID=<simulator-id> bash scripts/qa_check.sh
```

## 3. 现有 UI / 基线脚本

### iOS UI 基线截图

```bash
bash scripts/capture_ui_baseline.sh <simulator-id>
```

默认输出目录：

```text
docs/ui-baseline/flutter/generated
```

### Android UI 集成测试

```bash
bash scripts/test_android_ui.sh emulator-5554
```

### Android UI 截图采集

```bash
bash scripts/capture_android_ui.sh emulator-5554
```

如果只想截图、不重复跑 UI 集成测试：

```bash
RUN_ANDROID_UI_TEST=0 bash scripts/capture_android_ui.sh emulator-5554
```

默认输出目录：

```text
docs/ui-baseline/flutter/android-generated
```

## 4. 测试分层

### L0: 静态质量门

必过：

- `dart format --output=none --set-exit-if-changed lib test integration_test`
- `dart analyze lib test integration_test`

关注点：

- 设计系统 token 是否被绕开
- View 是否写入业务逻辑
- 层级依赖是否被破坏
- 命名和空安全问题

### L1: 组件 / Widget 测试

当前已有：

- `test/widget_test.dart`

建议逐步补齐：

- 首页关键头部和卡片组件
- records 公共布局组件
- settings 公共 section / row 组件
- AI 聊天气泡、快捷卡片、授权弹层组件

### L2: 流程 / 集成测试

当前已有：

- `integration_test/ui_baseline_test.dart`

它已经覆盖：

- 首页
- 浮动菜单
- 统计
- 历史
- AI
- 设置

建议后续扩展：

- onboarding 完整流程
- 记录页四入口保存流程
- 设置页关键配置保存与回显

### L3: 人工回归

每次涉及 UI 改动，至少回归以下路径：

1. 首页：汇总卡、活动轮播、饮食时间线、浮动菜单
2. onboarding：欢迎页、选择页、滚轮页、结果页、计划页
3. 记录页：饮食 / 运动 / 体重 / 饮水
4. 历史页：日历切换、筛选、当天概览
5. 统计页：时间范围切换、趋势图
6. 设置页：主页、健康设置、通用设置、AI 服务设置
7. AI 页：空态、快捷提问、对话历史、输入区、授权弹层

## 5. 回归清单

### A. 首页

- [ ] 首页能正常进入，不白屏
- [ ] SummaryCard 数值与环形进度展示正常
- [ ] ActivityCarousel 可左右切换
- [ ] DietTimeline 空态 / 有数据态都正常
- [ ] 浮动菜单可展开并进入四个记录入口

### B. Onboarding

- [ ] 13 个步骤可前进 / 返回
- [ ] 选择类页面选中态正确
- [ ] 滚轮类页面滚动、回显、单位切换正常
- [ ] 计划总结页信息块不溢出

### C. Records

- [ ] 饮食记录页搜索、手动录入、保存按钮可用
- [ ] 运动记录页输入、快捷建议、保存正常
- [ ] 体重记录页滑杆、加减按钮、备注输入正常
- [ ] 饮水记录页快捷卡片、自定义输入、添加按钮正常

### D. 历史 / 统计

- [ ] 历史页切换日期后内容正确刷新
- [ ] 历史页筛选胶囊切换正常
- [ ] 统计页时间范围切换正常
- [ ] 趋势图标签、趋势差值、坐标轴无遮挡

### E. 设置 / AI

- [ ] 设置主页信息区、导航行、会员区正常
- [ ] 健康设置数值与滑杆回显正常
- [ ] AI 服务设置的选择器 / 编辑弹窗可用
- [ ] AI 页空态、快捷提问、聊天输入、会话抽屉正常
- [ ] AI 授权弹层按钮和文案完整显示

## 6. 发布前质量门

提测 / 发版前建议至少满足：

### 必须

- [ ] `bash scripts/qa_check.sh` 通过
- [ ] `dart analyze lib/screens lib/widgets` 通过
- [ ] 关键页面人工回归完成
- [ ] `integration_test/ui_baseline_test.dart` 跑通

### UI 改动较大时

- [ ] 重新采集 iOS 基线截图
- [ ] 重新采集 Android 基线截图
- [ ] 对比 `docs/ui-baseline/` 输出结果

## 7. 建议后续补强

这个仓库现在最值得补的 QA 能力：

1. 为 `test/` 增加首页、记录页、设置页核心 Widget 测试
2. 为 `integration_test/` 增加 onboarding 和 records 四入口流程测试
3. 在 CI 中固定执行：
   - `flutter pub get`
   - `dart format --output=none --set-exit-if-changed ...`
   - `dart analyze ...`
   - `flutter test`
4. 给 UI 基线截图增加人工对比 checklist

## 8. skill 说明

当前可用的 QA 相关 skill 是 `breakdown-test`。

它更适合：

- 已经有 feature PRD
- 已经有 technical breakdown
- 已经有 implementation plan

再基于这些产物生成：

- test strategy
- qa plan
- test issues checklist

这个仓库目前没有那套 `docs/ways-of-work/plan/...` 输入结构，所以我这次采用了更适合现状的“仓库级 QA 手册 + 一键检查脚本”方案。
