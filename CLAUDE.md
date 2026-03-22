# 食光机 Flutter App 开发规范

---

## 项目架构

### 技术栈
- **UI**: Flutter (Dart)
- **数据**: 本地存储 (SQLite/Hive/Isar) + 云同步
- **AI**: LLMService（多 Provider 支持：Gemini/DeepSeek/Supabase）
- **架构**: MVVM + 清晰架构
- **最低版本**: iOS 12.0 / Android 5.0

### 项目结构
```
lib/
├── main.dart                    # App 入口
├── app.dart                     # App 配置
├── models/                      # 数据模型
│   ├── food/
│   │   ├── food_library_item.dart      # 食物库条目
│   │   ├── user_food_item.dart         # 用户自定义食物
│   │   ├── food_record.dart            # 饮食记录
│   │   └── selected_food_item.dart     # 添加时包装
│   ├── health/
│   │   ├── exercise_record.dart        # 运动记录
│   │   └── health_records.dart         # 健康记录
│   ├── chat/
│   │   ├── chat_session.dart           # AI 聊天会话
│   │   └── chat_message.dart           # 聊天消息
│   ├── meal_template.dart               # 餐品模板
│   └── enums/
│       └── model_enums.dart            # 枚举定义
├── viewmodels/                  # 视图模型
│   ├── home_viewmodel.dart
│   ├── add_record_viewmodel.dart
│   └── stats_viewmodel.dart
├── views/                       # 界面
│   ├── home/                    # 首页
│   ├── add_record/             # 添加记录
│   ├── food_database/          # 食物数据库
│   ├── history/                # 历史记录
│   ├── stats/                  # 统计
│   ├── settings/               # 设置
│   ├── ai_advisor/             # AI 顾问
│   ├── auth/                   # 登录注册
│   └── onboarding/             # 新用户引导
├── services/                   # 服务类
│   ├── llm_service.dart              # AI LLM 统一接口
│   ├── food_chat_rag_service.dart    # RAG 召回服务
│   ├── speech_recognition_service.dart   # 语音识别
│   ├── smart_recognition_service.dart    # 智能识别（拍照）
│   ├── csv_parser.dart                # CSV 解析
│   ├── supabase_manager.dart          # 后端认证
│   └── notification_manager.dart      # 推送通知
├── components/                  # 可复用组件
├── repositories/               # 数据仓库
├── utils/                      # 工具类
│   └── image_compression.dart
└── config/                     # 配置
    └── providers.dart          # AI Provider 配置
```

### 核心数据模型关系

```
UserFoodItem / FoodLibraryItem
    ↓
SelectedFoodItem（添加时包装）
    ↓
FoodRecord（饮食记录，关联 MealType + Date）
    ↓
DailyRecord（每日汇总，自动计算）
```

### 关键服务类说明

| 服务类 | 职责 | 关键方法 |
|--------|------|----------|
| `LLMService` | AI 对话统一接口 | `sendMessage()`, `decomposeMeal()` |
| `FoodChatRAGService` | 饮食记录 RAG 召回 | `buildContext()` |
| `SpeechRecognitionService` | 语音识别 | `startRecognizing()` |
| `CSVParser` | CSV 解析 | `parse()` |
| `SupabaseManager` | 认证 + Edge Functions | `getAccessToken()` |

### API Provider 枚举
```dart
enum LLMProvider {
  gemini,      // Google Gemini
  deepSeek,    // DeepSeek
  supabase,    // Supabase (内部代理)
  openAI,      // OpenAI / 兼容 API
  custom,      // 自定义 API
}
```

### 禁止事项
- ❌ 禁止修改应用商店相关配置
- ❌ 禁止在 `main` / `develop` 分支操作
- ❌ 禁止删除用户数据
- ❌ 禁止硬编码 API Keys（用环境变量或安全存储）
- ❌ 禁止直接访问大图片数据（用缩略图传递）

---

## Git 工作流程

### Branch 命名规范
```
feat/<功能名称>      # 新功能，如 feat/ai-consultant
fix/<问题描述>       # Bug 修复，如 fix/login-crash
refactor/<模块>     # 重构，如 refactor/home-view
chore/<任务>        # 杂项，如 chore/update-deps
docs/<内容>         # 文档更新
```

### Commit Message 规范
格式：`type: 简短描述 (#issue)`

**Type 类型：**
| type | 说明 |
|------|------|
| feat | 新功能 |
| fix | Bug 修复 |
| refactor | 重构（不改变功能） |
| perf | 性能优化 |
| style | 代码格式（不影响运行） |
| test | 测试相关 |
| chore | 构建/工具/依赖更新 |
| docs | 文档更新 |
| ui | UI 变化（不涉及逻辑） |

**格式示例：**
```
feat: 添加 AI 顾问对话功能，支持流式输出

## 改动文件
- lib/views/ai_advisor/chat_detail_view.dart
- lib/services/llm_service.dart

## 具体改动
- ChatDetailView: 实现聊天界面，支持流式输出
- LLMService: 接入 DeepSeek API 支持上下文
- 添加 Token 用量统计

## 功能变化
- 新增 AI 顾问对话功能
- 支持流式输出显示

## 验证方式
- 运行 App 测试对话场景
```

