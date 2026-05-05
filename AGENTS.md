# 食光机 Flutter — AI 开发规则

每次 AI 读项目时自动加载。违反规则的代码不要合并。

---

## 核心约束

1. **不允许多个 boolean 拼状态** — 用 enum 表达页面状态（idle/loading/success/error/empty）
2. **不允许写死颜色/间距/圆角** — 必须用 `AppColors` / `AppSpacing` / `AppRadius`（见 DESIGN.md）
3. **不允许 View 里写业务逻辑** — 逻辑放 ViewModel，View 只负责展示
4. **不允许 API 请求写进 View** — 必须走 Service 层
5. **不允许重复组件** — 先搜 `lib/widgets/`，有的就复用
6. **不允许一次性改整个项目** — 每次只改一个页面或一个功能
7. **不允许新增字段不说明原因** — 数据模型变更必须在 ARCHITECTURE.md 里同步

## 分层规则（必须遵守）

```
screens/     → 页面，只组合组件，不写业务逻辑
viewmodels/  → 页面状态 + 业务逻辑调度
services/    → API 调用、数据库操作、第三方 SDK
models/      → 纯数据结构，不依赖任何框架
providers/   → Riverpod Provider 定义
widgets/     → 可复用 UI 组件
config/      → 常量、主题、Design Token
```

依赖方向：screens → viewmodels → services → models
不允许反向依赖。

## 文件命名

- 页面：`xxx_screen.dart`
- ViewModel：`xxx_viewmodel.dart`
- 组件：`xxx_widget.dart` 或语义名（如 `food_card.dart`）
- Service：`xxx_service.dart`
- Model：`xxx.dart`（直接用实体名）

## 代码风格

- 中文注释
- 枚举用 `camelCase` 命名值（`MealType.breakfast`）
- 常量用 `static const`
- 异步方法返回 `Future`，不用 `async` 除非需要 `await`

## 每次修改后的输出

AI 完成任务后必须输出：
1. 改了哪些文件
2. 影响范围
3. 测试清单（3-5 条）
4. 是否需要更新 ARCHITECTURE.md
