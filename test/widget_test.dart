// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_master/main.dart';

void main() {
  testWidgets('TaskMaster launches and displays title', (WidgetTester tester) async {
    await tester.pumpWidget(const TaskMasterApp());

    expect(find.text('TaskMaster'), findsOneWidget);
    expect(find.text('Produtividade simplificada'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
