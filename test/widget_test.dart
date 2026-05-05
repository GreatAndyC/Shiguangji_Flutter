import 'package:flutter_test/flutter_test.dart';
import 'package:shiguangji_flutter/app.dart';

void main() {
  testWidgets('App renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ShiguangJiApp());
    expect(find.text('食光机'), findsOneWidget);
  });
}
