import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/core/constants/game_config.dart';
import 'package:pair_quest/core/services/audio_service.dart';
import 'package:pair_quest/core/services/wallet_sync_service.dart';
import 'package:pair_quest/domain/entities/card.dart';
import 'package:pair_quest/domain/entities/game.dart';
import 'package:pair_quest/domain/entities/local_seating.dart';
import 'package:pair_quest/domain/entities/player.dart';
import 'package:pair_quest/l10n/generated/app_localizations.dart';
import 'package:pair_quest/presentation/providers/game_provider.dart';
import 'package:pair_quest/presentation/providers/settings_provider.dart';
import 'package:pair_quest/presentation/providers/wallet_provider.dart';
import 'package:pair_quest/presentation/screens/game/game_screen.dart';
import 'package:pair_quest/presentation/screens/multiplayer/multiplayer_lobby_screen.dart';
import 'package:pair_quest/presentation/widgets/game/local_turn_widgets.dart';
import 'package:pair_quest/presentation/widgets/game/memory_card.dart';
import 'package:pair_quest/presentation/widgets/game/multiplayer_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Audio stand-in: the real service creates platform audio players.
class _SilentAudioService implements AudioService {
  @override
  void setSoundEnabled(bool enabled) {}
  @override
  void setMusicEnabled(bool enabled) {}
  @override
  Future<void> playSound(SoundEffect effect) async {}
  @override
  Future<void> playBackgroundMusic() async {}
  @override
  Future<void> stopBackgroundMusic() async {}
  @override
  Future<void> pauseBackgroundMusic() async {}
  @override
  Future<void> resumeBackgroundMusic() async {}
  @override
  bool get isMusicPlaying => false;
  @override
  void dispose() {}
}

/// A guest who never signs in, so nothing needs a Firebase app.
class _GuestWalletSync extends WalletSyncService {
  _GuestWalletSync() : super(firestore: FakeFirebaseFirestore(), signedInUserId: () => null);

  @override
  Stream<User?> get authStateChanges => const Stream.empty();
}

const _ayse = Player(id: 'a', name: 'Ayşe', colorIndex: 0, score: 200, matches: 2);
const _mehmet = Player(id: 'm', name: 'Mehmet', colorIndex: 1, score: 100, matches: 1);

/// Wraps [child] in a localized app. [padding] stands in for the notch
/// (top) and the home indicator (bottom).
Widget _app(
  Widget child, {
  Locale locale = const Locale('tr'),
  EdgeInsets padding = EdgeInsets.zero,
  bool reduceMotion = false,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: padding,
          viewPadding: padding,
          disableAnimations: reduceMotion,
        ),
        child: Material(child: child),
      ),
    ),
  );
}

/// Both score bars as the game screen stacks them, with the board between.
Widget _bars({bool extraTurn = false}) {
  return Column(
    children: [
      TabletopScoreBar(
        player: _mehmet,
        isCurrentTurn: true,
        hasExtraTurn: extraTurn,
        atTop: true,
      ),
      const Expanded(child: SizedBox.expand()),
      const TabletopScoreBar(
        player: _ayse,
        isCurrentTurn: false,
        hasExtraTurn: false,
        atTop: false,
      ),
    ],
  );
}

Finder _rotatedAbove(Finder finder) =>
    find.ancestor(of: finder, matching: find.byType(RotatedBox));

