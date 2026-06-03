// Smoke test: uygulama crash etmeden açılır.
// Detaylı widget testleri ileriki fazlarda eklenecek.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:find_math/app.dart';
import 'package:find_math/core/providers/shared_preferences_provider.dart';

void main() {
  testWidgets('FindMathApp builds without crashing', (WidgetTester tester) async {
    // Default test surface 800×600 — splash Column dikeyde taşar.
    // Gerçek telefon boyutuna sabitle (iPhone 13).
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // SharedPreferences mock — splash → username → tutorial akışı için.
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const FindMathApp(),
      ),
    );
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
