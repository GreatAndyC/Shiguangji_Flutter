import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('食光机'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              // TODO: 日期选择器
            },
          ),
        ],
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // TODO: HomeGreetingHeader - 打招呼头部
            // TODO: SummaryCard - 今日热量汇总卡片
            // TODO: DailyActivityCarouselView - 活动/饮水/体重轮播
            // TODO: DietTimelineView - 饮食时间线
            Center(child: Text('首页 - 待实现')),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: 打开添加记录菜单
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
