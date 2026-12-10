import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/l10n/generated/app_localizations.dart';
import 'package:pair_quest/presentation/screens/levels/level_select_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('VoiceOver reads the stars as a count and the lock as a word', (tester) async {
    // A tablet: the test font draws every glyph as a full square, which
    // overflows the header on a phone width in tests but not on a device.
    tester.view.physicalSize = const Size(2048, 2732);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const LevelSelectScreen(),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Level 1 is open with no stars; level 2 is locked. The card merges its
    // texts into one label, so the stars are a part of it.
    expect(find.bySemanticsLabel(RegExp('0 of 3 stars')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Locked')), findsWidgets);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });
}
