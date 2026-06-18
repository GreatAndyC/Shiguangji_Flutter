import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiguangji_flutter/widgets/home_greeting_header.dart';

void main() {
  testWidgets('首页问候头部可渲染', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: HomeGreetingHeader(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('朋友'), findsOneWidget);
    expect(find.text('要开始记录今天的“食光之旅”了吗？'), findsOneWidget);
  });
}
