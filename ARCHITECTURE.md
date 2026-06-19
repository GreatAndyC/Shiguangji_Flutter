# 食光机 Flutter — 架构文档

本文档合并了页面地图、数据模型、分层规则。AI 开发时以此为准。

---

## 项目分层

```
lib/
├── main.dart                  # 入口
├── app.dart                   # MaterialApp
├── config/
│   ├── theme.dart             # 主题（引用 design_system）
│   └── design_system.dart     # Design Token（颜色/间距/字体/阴影）
├── models/                    # 纯数据结构
│   ├── ai/                    #   AI 会话与消息
│   ├── core/                  #   食物/运动/体重/饮水记录
│   └── user/                  #   用户档案/应用设置
├── services/                  # 外部交互层
│   ├── local_db.dart          #   Hive 本地存储（含 AI 会话）
│   ├── volcengine_service.dart#   火山引擎图片识别
│   ├── supabase_service.dart  #   Supabase 配额统计
│   └── revenue_cat_service.dart # 内购
├── providers/                 # Riverpod Provider
│   └── providers.dart
├── screens/                   # 页面（只组合，不含业务逻辑）
│   ├── main_shell.dart        #   5 Tab 底部导航
│   ├── home/                  #   首页
│   ├── stats/                 #   统计
│   ├── history/               #   历史
│   ├── ai_chat/               #   AI 顾问
│   ├── settings/              #   设置
│   ├── add_record/            #   添加记录（食物/运动/饮水/体重）
│   ├── food_database/         #   食物库搜索
│   └── onboarding/            #   新手引导
├── viewmodels/                # 页面状态 + 业务逻辑（待建）
└── widgets/                   # 可复用组件
    └── common_widgets.dart
```

---

## 数据模型

### FoodRecord（食物记录）
| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | int | 自增 | 主键 |
| name | String | ✓ | 食物名称 |
| calories | double | | 热量 kcal |
| protein | double | | 蛋白质 g |
| fat | double | | 脂肪 g |
| carbs | double | | 碳水 g |
| quantity | double | | 份量 g，默认 100 |
| mealType | MealType | | 早/午/晚/加餐 |
| recordedAt | DateTime | ✓ | 记录时间 |
| imagePath | String? | | 图片路径 |
| eaten | bool | | 是否已吃，默认 true |
| note | String? | | 备注 |

### ExerciseRecord（运动记录）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | 自增 |
| name | String | 运动名称 |
| caloriesBurned | double | 消耗热量 kcal |
| durationMinutes | int | 时长 分钟 |
| recordedAt | DateTime | 记录时间 |

### WeightRecord（体重记录）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | 自增 |
| weight | double | 体重 kg |
| recordedAt | DateTime | 记录时间 |
| note | String? | 记录当下状态的备注文本 |

### WaterLog（饮水记录）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | 自增 |
| amountMl | int | 饮水量 ml |
| recordedAt | DateTime | 记录时间 |

### AiChatMessage（AI 对话消息）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | String | 消息唯一标识 |
| role | AiChatRole | 用户 / 助手 |
| text | String | 消息内容 |
| createdAt | DateTime | 发送时间 |

### AiChatSession（AI 对话会话）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | String | 会话唯一标识 |
| title | String | 会话标题（由首条问题生成） |
| createdAt | DateTime | 创建时间 |
| updatedAt | DateTime | 最近更新时间 |
| messages | List<AiChatMessage> | 会话消息列表 |

### UserProfile（用户档案）
| 字段 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| nickname | String | '' | 昵称 |
| gender | UserGender | male | 性别 |
| heightCm | double | 170 | 身高 cm |
| weightKg | double | 65 | 体重 kg |
| targetWeightKg | double | 60 | 目标体重 kg |
| birthday | DateTime? | null | 生日 |
| goal | UserGoal | loseWeight | 减重/维持/增重 |
| dailyCalorieTarget | int | 2000 | 每日热量目标 kcal |
| dailyWaterTarget | int | 2000 | 每日饮水目标 ml |
| activityLevel | int | 3 | 活动等级 1-5 |
| weightChangeSpeed | double | 0.5 | 每周体重变化速度 kg/周，用于健康页计算建议热量缺口/盈余 |
| hasCompletedOnboarding | bool | false | 是否完成引导 |

