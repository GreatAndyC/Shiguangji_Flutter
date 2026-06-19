import 'package:flutter/material.dart';

/// 食光机 UI 设计系统
/// 从 Swift 代码精确提取，用于保证 UI 一致性
class AppColors {
  // ─── 品牌色 ───
  static const Color primary = Color(0xFFFF9500); // .orange
  static const Color primaryLight = Color(0xFFFFB340);
  static const Color primaryDark = Color(0xFFE68600);

  // ─── 强调色 ───
  static const Color success = Color(0xFF34C759); // .green
  static const Color info = Color(0xFF007AFF); // .blue
  static const Color warning = Color(0xFFFF9500); // .orange
  static const Color danger = Color(0xFFFF3B30); // .red
  static const Color water = Color(0xFF00C7BE); // .cyan
  static const Color premium = Color(0xFFAF52DE); // .purple
  static const Color xiaohongshu = Color(0xFFFF2D55); // 小红书品牌色

  // ─── 深色系 (Swift 代码中的 hex 值) ───
  static const Color darkBrown1 = Color(0xFF1A0F00); // hex:1a0f00
  static const Color darkBrown2 = Color(0xFF2D1B00); // hex:2d1b00
  static const Color darkBrown3 = Color(0xFF3D2200); // hex:3d2200

  // ─── 灰度 ───
  static const Color textPrimary = Color(0xFF000000); // .primary
  static const Color textSecondary = Color(0xFF8E8E93); // .secondary
  static const Color separator = Color(0xFFC6C6C8); // .systemGray4
  static const Color background = Color(0xFFF2F2F7); // .systemGroupedBackground
  static const Color cardBg = Color(0xFFFFFFFF); // .systemBackground
  static const Color fill = Color(0xFFE5E5EA); // .systemGray5/6
  static const Color warmTint = Color(0xFFFFF4E8);
  static const Color goldLight = Color(0xFFFFDE73);
}

/// 精确间距系统 (从 Swift 代码 .padding() / spacing: 提取)
class AppSpacing {
  // ─── 常用 padding ───
  static const double xs = 3;
  static const double sm = 6;
  static const double md = 8;
  static const double base = 12;
  static const double lg = 14;
  static const double xl = 16;
  static const double xxl = 20;
  static const double xxxl = 24;
  static const double huge = 32;

  // ─── VStack/HStack spacing ───
  static const double stackZero = 0;
  static const double stackXs = 2;
  static const double stackSm = 4;
  static const double stackMd = 8;
  static const double stackBase = 12;
  static const double stackLg = 16;
  static const double stackXl = 20;
  static const double stackXxl = 24;
  static const double stackXxxl = 28;

  // ─── 页面级间距 ───
  static const double pageHorizontal = 16;
  static const double pageTop = 16;
  static const double cardPadding = 12;
  static const double sectionSpacing = 24;

  // ─── Corner Radius (从代码提取: 6,8,10,12,14,16,18,20,24) ───
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radiusXxl = 24;
  static const double radiusFull = 999; // 圆形
}

/// 字体排版系统
/// iOS 系统字体映射到 Flutter
class AppTextStyles {
  // ─── 大标题 ───
  static const TextStyle largeTitle = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.37,
  );

  // ─── 标题 ───
  static const TextStyle title1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.36,
  );
  static const TextStyle title2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.35,
  );
  static const TextStyle title3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.38,
  );

  // ─── 正文 ───
  static const TextStyle headline = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.41,
  );
  static const TextStyle body = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.41,
  );

  // ─── 小字 ───
  static const TextStyle callout = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.32,
  );
  static const TextStyle subheadline = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.24,
  );
  static const TextStyle footnote = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.08,
  );
  static const TextStyle caption1 = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const TextStyle caption2 = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.07,
  );
}

/// 阴影系统
class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 10,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];
}