### 开发流程
1. **每次开发新功能必须创建新分支**
2. 从 `develop` 创建新分支：`git checkout -b feat/功能名` 或 `git checkout -b fix/问题名`
3. 开发完成后提交代码（遵守上述 commit 规范）
4. 自动推送到远程：`git push`（分支是独立的，不会影响 main/develop）
5. **不合并！** 等你在 GitHub 上审核后手动 Merge

### 分支限制
- ❌ 禁止操作 `main` 分支
- ❌ 禁止操作 `develop` 分支
- ✅ 只能在 `feat/*` 和 `fix/*` 分支上工作

### 禁止事项
- ❌ 禁止在 `main` 分支进行任何操作
- ❌ 禁止在 `develop` 分支进行任何操作
- ❌ 禁止合并到 `main` 或 `develop`
- ❌ 禁止 `git push -f` 强制推送
- ❌ 禁止 commit 消息过于简单（如 "update"、"fix bug"、"xxx"）
- ❌ 禁止 commit 包含敏感信息（API Keys、密码等）
- ❌ 禁止删除分支

---

## 代码修改规范

### 修改前确认
1. **确认功能状态**：先读代码确认"真的没做"或"真的有 Bug"，不要基于印象直接写
2. **读懂现有逻辑**：理解当前实现，再决定如何修改
3. **列出改动范围**：确定要改哪些文件，不要遗漏

### 优化类型判断
每次修改前必须明确：**这次优化的是什么？**

| 类型 | 说明 | 示例 |
|------|------|------|
| **UI 优化** | 视觉呈现更美观 | 颜色、布局、字体、动画 |
| **UX 优化** | 交互体验更流畅 | 减少步骤、更快响应、更符合直觉 |
| **功能增强** | 新增或改进功能 | 新功能、新特性 |
| **Bug 修复** | 修复错误行为 | 崩溃、计算错误、界面卡顿 |
| **工程化** | 代码结构/可维护性 | 重构、解耦、添加测试 |
| **性能优化** | 速度/内存/电量 | 减少计算、懒加载、缓存 |

**问题检查清单：**
- [ ] 这个修改优化了什么？是正面优化吗？
- [ ] 对用户体验有提升吗？会不会反而变差？
- [ ] 这个改动范围合理吗？会不会过度设计？
- [ ] 能不能更简单的方式实现同样的效果？

**反面案例：**
- ❌ 把 1.5 秒改成 10 秒 → UX 变差，用户要等 10 秒才能消失
- ❌ 添加一个用户不需要的功能 → 过度设计

**正确案例：**
- ✅ 把 1.5 秒改成 3 秒 → 平衡了撤销窗口和界面整洁
- ✅ 删除不必要的弹窗 → 减少用户打扰

### Schema 匹配原则
每次修改必须确保前后端匹配：
- [ ] Model 层改了 → ViewModel/View 对应改
- [ ] State 改了 → 对应的 setState/update 对应改
- [ ] API 改了 → Service 层对应改
- [ ] 新增字段 → 持久化/序列化对应改

### 完整改动清单
Commit 前必须确认：
- [ ] 改了什么文件（列出清单）
- [ ] 每个文件改了什么
- [ ] 如何验证改动正确

### Self-Review 规范
**每次代码修改后、提交前，必须进行一次自我 review。**

自我 review 必须覆盖：

1. **正确性**
   - 逻辑是否正确？有无边界情况遗漏？
   - 变量命名是否准确？
   - 有无潜在的运行时错误？

2. **影响范围**
   - 改了 A，有无牵连 B、C？
   - 是否影响其他调用点？
   - 有无破坏现有功能？

3. **一致性**
   - 是否和项目现有风格、模式一致？
   - 是否符合 Dart/Flutter idiom？
   - 错误处理是否和其他代码一致？

4. **潜在问题**
   - 有无我没注意到的地方？
   - 有无更好的实现方式？
   - 是否引入了新的技术债？

**自我 review 后才能 commit，不要写完就提交。**

---

## Commit Message 详细规范

### 必须包含的内容
每次 commit 必须说明：
1. **改了哪些文件**（完整路径）
2. **每个文件的具体改动**
3. **优化了什么功能/修复了什么问题**
4. **如何验证**（可选）

### 格式
```
type: 简短描述

## 改动文件
- 文件1.dart
- 文件2.dart

## 具体改动
- 文件1.dart: 做了什么改动
- 文件2.dart: 做了什么改动

## 功能变化
- 优化了 xxx 功能
- 修复了 xxx Bug
- 新增了 xxx 特性

## 验证方式
- 运行 App 测试 xxx 场景
```

---

## 功能开发 Checklist

每个功能开发完成前必须检查：
- [ ] 功能正常运行
- [ ] 相关界面无异常
- [ ] 数据持久化正确
- [ ] 无编译警告
- [ ] 符合代码规范

---

## Flutter 开发约定

### 命名规范
- 文件名: `snake_case.dart`
- 类名: `PascalCase`
- 变量/方法: `camelCase`
- 常量: `kCamelCase` (Flutter 惯例) 或 `SCREAMING_SNAKE_CASE`
- 枚举值: `snake_case`

### 状态管理
- 使用 Riverpod 或 Provider（待定）
- ViewModel 模式管理复杂业务逻辑
- Repository 模式封装数据访问

### 目录组织原则
- `lib/features/` 按功能模块组织代码
- `lib/shared/` 共享组件、工具、配置
- 避免过深的目录嵌套（最多 3 层）