### AppSettings（应用设置）
| 字段 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| isDarkMode | bool | false | 深色模式 |
| language | String | 'zh' | 语言 |
| notificationsEnabled | bool | true | 通知开关 |
| breakfastStartHour | int | 7 | 早餐时间 |
| lunchStartHour | int | 12 | 午餐时间 |
| dinnerStartHour | int | 18 | 晚餐时间 |
| isPro | bool | false | 是否 Pro |
| proExpiryDate | DateTime? | null | 订阅到期时间 |
| autoSaveToFoodLibrary | bool | false | 是否自动保存识别出的新食物到我的食物库 |
| volcengineImageDetail | String | 'low' | 图片分析模式，`low/high` |
| volcengineThinkingMode | String | 'disabled' | 估重推理模式，`disabled/enabled` |
| llmProvider | LlmProvider | supabase | 当前对话服务提供商 |
| geminiApiKey | String | '' | Gemini API Key |
| geminiModelName | String | 'gemini-2.0-flash' | Gemini 模型名 |
| deepSeekApiKey | String | '' | DeepSeek API Key |
| deepSeekModelName | String | 'deepseek-chat' | DeepSeek 模型名 |
| openAiApiKey | String | '' | OpenAI API Key |
| openAiModelName | String | 'gpt-4o-mini' | OpenAI 模型名 |
| customBaseUrl | String | '' | 自定义 LLM 服务地址 |
| customApiKey | String | '' | 自定义 LLM 服务 API Key |
| customModelName | String | '' | 自定义 LLM 模型名 |
| customSystemPrompt | String | '' | 追加给 AI 顾问的自定义提示词 |
| macroStrategy | MacroStrategy | balanced | 营养分配策略 |
| customCarbRatio | double | 0.50 | 自定义碳水比例 |
| customProteinRatio | double | 0.20 | 自定义蛋白比例 |
| customFatRatio | double | 0.30 | 自定义脂肪比例 |

### 枚举定义
```
MealType:       breakfast, lunch, dinner, snack
UserGender:     male, female
UserGoal:       loseWeight, maintain, gainWeight
LlmProvider:    supabase, gemini, deepSeek, openAI, custom
MacroStrategy:  balanced, lowCarb, highProtein, custom
AiChatRole:     user, assistant
```

---

## 页面地图

### MainShell（5 Tab 底部导航）
- Tab 0: Home（首页）
- Tab 1: Stats（统计）
- Tab 2: History（历史）
- Tab 3: AI Advisor（AI 顾问）
- Tab 4: Settings（设置）

### Home（首页）
- 入口：App 启动 / Tab 切换
- 展示：问候语 + 热量汇总卡片 + 活动轮播 + 饮食时间线
- 操作：悬浮菜单 → 添加食物/运动/饮水/体重
- 状态：normal / empty / loading
- 跳转：→ AddRecord / ExerciseDetail / WaterDetail

### AddRecord（添加记录）
- 入口：Home 悬浮菜单
- Tab 切换：食物 / 运动 / 饮水 / 体重
- 食物子流程：拍照识别 → 确认结果 / 手动搜索 → 选择食物 → 输入份量 → 保存
- 状态：idle / capturing / recognizing / result / editing / saving
- 跳转：→ FoodDatabaseSearch / 拍照

### FoodDatabase（食物库搜索）
- 入口：AddRecord 食物 Tab
- 功能：搜索官方食物库 / 我的自定义食物 / 餐食模板
- 状态：idle / searching / results / empty / selected
- 跳转：→ FoodDetailEdit / CreateMeal

### Stats（统计）
- 入口：Tab 切换
- 展示：热量趋势图 / 营养素分布 / 周/月报告
- 状态：normal / empty / loading

### History（历史）
- 入口：Tab 切换
- 展示：按日期分组的食物记录列表
- 操作：查看详情 / 删除
- 状态：normal / empty / loading
- 跳转：→ HistoryDetail

### AI Advisor（AI 顾问）
- 入口：Tab 切换
- 功能：本地健康简报 + 快捷提问 + 对话式健康建议 + 会话历史
- 状态：idle / loading / success / error
- 数据：Hive 本地保存 `AiChatSession`

### Settings（设置）
- 入口：Tab 切换
- 子页面：个人资料 / 健康数据 / AI 服务设置 / 通用设置 / 膳食时间 / 通知 / 数据管理 / 关于
- 跳转：→ 各子页面 / Paywall / RedeemCode

### Onboarding（新手引导，13 步）
- 入口：首次启动
- 流程：欢迎 → 性别 → 活动 → 身高体重 → 生日 → 目标 → 目标体重 → 结果 → 速度 → 通知 → 完成 → 生成中 → 计划摘要
- 状态：每个步骤有独立状态

---

## 状态管理规则

### 状态表达
- 用 enum，不用多个 boolean
- 命名：`XxxState { idle, loading, success, error, empty }`

### 示例
```dart
enum RecognitionState {
  idle,
  imageSelected,
  recognizing,
  success,
  lowConfidence,
  noFoodDetected,
  networkError,
  timeout,
}
```

### Riverpod 使用
- 简单状态用 `Provider` / `StateProvider`
- 异步数据用 `FutureProvider` / `StreamProvider`
- 复杂逻辑用 `StateNotifierProvider`

---

## 依赖版本锁定

当前使用的包和版本（来自 pubspec.yaml）：

| 包 | 用途 |
|----|------|
| flutter_riverpod | 状态管理 |
| go_router | 导航 |
| hive + hive_flutter | 本地数据库 |
| dio | HTTP 请求 |
| image_picker | 图片选择 |
| supabase_flutter | Supabase SDK |
| in_app_purchase | 内购 |
| path_provider | 路径 |
| intl | 国际化 |
| shared_preferences | 轻量存储 |
| uuid | UUID 生成 |

---

## 变更日志

| 日期 | 变更 |
|------|------|
| 2026-05-05 | 初始版本：5 Tab + Hive + 火山引擎 + Supabase |
| 2026-06-09 | 新增 AI 本地会话模型与顾问页会话历史持久化说明 |
