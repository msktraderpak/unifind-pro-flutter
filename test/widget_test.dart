// File: test/widget_test.dart
// Purpose: Basic smoke test verifying UniFindApp builds without crashing.

import 'package:flutter_test/flutter_test.dart';
import 'package:unifind_campus/main.dart';

void main() {
  testWidgets('UniFindApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const UniFindApp(initialDarkMode: false));
    expect(find.byType(UniFindApp), findsOneWidget);
  });
}