import 'package:flutter/material.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('历史'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('历史记录页面'),
      ),
    );
  }
}
