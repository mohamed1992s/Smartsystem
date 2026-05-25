// Smoke test ensures the app boots without throwing.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spfs_mobile/main.dart';

void main() {
  testWidgets('App boots', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SpfsApp()));
    await tester.pump();
    expect(find.byType(MaterialApp), findsWidgets);
  });
}
