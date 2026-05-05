---
version: alpha
name: "ShiguangJi (食光机)"
description: "AI 饮食记录 App - 温暖活力卡片化风格"
colors:
  primary: "#FF9500"
  primaryLight: "#FFB340"
  primaryDark: "#E68600"
  success: "#34C759"
  info: "#007AFF"
  warning: "#FF9500"
  danger: "#FF3B30"
  water: "#00C7BE"
  textPrimary: "#000000"
  textSecondary: "#8E8E93"
  separator: "#C6C6C8"
  background: "#F2F2F7"
  cardBg: "#FFFFFF"
  fill: "#E5E5EA"
typography:
  largeTitle:
    fontFamily: "PingFang SC"
    fontSize: "34px"
    fontWeight: 700
    letterSpacing: "0.37px"
  title1:
    fontFamily: "PingFang SC"
    fontSize: "28px"
    fontWeight: 400
    letterSpacing: "0.36px"
  title2:
    fontFamily: "PingFang SC"
    fontSize: "22px"
    fontWeight: 400
    letterSpacing: "0.35px"
  title3:
    fontFamily: "PingFang SC"
    fontSize: "20px"
    fontWeight: 400
    letterSpacing: "0.38px"
  headline:
    fontFamily: "PingFang SC"
    fontSize: "17px"
    fontWeight: 600
    letterSpacing: "-0.41px"
  body:
    fontFamily: "PingFang SC"
    fontSize: "17px"
    fontWeight: 400
    letterSpacing: "-0.41px"
  subheadline:
    fontFamily: "PingFang SC"
    fontSize: "15px"
    fontWeight: 400
    letterSpacing: "-0.24px"
  caption1:
    fontFamily: "PingFang SC"
    fontSize: "12px"
    fontWeight: 400
    letterSpacing: "0px"
  caption2:
    fontFamily: "PingFang SC"
    fontSize: "11px"
    fontWeight: 400
    letterSpacing: "0.07px"
rounded:
  xs: "6px"
  sm: "8px"
  md: "10px"
  base: "12px"
  lg: "14px"
  xl: "16px"
  xxl: "18px"
  pill: "24px"
  full: "999px"
spacing:
  xs: "3px"
  sm: "6px"
  md: "8px"
  base: "12px"
  lg: "14px"
  xl: "16px"
  xxl: "20px"
  xxxl: "24px"
  pageHorizontal: "16px"
  cardPadding: "12px"
components:
  floatingActionButton:
    backgroundColor: "{colors.primary}"
    textColor: "#FFFFFF"
    rounded: "{rounded.full}"
    padding: "16px"
    size: "56px"
  summaryCard:
    backgroundColor: "{colors.cardBg}"
    rounded: "{rounded.xl}"
    padding: "{spacing.cardPadding}"
  timelineItemCard:
    backgroundColor: "{colors.cardBg}"
    rounded: "{rounded.base}"
    padding: "{spacing.base}"
  primaryButton:
    backgroundColor: "{colors.primary}"
    textColor: "#FFFFFF"
    rounded: "{rounded.base}"
    padding: "12px"
    typography: "{typography.headline}"
  settingsRow:
    backgroundColor: "{colors.cardBg}"
    rounded: "{rounded.base}"
    padding: "{spacing.base}"
  navigationBar:
    backgroundColor: "{colors.cardBg}"
    textColor: "{colors.primary}"
    rounded: "{rounded.full}"
  foodRowItem:
    backgroundColor: "{colors.cardBg}"
    rounded: "{rounded.base}"
    padding: "{spacing.base}"
  shareCard:
    backgroundColor: "{colors.primary}"
    textColor: "#FFFFFF"
    rounded: "{rounded.pill}"
    padding: "{spacing.xxxl}"
  aiChatBubbleUser:
    backgroundColor: "{colors.primary}"
    textColor: "#FFFFFF"
    rounded: "{rounded.lg}"
    padding: "{spacing.base}"
  aiChatBubbleAI:
    backgroundColor: "rgba(255,149,0,0.1)"
    textColor: "{colors.textPrimary}"
    rounded: "{rounded.lg}"
    padding: "{spacing.base}"
  waterTrackerCard:
    backgroundColor: "{colors.cardBg}"
    rounded: "{rounded.xl}"
    textColor: "{colors.water}"
  activityCarousel:
    backgroundColor: "{colors.cardBg}"
    rounded: "{rounded.xl}"
    padding: "{spacing.cardPadding}"
---

## Overview

食光机是一个 AI 驱动的饮食记录 App，核心功能包括：
拍照识别食物、手动搜索食物库、热量/营养素追踪、AI 健康顾问、数据统计与分享。

设计语言：温暖活力，卡片化布局，圆角柔和，橙色品牌贯穿。
遵循 iOS Human Interface Guidelines，使用系统字体和原生控件风格。

## Colors

