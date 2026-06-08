# 食光机 iOS → Flutter 页面复刻工作流

## 目标

这份文档专门用于把同目录 iOS 项目 `../shiguangji` 的页面视觉和交互，系统化地迁移到当前 Flutter 项目中。

核心原则：

1. 先拿到 iOS 页面真实截图，不靠想象复刻。
2. 每个页面都要同时对照：
   - 模拟器截图
   - SwiftUI 页面入口代码
   - Flutter 当前实现代码
3. 任务必须拆到“组件级”和“状态级”，不能只写“做完主页”。
4. 每完成一个较大的页面版本，就提交一次 Git commit，提交信息必须用中文并详细说明。

---

## 当前工程事实

### iOS 参考工程

- 路径：`/Users/andycao/Documents/Project/shiguangji`
- Xcode Project：`/Users/andycao/Documents/Project/shiguangji/ShiguangJi.xcodeproj`
- 主 Scheme：`Shiguangji`

### iOS 主导航页面入口

- 主 Tab 定义：`../shiguangji/ShiguangJi/Views/Main/MainTabView.swift`
- 页面映射：
  - 主页：`Views/Home/HomeView.swift`
  - 统计：`Views/Stats/StatsView.swift`
  - 历史：`Views/History/HistoryView.swift`
  - AI 顾问：`Views/Home/AIAdvisorTabView.swift`
  - 设置：`Views/Settings/SettingsView.swift`

### Flutter 对应页面

- 主页：`lib/screens/home/home_screen.dart`
- 统计：`lib/screens/stats/stats_screen.dart`
- 历史：`lib/screens/history/history_screen.dart`
- 顾问：`lib/screens/ai_chat/ai_chat_screen.dart`
- 设置：`lib/screens/settings/settings_screen.dart`

---

## 第一阶段：建立 iOS 视觉基线

### 1. 启动 iOS 工程

先确认工程可列出：

```bash
xcodebuild -list -project /Users/andycao/Documents/Project/shiguangji/ShiguangJi.xcodeproj
```

确认主 Scheme 为：

```bash
Shiguangji
```

### 2. 启动模拟器

先查看可用设备：

```bash
xcrun simctl list devices available
```

建议固定一个主验收设备，例如：

- `iPhone 16 Pro`
- 或 `iPhone 15 Pro`

固定设备的原因：

- 避免截图尺寸反复变化
- 方便 Flutter 和 iOS 一一对照
- 方便后面做页面差异比对

### 3. 构建并运行 iOS 版本

推荐命令：

```bash
xcodebuild \
  -project /Users/andycao/Documents/Project/shiguangji/ShiguangJi.xcodeproj \
  -scheme Shiguangji \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  build
```

如果需要直接在 Xcode 里看页面，可以手动打开：

```bash
open /Users/andycao/Documents/Project/shiguangji/ShiguangJi.xcodeproj
```

### 4. 建立截图目录

建议在当前 Flutter 项目下固定目录：

```text
docs/ui-baseline/ios/
docs/ui-baseline/flutter/
docs/ui-baseline/diff-notes/
```

页面截图命名规范：

```text
01-home-overview.png
02-home-fab-expanded.png
03-home-add-food.png
04-home-add-water.png
05-home-add-weight.png
06-home-add-exercise.png
07-stats-overview.png
08-history-calendar.png
09-history-day-list.png
10-ai-main.png
11-ai-chat-thread.png
12-settings-main.png
13-settings-health-edit.png
14-settings-meal-time.png
```

### 5. iOS 截图采集清单

优先采集这几组：

#### 主页

1. 主页默认态
2. 日期切换后的主页
3. 悬浮菜单展开态
4. 饮食时间线有记录态
5. 饮食时间线空态
6. 饮水卡片
7. 运动卡片

#### 四个记录入口

1. 添加饮食页
2. 添加饮水页
3. 添加体重页
4. 添加运动页

#### 历史

1. 月历总览页
2. 日期详情列表页
3. 空数据态

#### AI 顾问

1. 顾问首页
2. 聊天对话页
3. 历史侧边栏或历史入口
4. 输入区聚焦态

#### 设置

1. 设置主页
2. 用户信息卡片
3. 健康信息编辑页
4. 用餐时间设置页
5. 通知设置页
6. 联系我们 / 数据管理区域

---

## 第二阶段：按页面拆成 Flutter 复刻任务

下面的拆法是执行时的最小任务单位。每一项都应该能独立提交。

### A. 主页复刻

#### A1. 页面骨架

- 对齐顶部留白、背景色、滚动结构
- 对齐 AppBar 右上日期组件位置
- 对齐 Section 间距

#### A2. 顶部问候区

- 对齐文案层级
- 对齐字体粗细和间距
- 对齐昵称展示规则

#### A3. 热量汇总卡片

