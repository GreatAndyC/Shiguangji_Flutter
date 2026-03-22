import 'package:flutter/material.dart';

// MARK: - Content View (Root)
class ContentView extends StatefulWidget {
  const ContentView({super.key});

  @override
  State<ContentView> createState() => _ContentViewState();
}

class _ContentViewState extends State<ContentView> {
  final bool _isLoggedIn = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLoginState();
  }

  void _checkLoginState() {
    // TODO: 检查登录状态
    // 模拟加载状态
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
          // _isLoggedIn = true; // 实际应从AppSettings读取
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.orange),
        ),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _isLoggedIn
          ? const MainTabView()
          : const OnboardingFlowView(),
    );
  }
}

// MARK: - Main Tab View
class MainTabView extends StatefulWidget {
  const MainTabView({super.key});

  @override
  State<MainTabView> createState() => _MainTabViewState();
}

class _MainTabViewState extends State<MainTabView> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _buildHomeTab(),
          _buildStatsTab(),
          _buildHistoryTab(),
          _buildAIAdvisorTab(),
          _buildSettingsTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        onTap: (index) => setState(() => _selectedTab = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: '主页',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: '统计',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: '历史',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_awesome),
            label: 'AI 顾问',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: '设置',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    // TODO: 实现首页
    return const Scaffold(
      body: Center(child: Text('首页')),
    );
  }

  Widget _buildStatsTab() {
    // TODO: 实现统计页
    return const Scaffold(
      body: Center(child: Text('统计')),
    );
  }

  Widget _buildHistoryTab() {
    // TODO: 实现历史页
    return const Scaffold(
      body: Center(child: Text('历史')),
    );
  }

  Widget _buildAIAdvisorTab() {
    // TODO: 实现AI顾问页
    return const Scaffold(
      body: Center(child: Text('AI 顾问')),
    );
  }

  Widget _buildSettingsTab() {
    // TODO: 实现设置页
    return const Scaffold(
      body: Center(child: Text('设置')),
    );
  }
}

// MARK: - Onboarding Flow View
class OnboardingFlowView extends StatelessWidget {
  const OnboardingFlowView({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: 实现引导流程
    return const Scaffold(
      body: Center(child: Text('引导页')),
    );
  }
}
