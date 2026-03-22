import 'package:flutter/material.dart';

class FloatingMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const FloatingMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FloatingMenu extends StatefulWidget {
  final VoidCallback onDietTap;
  final VoidCallback onExerciseTap;
  final VoidCallback onWeightTap;
  final VoidCallback onWaterTap;

  const FloatingMenu({
    super.key,
    required this.onDietTap,
    required this.onExerciseTap,
    required this.onWeightTap,
    required this.onWaterTap,
  });

  @override
  State<FloatingMenu> createState() => _FloatingMenuState();
}

class _FloatingMenuState extends State<FloatingMenu>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(begin: 0, end: 0.125).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isExpanded) ...[
          FloatingMenuItem(
            icon: Icons.restaurant,
            title: '饮食',
            color: Colors.orange,
            onTap: () {
              _toggle();
              widget.onDietTap();
            },
          ),
          const SizedBox(height: 12),
          FloatingMenuItem(
            icon: Icons.directions_run,
            title: '运动',
            color: Colors.green,
            onTap: () {
              _toggle();
              widget.onExerciseTap();
            },
          ),
          const SizedBox(height: 12),
          FloatingMenuItem(
            icon: Icons.monitor_weight,
            title: '体重',
            color: Colors.blue,
            onTap: () {
              _toggle();
              widget.onWeightTap();
            },
          ),
          const SizedBox(height: 12),
          FloatingMenuItem(
            icon: Icons.water_drop,
            title: '饮水',
            color: Colors.cyan,
            onTap: () {
              _toggle();
              widget.onWaterTap();
            },
          ),
          const SizedBox(height: 12),
        ],
        FloatingActionButton(
          onPressed: _toggle,
          child: RotationTransition(
            turns: _rotationAnimation,
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
