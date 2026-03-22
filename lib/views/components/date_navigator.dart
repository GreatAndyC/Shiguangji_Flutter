import 'package:flutter/material.dart';

class DateNavigator extends StatefulWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;

  const DateNavigator({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
  });

  @override
  State<DateNavigator> createState() => _DateNavigatorState();
}

class _DateNavigatorState extends State<DateNavigator> {
  bool _isToday = false;

  @override
  void initState() {
    super.initState();
    _checkIfToday();
  }

  void _checkIfToday() {
    final now = DateTime.now();
    _isToday = widget.selectedDate.year == now.year &&
        widget.selectedDate.month == now.month &&
        widget.selectedDate.day == now.day;
  }

  String get _displayText {
    if (_isToday) {
      return '今天';
    }
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (widget.selectedDate.year == yesterday.year &&
        widget.selectedDate.month == yesterday.month &&
        widget.selectedDate.day == yesterday.day) {
      return '昨天';
    }
    return '${widget.selectedDate.month}月${widget.selectedDate.day}日';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 日期选择按钮
        InkWell(
          onTap: () => _showDatePicker(context),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 14),
                const SizedBox(width: 4),
                Text(
                  _displayText,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const Icon(Icons.arrow_drop_down, size: 16),
              ],
            ),
          ),
        ),
        // 回到今天按钮 (仅非今天显示)
        if (!_isToday) ...[
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              widget.onDateChanged(DateTime.now());
              setState(() => _isToday = true);
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Colors.orange,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, size: 14, color: Colors.white),
            ),
          ),
        ],
      ],
    );
  }

  void _showDatePicker(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: widget.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.orange,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      widget.onDateChanged(date);
      setState(() {
        final now = DateTime.now();
        _isToday = date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;
      });
    }
  }
}
