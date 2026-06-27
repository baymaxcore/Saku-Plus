// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:manajemen_keuangan/main.dart';

void main() {
  testWidgets('App entry smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SakuPlusApp());
    await tester.pumpAndSettle();

    expect(find.text('Saku+'), findsOneWidget);
    expect(find.text('Kelola Keuanganmu dengan Mudah'), findsOneWidget);
  });
}