### 品牌主色
- **Primary (#FF9500)**: 橙色 — 按钮、选中态、品牌标识、热量环。
- **Primary Light (#FFB340)**: 浅橙 — 渐变终点。
- **Primary Dark (#E68600)**: 深橙 — 备用强调。

### 语义色
- **Success (#34C759)**: 绿色 — 运动、已达目标、已添加。
- **Info (#007AFF)**: 蓝色 — 蛋白质、体重增加、JSON 导出。
- **Danger (#FF3B30)**: 红色 — 热量超标、删除、错误。
- **Water (#00C7BE)**: 青色 — 饮水相关 UI。

### 中性色
- **Text Primary (#000000)**: 正文、标题。
- **Text Secondary (#8E8E93)**: 副标题、描述。
- **Background (#F2F2F7)**: 页面背景 (iOS grouped style)。
- **Card (#FFFFFF)**: 卡片背景。
- **Fill (#E5E5EA)**: 占位、禁用态。

### 渐变
- **品牌渐变**: `linear-gradient(135deg, #FF9500 0%, #FFD60A 100%)` — 按钮、热量环。
- **分享渐变**: `linear-gradient(135deg, #FF9500 0%, #FF3B30 100%)` — 分享卡片。
- **AI 渐变**: `linear-gradient(135deg, #FF9500 0%, #FF375F 100%)` — AI 图标。
- **饮水渐变**: `linear-gradient(180deg, rgba(0,122,255,0.4) 0%, rgba(0,122,255,0.7) 100%)`。

### 营养素色
- **蛋白**: #007AFF (蓝)
- **脂肪**: #FFD60A (黄)
- **碳水**: #34C759 (绿)
- **热量**: #FF9500 (橙)

### 餐次色
- **早餐**: #FF9500 (橙)
- **午餐**: #FFD60A (黄)
- **晚餐**: #FF9500 (橙)
- **加餐**: #BF5AF2 (紫)

## Typography

全部使用系统字体 (PingFang SC / SF Pro)。

| 名称 | 字号 | 字重 | 使用场景 |
|------|------|------|----------|
| largeTitle | 34px | 700 | 首页问候语 |
| title1 | 28px | 400 | 一级页面标题 |
| title2 | 22px | 400 | 食物名称、二级标题 |
| title3 | 20px | 400 | 三级标题 |
| headline | 17px | 600 | 卡片标题、按钮（最常用） |
| body | 17px | 400 | 正文描述 |
| subheadline | 15px | 400 | 副标题、次要信息 |
| caption1 | 12px | 400 | 标签、时间戳 |
| caption2 | 11px | 400 | 最小文字 |

### 特殊数字字体
| 场景 | 字号 | 字重 | 字体设计 |
|------|------|------|----------|
| 热量大数字 | 38px | 700 | 标准 |
| 体重选择器 | 80px | 700 | Rounded |
| 数字选择器 | 48px | 700 | Rounded |
| 统计页热量 | 28px | 700 | Rounded |
| 兑换码 | 18px | 500 | Monospaced |

## Layout

- **页面水平边距**: 16px
- **卡片内边距**: 12px
- **Section 间距**: 24px
- **列表行间距**: 0-4px (紧凑) 或 8-12px (松散)
- **VStack/HStack spacing**: 常用 4/8/12/16/20/24px

## Elevation & Depth

| 层级 | blur | offsetY | opacity | 用途 |
|------|------|---------|---------|------|
| subtle | 2 | 1 | 5% | 设置行、列表项 |
| card | 3 | 2 | 8% | 时间线卡片 |
| medium | 5 | 2 | 5% | 弹窗、浮层 |
| elevated | 10 | 4 | 10% | 悬浮按钮 |
| brand | 8 | 4 | 40% orange | 品牌色按钮 |

遮罩: 半透明黑色 `rgba(0,0,0,0.3)` 用于悬浮菜单展开。

## Shapes

| 圆角 | 用途 |
|------|------|
| 6px | 极小组件 |
| 8px | 小按钮、小标签 |
| 10-12px | 设置行、列表行 |
| 14-16px | 卡片、输入框（主要容器） |
| 18-20px | 大卡片、浮层 |
| 24px | 药丸按钮、分享卡片 |
| 999px | 圆形头像、圆形按钮 |

## Components

### floatingActionButton
首页右下角悬浮 '+' 按钮，56px，品牌橙色，白色图标 24px bold。
展开后显示 4 个子菜单：饮水(青)、体重(蓝)、运动(绿)、食物(橙)。
展开动画: spring(response 0.5, damping 0.7)，按钮旋转 45°。

### summaryCard
首页热量汇总卡片。包含热量环 (100px, 10px 线宽)、大数字 (38px bold)、营养素三列。

### timelineItemCard
饮食时间线记录行。左侧餐次颜色背景 + 图标，中间食物名+份量，右侧热量。

### nutrientPill
营养素小标签：颜色圆点 + 名称 + 数值。蛋白蓝、脂肪黄、碳水绿、热量橙。

### foodRowItem
食物搜索结果行。左侧图标(橙色背景)、名称(title2)、详情(caption)、选择按钮(橙→绿)。

### primaryButton
主按钮：品牌橙背景、白色文字(headline)、12px 圆角、品牌阴影。

### navigationBar
底部导航栏：5 个 Tab，选中态橙色 + 橙色半透明指示器。

## Do's and Don'ts

### Do
- 交互元素统一使用 {colors.primary} 橙色
- 卡片统一 16px 圆角
- 数字优先用 Rounded 字体
- 营养素三色全局一致 (蓝/黄/绿)
- 阴影使用预设层级

### Don't
- 不用 Primary 以外的颜色做主 CTA
- 不超过 10% opacity 的阴影
- 不用小于 11px 的字体
- 同一页面最多 2 种圆角层级
- 不在文字上直接叠品牌渐变 (需遮罩)
