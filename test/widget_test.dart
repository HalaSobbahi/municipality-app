
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:municipality_app/main.dart';

void main() {
  testWidgets('App starts successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      MyApp(
        initialLocale: const Locale('en'),
        savedLanguage: 'en',
        onboardingCompleted: true,
        supabaseFuture: Future<bool>.value(true),
      ),
    );

    await tester.pump();

    expect(find.byType(MyApp), findsOneWidget);
  });
}
