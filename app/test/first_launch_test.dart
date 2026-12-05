// A new install (no saved settings) opens on the onboarding, through the real home screen
// (2026-11-28, before the production release). Its own file: `store` is set once per file.
import 'package:early_bird/l10n/app_localizations.dart';
import 'package:early_bird/main.dart';
import 'package:early_bird/store.dart';
import 'package:early_bird/ui/onboarding.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('first launch: the home screen opens the onboarding', (
    tester,
  ) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    for (final channel in [
      'flutter.baseflow.com/permissions/methods',
      'early_bird/wake',
    ]) {
      messenger.setMockMethodCallHandler(
        MethodChannel(channel),
        (_) async => 1,
      );
    }
    SharedPreferences.setMockInitialValues({}); // a new install
    store = await Store.load();
    expect(store.onboarded, isFalse);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
    await tester.pump(); // the post-frame callback pushes the onboarding
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Early Bird'), findsOneWidget); // its welcome page
    expect(find.text('Skip'), findsOneWidget);
  });
}
