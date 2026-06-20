import 'package:flutter/material.dart';

import '../config/design_system.dart';
import 'ai_chat/ai_chat_screen.dart';
import 'history/history_screen.dart';
import 'home/home_screen.dart';
import 'settings/settings_screen.dart';
import 'stats/stats_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    StatsScreen(),
    HistoryScreen(),
    AiChatScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: _IosTabBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
    );
  }
}

class _IosTabBar extends StatelessWidget {
  static const double _tabBarHeight =
      AppSpacing.huge * 2 + AppSpacing.lg + AppSpacing.md;
  static const double _tabIconSize = AppSpacing.huge - 1;
  static const double _tabLabelGap = AppSpacing.stackXs;

  final int currentIndex;
  final ValueChanged<int> onTap;

  const _IosTabBar({
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = <_IosTabItem>[
    _IosTabItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: '主页',
    ),
    _IosTabItem(
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart,
      label: '统计',
    ),
    _IosTabItem(
      icon: Icons.history_outlined,
      selectedIcon: Icons.history,
      label: '历史',
    ),
    _IosTabItem(
      icon: Icons.auto_awesome_outlined,
      selectedIcon: Icons.auto_awesome,
      label: 'AI 顾问',
    ),
    _IosTabItem(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      label: '设置',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        border: Border(
          top: BorderSide(
            color: AppColors.separator.withValues(alpha: 0.28),
            width: 0.7,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: _tabBarHeight,
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = index == currentIndex;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isSelected ? item.selectedIcon : item.icon,
                          size: _tabIconSize,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(height: _tabLabelGap),
                        Text(
                          item.label,
                          style: AppTextStyles.caption1.copyWith(
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _IosTabItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _IosTabItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}
