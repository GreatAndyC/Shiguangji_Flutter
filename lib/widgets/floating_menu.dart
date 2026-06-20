import 'package:flutter/material.dart';

import '../config/design_system.dart';

class FloatingMenuItemData {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;
  final Key? itemKey;

  const FloatingMenuItemData({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
    this.itemKey,
  });
}

class FloatingMenu extends StatefulWidget {
  final List<FloatingMenuItemData> items;
  final bool? isExpanded;
  final ValueChanged<bool>? onExpandedChanged;
  final Key? toggleKey;

  const FloatingMenu({
    super.key,
    required this.items,
    this.isExpanded,
    this.onExpandedChanged,
    this.toggleKey,
  });

  @override
  State<FloatingMenu> createState() => _FloatingMenuState();
}

class _FloatingMenuState extends State<FloatingMenu>
    with SingleTickerProviderStateMixin {
  static const double _toggleButtonSize =
      AppSpacing.huge + AppSpacing.xxl + AppSpacing.sm;
  static const double _itemIconSize = AppSpacing.huge + AppSpacing.base;

  late final AnimationController _controller;
  late final Animation<double> _rotation;
  bool _internalExpanded = false;

  bool get _isControlled => widget.isExpanded != null;
  bool get _isExpanded => widget.isExpanded ?? _internalExpanded;

  @override
  void initState() {
    super.initState();
    _internalExpanded = widget.isExpanded ?? false;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: _isExpanded ? 1 : 0,
    );
    _rotation = Tween<double>(begin: 0, end: 0.125).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(covariant FloatingMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != null &&
        widget.isExpanded != oldWidget.isExpanded) {
      _syncAnimation(widget.isExpanded!);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncAnimation(bool expanded) {
    if (expanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _setExpanded(bool expanded) {
    if (!_isControlled) {
      setState(() {
        _internalExpanded = expanded;
      });
    }
    widget.onExpandedChanged?.call(expanded);
    _syncAnimation(expanded);
  }

  void _toggle() {
    _setExpanded(!_isExpanded);
  }

  void _close() {
    if (_isExpanded) {
      _setExpanded(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ...widget.items.reversed.map(_buildMenuItem),
        const SizedBox(height: AppSpacing.base),
        RotationTransition(
          turns: _rotation,
          child: GestureDetector(
            key: widget.toggleKey,
            onTap: _toggle,
            child: Container(
              width: _toggleButtonSize,
              height: _toggleButtonSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: AppSpacing.md,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.add,
                size: 24,
                color: AppColors.cardBg,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(FloatingMenuItemData item) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: _isExpanded ? 1 : 0),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          alignment: Alignment.centerRight,
          child: Opacity(
            opacity: value.clamp(0, 1),
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.base),
              child: GestureDetector(
                key: item.itemKey,
                onTap: !_isExpanded
                    ? null
                    : () {
                        _close();
                        item.onTap();
                      },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.base,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusFull),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.textPrimary.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.title,
                            style: AppTextStyles.subheadline.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.base),
                          Container(
                            width: _itemIconSize,
                            height: _itemIconSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: item.color,
                              boxShadow: [
                                BoxShadow(
                                  color: item.color.withValues(alpha: 0.28),
                                  blurRadius: AppSpacing.sm,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              item.icon,
                              size: 18,
                              color: AppColors.cardBg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
