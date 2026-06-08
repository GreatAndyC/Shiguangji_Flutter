import 'package:flutter/material.dart';
import '../config/design_system.dart';

/// 悬浮菜单项数据
class FloatingMenuItemData {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const FloatingMenuItemData({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });
}

/// 可展开的悬浮菜单 FAB
class FloatingMenu extends StatefulWidget {
  final List<FloatingMenuItemData> items;

  const FloatingMenu({super.key, required this.items});

  @override
  State<FloatingMenu> createState() => _FloatingMenuState();
}

class _FloatingMenuState extends State<FloatingMenu>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _rotation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _rotation = Tween<double>(begin: 0, end: 0.125).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _isExpanded = !_isExpanded);
    if (_isExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _close() {
    if (_isExpanded) {
      setState(() => _isExpanded = false);
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // 菜单项
        if (_isExpanded) ...[
          // 遮罩层
          GestureDetector(
            onTap: _close,
            child: Container(
              color: Colors.black.withValues(alpha: 0.3),
            ),
          ),
        ],
        // 菜单项列表
        ...widget.items.reversed.map((item) => _buildMenuItem(item)),
        const SizedBox(height: 12),
        // FAB 按钮
        RotationTransition(
          turns: _rotation,
          child: GestureDetector(
            onTap: _toggle,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.primary, Color(0xFFFFCC00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.add, size: 28, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(FloatingMenuItemData item) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: _isExpanded ? 1 : 0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          alignment: Alignment.centerRight,
          child: Opacity(
            opacity: value,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () {
                  _close();
                  item.onTap();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 标签
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        item.title,
                        style: AppTextStyles.subheadline.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // 图标
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: item.color,
                        boxShadow: [
                          BoxShadow(
                            color: item.color.withValues(alpha: 0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(item.icon, color: Colors.white, size: 20),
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