void main() {
  group('score bars', () {
    testWidgets("player 2's bar is upside down at the top, player 1's upright at the bottom",
        (tester) async {
      await tester.pumpWidget(_app(_bars()));

      expect(_rotatedAbove(find.text('Mehmet')), findsOneWidget);
      expect(tester.widget<RotatedBox>(_rotatedAbove(find.text('Mehmet'))).quarterTurns, 2);
      expect(_rotatedAbove(find.text('Ayşe')), findsNothing);
      expect(
        tester.getCenter(find.text('Mehmet')).dy,
        lessThan(tester.getCenter(find.text('Ayşe')).dy),
      );
    });

    testWidgets('both bars stay clear of the notch and the home indicator', (tester) async {
      const padding = EdgeInsets.only(top: 47, bottom: 34);
      await tester.pumpWidget(_app(_bars(), padding: padding));
      final screen = tester.getSize(find.byType(MaterialApp));

      // Rotated content included: the safe area sits outside the rotation.
      for (final text in ['Mehmet', '100']) {
        expect(tester.getRect(find.text(text)).top, greaterThanOrEqualTo(padding.top));
      }
      for (final text in ['Ayşe', '200']) {
        expect(
          tester.getRect(find.text(text)).bottom,
          lessThanOrEqualTo(screen.height - padding.bottom),
        );
      }
    });

    testWidgets('VoiceOver reads the upside-down bar with its turn and extra turn',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_bars(extraTurn: true)));

      expect(
        find.bySemanticsLabel(
            'Mehmet: 100 puan, 1 eşleşme, sıra bu oyuncuda, eşleşme buldu, bir sıra daha oynar'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Ayşe: 200 puan, 2 eşleşme'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('the +1 turn chip shows without changing the bar height', (tester) async {
      await tester.pumpWidget(_app(_bars()));
      final before = tester.getSize(find.byType(TabletopScoreBar).first);
      expect(find.text('+1 sıra'), findsNothing);

      await tester.pumpWidget(_app(_bars(extraTurn: true)));
      await tester.pumpAndSettle();
      expect(find.text('+1 sıra'), findsOneWidget);
      expect(tester.getSize(find.byType(TabletopScoreBar).first), before);
    });
  });

  group('turn change', () {
    testWidgets("the banner faces player 2 from the top edge and names the player",
        (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(const TurnBanner(player: _mehmet, upsideDown: true)));

      expect(tester.widget<RotatedBox>(_rotatedAbove(find.text('Sıra sende'))).quarterTurns, 2);
      expect(find.bySemanticsLabel('Mehmet, sıra sende'), findsOneWidget);

      await tester.pumpWidget(_app(const TurnBanner(player: _ayse)));
      expect(_rotatedAbove(find.text('Sıra sende')), findsNothing);
      semantics.dispose();
    });

    testWidgets('the hand-off screen names the next player and waits for "ready"',
        (tester) async {
      var ready = 0;
      await tester.pumpWidget(_app(
        HandoffScreen(player: _mehmet, onReady: () => ready++),
        locale: const Locale('en'),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Pass the phone'), findsOneWidget);
      expect(find.text('Mehmet, your turn'), findsOneWidget);
      final button = find.widgetWithText(ElevatedButton, "I'm ready");
      expect(tester.getSize(button).height, greaterThanOrEqualTo(44));

      await tester.tap(button);
      expect(ready, 1);
    });
  });

  group('card faces', () {
    const card = GameCard(id: 'c1', pairId: 'dog', imageAsset: '🐶', position: 0);

    Widget cardHost(GameCard card, {double? faceTurns, bool reduceMotion = false}) {
      return _app(
        Center(
          child: SizedBox(
            width: 60,
            height: 72,
            child: MemoryCard(card: card, row: 1, column: 1, faceTurns: faceTurns),
          ),
        ),
        reduceMotion: reduceMotion,
      );
    }

    double pictureTurns(WidgetTester tester) =>
        tester.widget<RotationTransition>(find.byType(RotationTransition)).turns.value;

    testWidgets('an open picture turns toward the new player in 400 ms', (tester) async {
      final matched = card.copyWith(state: CardState.matched);
      await tester.pumpWidget(cardHost(matched, faceTurns: 0));
      await tester.pumpAndSettle();
      expect(pictureTurns(tester), 0);

      await tester.pumpWidget(cardHost(matched, faceTurns: 0.5));
      await tester.pump(const Duration(milliseconds: GameConfig.faceTurnDuration ~/ 2));
      expect(pictureTurns(tester), greaterThan(0));
      expect(pictureTurns(tester), lessThan(0.5));

      await tester.pump(const Duration(milliseconds: GameConfig.faceTurnDuration ~/ 2));
      expect(pictureTurns(tester), 0.5);
    });

    testWidgets('with Reduce Motion the picture switches sides without turning',
        (tester) async {
      final matched = card.copyWith(state: CardState.matched);
      await tester.pumpWidget(cardHost(matched, faceTurns: 0, reduceMotion: true));
      await tester.pumpAndSettle();

      await tester.pumpWidget(cardHost(matched, faceTurns: 0.5, reduceMotion: true));
      await tester.pump();
      expect(find.byType(Transform), findsNothing);
      expect(tester.widget<RotatedBox>(_rotatedAbove(find.text('🐶'))).quarterTurns, 2);
    });

    testWidgets('a closing card keeps its picture still; reopened it already faces the new player',
        (tester) async {
      final revealed = card.copyWith(state: CardState.revealed);
      await tester.pumpWidget(cardHost(revealed, faceTurns: 0));
      await tester.pumpAndSettle();

      // The turn passes while the missed card shakes and turns back.
      await tester.pumpWidget(cardHost(revealed.copyWith(state: CardState.hidden), faceTurns: 0.5));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('🐶'), findsOneWidget);
      expect(pictureTurns(tester), 0);
      await tester.pumpAndSettle();
      expect(find.text('🐶'), findsNothing);

      // Opened again: the picture shows already turned, with no extra spin.
      await tester.pumpWidget(cardHost(revealed, faceTurns: 0.5));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('🐶'), findsOneWidget);
      expect(pictureTurns(tester), 0.5);
    });

    testWidgets('outside face to face the picture never turns', (tester) async {
      await tester.pumpWidget(cardHost(card.copyWith(state: CardState.matched)));
      await tester.pumpAndSettle();

      expect(find.byType(AnimatedRotation), findsNothing);
      expect(find.byType(RotatedBox), findsNothing);
    });
  });

  testWidgets('the lobby offers face to face for two players only', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(ProviderScope(child: _app(const MultiplayerLobbyScreen())));
    await tester.pump();

    Finder option(String title) =>
        find.ancestor(of: find.text(title), matching: find.byType(MergeSemantics));

    // Face to face is the default for two players.
    expect(tester.getSemantics(option('Karşılıklı')), containsSemantics(isSelected: true, isButton: true));
    expect(tester.getSemantics(option('Elden ele')), containsSemantics(isSelected: false));
    expect(tester.getSize(option('Elden ele')).height, greaterThanOrEqualTo(44));

    await tester.tap(find.text('Elden ele'));
    await tester.pump();
    expect(tester.getSemantics(option('Elden ele')), containsSemantics(isSelected: true));

    // 3 players: a note replaces the choice.
    await tester.tap(find.text('3'));
    await tester.pump();
    expect(find.text('Karşılıklı'), findsNothing);
    expect(find.text('3 ve 4 oyuncuda telefon elden ele dolaşır.'), findsOneWidget);
    semantics.dispose();
  });

  group('game screen', () {
    late ProviderContainer container;

    GameStateData stateOf() => container.read(gameProvider);
    Game gameOf() => stateOf().currentGame!;

    /// Starts a two-player local game and opens the game screen on it.
    Future<void> openLocalGame(WidgetTester tester, LocalSeating seating) async {
      // A large phone; the test font draws every glyph as a full square.
      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer(overrides: [
        audioServiceProvider.overrideWithValue(_SilentAudioService()),
        walletSyncServiceProvider.overrideWithValue(_GuestWalletSync()),
      ]);
      addTearDown(container.dispose);
      // gameProvider watches settings; a late load would rebuild the notifier.
      container.read(settingsProvider);
      await tester.pump();

      await container.read(gameProvider.notifier).startMultiplayerGame(
            level: 3,
            playerNames: ['Ayşe', 'Mehmet'],
            seating: seating,
          );
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: _app(const GameScreen(level: 3, mode: 'multiplayer')),
      ));
      for (var i = 0; i < 100 && gameOf().state != GameState.inProgress; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(gameOf().state, GameState.inProgress);
      await tester.pumpAndSettle();
    }

    /// Opens a pair that does not match and waits until it has closed.
    Future<void> miss(WidgetTester tester) async {
      final notifier = container.read(gameProvider.notifier);
      final a = gameOf().cards.first;
      final b = gameOf().cards.firstWhere((card) => card.pairId != a.pairId);
      await notifier.selectCard(a.id);
      final check = notifier.selectCard(b.id);
      await tester.pump(const Duration(milliseconds: GameConfig.mismatchHoldDuration));
      await check;
      await tester.pump(const Duration(milliseconds: GameConfig.turnPassDelay));
    }

    testWidgets('face to face: score bars on both edges, banner on the new player\'s edge',
        (tester) async {
      await openLocalGame(tester, LocalSeating.tabletop);

      expect(find.byType(MultiplayerHeader), findsNothing);
      expect(find.byType(TabletopScoreBar), findsNWidgets(2));
      expect(_rotatedAbove(find.text('Mehmet')), findsOneWidget);
      expect(
        tester.getCenter(find.text('Mehmet')).dy,
        lessThan(tester.getCenter(find.text('Ayşe')).dy),
      );

      await miss(tester);
      expect(gameOf().currentPlayerIndex, 1);
      expect(find.byType(TurnBanner), findsOneWidget);
      expect(tester.widget<TurnBanner>(find.byType(TurnBanner)).upsideDown, isTrue);

      // While the banner shows, a tapped card opens nothing.
      final target = find.byType(MemoryCard).at(4);
      final cardId = tester.widget<MemoryCard>(target).card.id;
      await tester.tap(target);
      await tester.pump();
      expect(gameOf().cards.firstWhere((c) => c.id == cardId).state, CardState.hidden);

      await tester.pump(const Duration(milliseconds: GameConfig.turnBannerDuration));
      await tester.pumpAndSettle();
      expect(find.byType(TurnBanner), findsNothing);
      expect(stateOf().isTurnLocked, isFalse);

      await tester.tap(target);
      await tester.pump();
      expect(gameOf().cards.firstWhere((c) => c.id == cardId).state, CardState.revealed);
      // Leaving shows a spinner that never settles; unmount instead.
      container.read(gameProvider.notifier).endGame();
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('pass the phone: the hand-off screen hides the board until "ready"',
        (tester) async {
      await openLocalGame(tester, LocalSeating.passAndPlay);
      expect(find.byType(MultiplayerHeader), findsOneWidget);
      expect(find.byType(TabletopScoreBar), findsNothing);

      await miss(tester);
      await tester.pumpAndSettle();
      expect(find.byType(HandoffScreen), findsOneWidget);
      expect(find.byType(TurnBanner), findsNothing);
      expect(find.text('Mehmet, sıra sende'), findsOneWidget);

      await tester.tap(find.text('Hazırım'));
      await tester.pump();
      expect(find.byType(HandoffScreen), findsNothing);
      expect(stateOf().isTurnLocked, isFalse);
      // Leaving shows a spinner that never settles; unmount instead.
      container.read(gameProvider.notifier).endGame();
      await tester.pumpWidget(const SizedBox());
    });
  });
}
