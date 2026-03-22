/// 日期工具扩展
extension DateUtilsExtension on DateTime {
  /// 判断是否是同一天
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// 判断是否是今天
  bool get isToday {
    final now = DateTime.now();
    return isSameDay(now);
  }

  /// 判断是否是昨天
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(yesterday);
  }

  /// 获取日期的开始时间（00:00:00）
  DateTime get startOfDay {
    return DateTime(year, month, day);
  }

  /// 获取日期的结束时间（23:59:59.999）
  DateTime get endOfDay {
    return DateTime(year, month, day, 23, 59, 59, 999);
  }

  /// 格式化为日期字符串 (MM/dd)
  String get formatDate {
    return '$month/$day';
  }

  /// 格式化为时间字符串 (HH:mm)
  String get formatTime {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  /// 格式化为日期时间字符串 (MM/dd HH:mm)
  String get formatDateTime {
    return '$formatDate $formatTime';
  }
}

/// 字符串工具扩展
extension StringExtension on String {
  /// 去除所有空白字符
  String get trimAll {
    return replaceAll(RegExp(r'\s+'), '');
  }

  /// 判断是否包含中文
  bool get containsChinese {
    return RegExp(r'[\u4e00-\u9fa5]').hasMatch(this);
  }

  /// 去除中英文括号内容
  String get removeBrackets {
    return replaceAll(RegExp(r'[（）(]'), '').trim();
  }
}

/// 数字工具扩展
extension NumExtension on num {
  /// 保留指定小数位
  String toFixed(int decimals) {
    return toStringAsFixed(decimals);
  }
}
