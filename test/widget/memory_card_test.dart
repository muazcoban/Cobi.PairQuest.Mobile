import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/domain/entities/card.dart';
import 'package:pair_quest/l10n/generated/app_localizations.dart';
import 'package:pair_quest/presentation/widgets/game/memory_card.dart';

void main() {
  const card = GameCard(
    id: '3f2a9c1e-7b4d-4e8a-9f00-1234567890ab',
    pairId: 'dog',
    imageAsset: '🐶',
    position: 6,
  );

  Widget host(GameCard card, {bool reduceMotion = false, Locale locale = const Locale('tr')}) {
    return MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Center(
          child: SizedBox(
            width: 60,
            height: 72,
            child: MemoryCard(card: card, row: 2, column: 3, onTap: () {}),
          ),
        ),
      ),
    );
  }

  testWidgets('VoiceOver reads the place on the board, not the card ID', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(host(card));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Satır 2, sütun 3, kapalı'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('3f2a')), findsNothing);
    semantics.dispose();
  });

  testWidgets('a face-up card names its picture, in English too', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(host(card.copyWith(state: CardState.revealed), locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Row 2, column 3, face up, 🐶'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('with Reduce Motion the card cross-fades instead of flipping', (tester) async {
    await tester.pumpWidget(host(card, reduceMotion: true));
    await tester.pumpWidget(host(card.copyWith(state: CardState.revealed), reduceMotion: true));
    await tester.pump(const Duration(milliseconds: 50));

    // Halfway through, both faces are drawn and the picture fades in.
    expect(find.byType(Opacity), findsOneWidget);
    expect(find.byType(Transform), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('🐶'), findsOneWidget);
  });

  // Android sends "less motion" when the animation scale is off; Flutter then
  // runs animations at 5% speed and the card used to change in one frame.
  testWidgets('the cross-fade keeps its length when the system shortens animations',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(host(card, reduceMotion: true));
    await tester.pumpWidget(host(card.copyWith(state: CardState.revealed), reduceMotion: true));
    await tester.pump(const Duration(milliseconds: 125));

    final opacity = tester.widget<Opacity>(find.byType(Opacity)).opacity;
    expect(opacity, greaterThan(0.2));
    expect(opacity, lessThan(0.8));

    await tester.pumpAndSettle();
    expect(find.byType(Opacity), findsNothing);
    expect(find.text('🐶'), findsOneWidget);
  });

  testWidgets('a mismatched card shakes first and turns back afterwards', (tester) async {
    final revealed = card.copyWith(state: CardState.revealed);
    await tester.pumpWidget(host(revealed));
    await tester.pumpAndSettle();

    await tester.pumpWidget(host(revealed.copyWith(state: CardState.hidden)));
    // The 300 ms shake runs first: the picture is still showing.
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('🐶'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('🐶'), findsNothing);
  });

  testWidgets('the picture ignores the Dynamic Type size', (tester) async {
    await tester.pumpWidget(host(card.copyWith(state: CardState.revealed), reduceMotion: true));
    await tester.pumpAndSettle();

    final emoji = tester.widget<Text>(find.text('🐶'));
    expect(emoji.textScaler, TextScaler.noScaling);
  });
  testWidgets('a matched card shows a check mark, not only its green colour', (tester) async {
    await tester.pumpWidget(host(card.copyWith(state: CardState.matched)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('matched-mark')), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets('a face-up card that is not matched has no check mark', (tester) async {
    await tester.pumpWidget(host(card.copyWith(state: CardState.revealed)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('matched-mark')), findsNothing);
  });
}