- 对齐卡片圆角和阴影
- 对齐大数字字号
- 对齐环形进度视觉
- 对齐营养素三列布局

#### A4. 活动轮播

- 对齐饮水卡片和运动卡片的视觉样式
- 对齐分页指示器样式
- 对齐空态和有数据态

#### A5. 饮食时间线

- 对齐餐次分组顺序
- 对齐图标、标签、热量位置
- 对齐空餐次样式

#### A6. 悬浮菜单

- 对齐 FAB 尺寸、渐变、阴影
- 对齐展开动画
- 对齐四个子入口间距和标签样式

---

### B. 历史页复刻

#### B1. 历史页骨架

- 对齐顶部月份切换区
- 对齐周标题
- 对齐页面内边距

#### B2. 月历视图

- 对齐单元格大小
- 对齐有数据日期高亮方式
- 对齐今天态和选中态

#### B3. 日详情列表

- 对齐食物 / 饮水 / 体重 / 运动四类记录样式
- 对齐时间、数值和辅助文案
- 对齐空态

#### B4. 交互

- 月份切换
- 返回今日
- 点击日期进入当天列表
- 删除记录

---

### C. AI 顾问页复刻

#### C1. 顾问入口页

- 对齐导航结构
- 对齐顶部标题区
- 对齐欢迎态说明文案

#### C2. 对话区

- 对齐用户气泡
- 对齐 AI 气泡
- 对齐消息间距
- 对齐滚动行为

#### C3. 输入区

- 对齐输入框容器样式
- 对齐发送按钮
- 对齐附件/附加入口

#### C4. 附加元素

- 示例问题
- 历史入口
- 空态 / 首次使用态

---

### D. 设置页复刻

#### D1. 顶部资料卡

- 对齐头像/昵称区
- 对齐目标、身高、体重展示

#### D2. 会员卡

- 对齐卡片背景和层次
- 对齐主要 CTA

#### D3. 健康信息区

- 对齐热量目标、饮水目标、目标体重等信息行
- 对齐编辑入口样式

#### D4. 应用设置区

- 对齐通知、语言、主题、餐次时间等设置行
- 对齐 toggle、箭头、辅助文案

#### D5. 联系我们 / 数据管理区

- 对齐卡片列表样式
- 对齐跳转层级

---

## 第三阶段：每个页面的对照执行模板

每做一个页面，都按下面模板执行。

### Step 1. 找到 iOS 源页面

例子：

- 主页：`../shiguangji/ShiguangJi/Views/Home/HomeView.swift`
- 历史：`../shiguangji/Shiguangji/ShiguangJi/Views/History/HistoryView.swift`
- 顾问：`../shiguangji/ShiguangJi/Views/Home/AIAdvisorTabView.swift`
- 设置：`../shiguangji/ShiguangJi/Views/Settings/SettingsView.swift`

### Step 2. 截图当前 iOS 页面

要求：

- 截图默认态
- 截图至少一个交互态
- 如果有空态和有数据态，都要截图

### Step 3. 对照 Flutter 当前页面

记录三类差异：

1. 结构差异
2. 视觉差异
3. 交互差异

建议记录到：

```text
docs/ui-baseline/diff-notes/<page-name>.md
```

### Step 4. 拆成实现任务

每个任务必须满足：

- 能在一次 commit 中闭环
- 改动范围单一
- 完成后可直接截图比对

### Step 5. 验收

一个页面完成时至少要做：

1. `dart analyze`
2. Flutter 真机或模拟器截图
3. 与 iOS 截图并排比对

---

## 页面优先级建议

为了最快让 Flutter 版接近 iOS，建议按下面顺序推进：

1. 主页
2. 主页四个记录入口
3. 历史页
4. 设置页
5. AI 顾问页
6. 统计页

原因：

- 主页和记录入口是用户最高频路径
- 历史和设置决定“能不能用”
- AI 顾问最后做，可以先保证主产品路径完整

---

## 每个大版本的提交规则

每完成一个大版本，必须提交一次。

提交信息要求：

1. 中文
2. 具体说明改了什么
3. 不写空泛词

示例：

```text
完善 Flutter 主页与四个记录入口界面，接通首页数据刷新与本地保存流程
```

```text
重做 Flutter 历史页月历与日详情列表，对齐 iOS 结构并补充删除交互
```

---

## 建议的下一步执行顺序

下一轮建议直接这样做：

1. 先跑 iOS 模拟器，截主页和四个记录入口
2. 建 `docs/ui-baseline/ios/` 截图基线
3. 针对主页写第一份差异文档
4. 先把 Flutter 主页和四个记录入口做到接近 iOS
5. 完成一个大版本后提交一次

如果后面要自动化，可以再补一份脚本，把：

- 启动模拟器
- 构建 iOS
- 截图保存
- Flutter 构建截图

串成一条命令。
