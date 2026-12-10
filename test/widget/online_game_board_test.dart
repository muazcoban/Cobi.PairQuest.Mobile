import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/core/constants/game_config.dart';
import 'package:pair_quest/core/services/audio_service.dart';
import 'package:pair_quest/core/services/haptic_service.dart';
import 'package:pair_quest/data/repositories/online_game_repository.dart';
import 'package:pair_quest/domain/entities/card.dart';
import 'package:pair_quest/domain/entities/online_game.dart';
import 'package:pair_quest/domain/entities/online_player.dart';
import 'package:pair_quest/l10n/generated/app_localizations.dart';
import 'package:pair_quest/presentation/providers/online_game_provider.dart';
import 'package:pair_quest/presentation/providers/settings_provider.dart';
import 'package:pair_quest/presentation/screens/online/online_game_screen.dart';
import 'package:pair_quest/presentation/widgets/game/memory_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records the sounds that would play; the real service needs platform
/// audio players. Follows the Settings switch like the real one.
class _RecordingAudio implements AudioService {
  bool enabled = true;
  final List<SoundEffect> played = [];

  @override
  void setSoundEnabled(bool enabled) => this.enabled = enabled;
  @override
  void setMusicEnabled(bool enabled) {}
  @override
  Future<void> playSound(SoundEffect effect) async {
    if (enabled) played.add(effect);
  }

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

class _RecordingHaptics extends HapticService {
  bool enabled = true;
  final List<HapticType> played = [];

  @override
  void setEnabled(bool enabled) => this.enabled = enabled;
  @override
  Future<void> trigger(HapticType type) async {
    if (enabled) played.add(type);
  }
}

const _me = 'me';
const _opponent = 'opp';

// 2x3 board: dog at 0 and 2, cat at 1 and 4, mouse at 3 and 5.
const _pairs = ['🐶', '🐱', '🐶', '🐭', '🐱', '🐭'];

void main() {
  late FakeFirebaseFirestore firestore;
  late OnlineGameRepository repository;
  late _RecordingAudio audio;
  late _RecordingHaptics haptics;

  const flip = Duration(milliseconds: GameConfig.cardFlipDuration);
  const turnBack = Duration(
    milliseconds: GameConfig.cardShakeDuration + GameConfig.cardFlipDuration,
  );

  OnlinePlayer player(String id, int color) => OnlinePlayer(
        oddserId: id,
        displayName: id,
        colorIndex: color,
        lastActivityAt: DateTime(2026, 11, 29),
      );

  Future<void> seedGame({required String onTurn}) => firestore.doc('games/g1').set(
        OnlineGame(
          id: 'g1',
          status: OnlineGameStatus.inProgress,
          level: 2,
          rows: 2,
          cols: 3,
          players: [player(_opponent, 0), player(_me, 1)],
          currentPlayerIndex: onTurn == _opponent ? 0 : 1,
          cardPairIds: _pairs,
          createdAt: DateTime(2026, 11, 29),
        ).toFirestore(),
      );

  Future<void> openScreen(
    WidgetTester tester, {
    required String onTurn,
    bool reduceMotion = false,
    bool screenReader = false,
    Map<String, Object> prefs = const {},
    List<Override> overrides = const [],
  }) async {
    // A large phone. The test font draws every glyph as a full square.
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(prefs);
    firestore = FakeFirebaseFirestore();
    repository = OnlineGameRepository(firestore: firestore);
    audio = _RecordingAudio();
    haptics = _RecordingHaptics();
    await seedGame(onTurn: onTurn);

    final container = ProviderContainer(overrides: [
      onlineGameRepositoryProvider.overrideWithValue(repository),
      currentPlayerIdProvider.overrideWith((ref) => _me),
      audioServiceProvider.overrideWithValue(audio),
      hapticServiceProvider.overrideWithValue(haptics),
      ...overrides,
    ]);
    addTearDown(container.dispose);
    container.read(settingsProvider);
    await tester.pump();

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reduceMotion,
            accessibleNavigation: screenReader,
          ),
          child: child!,
        ),
        home: const OnlineGameScreen(gameId: 'g1'),
      ),
    ));
    // The first snapshot: opening the screen replays nothing.
    await tester.pump();
    await tester.pump();
  }

  MemoryCard card(WidgetTester tester, int index) =>
      tester.widget<MemoryCard>(find.byKey(ValueKey('card_g1_$index')));

  CardState stateOf(WidgetTester tester, int index) => card(tester, index).card.state;

  /// Lets a Firestore write reach the screen.
  Future<void> deliver(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  Future<void> opponentMoves(WidgetTester tester, int c1, int c2) async {
    await repository.submitMove(
      'g1',
      GameMove(
        oddserId: _opponent,
        card1Position: c1,
        card2Position: c2,
        pairId: _pairs[c1],
        matched: _pairs[c1] == _pairs[c2],
        timestamp: DateTime.now(),
      ),
    );
    await deliver(tester);
  }

  /// Ends the test with no reveal or banner timer left running.
  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('the opponent\'s cards turn over one after the other, then the mismatch turns back',
      (tester) async {
    await openScreen(tester, onTurn: _opponent);
    expect(audio.played, isEmpty);

    await opponentMoves(tester, 0, 1);

    // First card only.
    expect(stateOf(tester, 0), CardState.revealed);
    expect(stateOf(tester, 1), CardState.hidden);
    expect(audio.played, [SoundEffect.cardFlip]);

    await tester.pump(const Duration(milliseconds: 300));
    expect(stateOf(tester, 1), CardState.hidden);
    await tester.pump(const Duration(milliseconds: 200));
    expect(stateOf(tester, 1), CardState.revealed);
    expect(audio.played, [SoundEffect.cardFlip, SoundEffect.cardFlip]);

    // Once the second card is face up: the mismatch sound.
    await tester.pump(flip);
    expect(audio.played.last, SoundEffect.cardMismatch);
    expect(stateOf(tester, 0), CardState.revealed);
    expect(stateOf(tester, 1), CardState.revealed);
    // The turn is mine, but the board waits for the pair.
    expect(card(tester, 3).isDisabled, isTrue);

    // Open as long as a local mismatch, counted from the second card.
    await tester.pump(
      const Duration(milliseconds: GameConfig.mismatchHoldDuration) - flip - const Duration(milliseconds: 50),
    );
    expect(stateOf(tester, 1), CardState.revealed);
    await tester.pump(const Duration(milliseconds: 50));
    expect(stateOf(tester, 0), CardState.hidden);
    expect(stateOf(tester, 1), CardState.hidden);
    expect(card(tester, 3).isDisabled, isTrue);
    expect(find.text('Sıra sende'), findsNothing);

    // Shake and turn back, then the turn is handed over.
    await tester.pump(turnBack);
    await tester.pump();
    expect(card(tester, 3).isDisabled, isFalse);
    expect(find.text('Sıra sende'), findsOneWidget);
    expect(haptics.played, [HapticType.medium]);
    expect(audio.played.last, SoundEffect.buttonTap);

    // The banner goes away by itself, with a short fade.
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Sıra sende'), findsNothing);
    await finish(tester);
  });

  testWidgets('a matched opponent pair turns over card by card before it shows as matched',
      (tester) async {
    await openScreen(tester, onTurn: _opponent);

    await opponentMoves(tester, 0, 2);

    // The game already lists the pair as matched; the board does not yet.
    expect(stateOf(tester, 0), CardState.revealed);
    expect(stateOf(tester, 2), CardState.hidden);

    await tester.pump(const Duration(milliseconds: 500));
    expect(stateOf(tester, 2), CardState.revealed);

    await tester.pump(flip);
    expect(stateOf(tester, 0), CardState.matched);
    expect(stateOf(tester, 2), CardState.matched);
    expect(audio.played, [SoundEffect.cardFlip, SoundEffect.cardFlip, SoundEffect.cardMatch]);

    await tester.pump(const Duration(seconds: 1));
    expect(stateOf(tester, 0), CardState.matched);
    // The opponent keeps the turn: no cue for me.
    expect(find.text('Sıra sende'), findsNothing);
    expect(haptics.played, isEmpty);
    expect(card(tester, 1).isDisabled, isTrue);
    await finish(tester);
  });

  testWidgets('the opponent\'s first card turns over as soon as they tap it', (tester) async {
    await openScreen(tester, onTurn: _opponent);

    await repository.setPendingCard(
      'g1',
      const PendingCard(oddserId: _opponent, position: 3, moveCount: 0),
    );
    await deliver(tester);

    expect(stateOf(tester, 3), CardState.revealed);
    expect(audio.played, [SoundEffect.cardFlip]);

    // The move brings the second card: it turns over at once, and the
    // first one stays up instead of turning over again.
    await opponentMoves(tester, 3, 4);
    expect(stateOf(tester, 3), CardState.revealed);
    expect(stateOf(tester, 4), CardState.revealed);
    expect(audio.played, [SoundEffect.cardFlip, SoundEffect.cardFlip]);

    await tester.pump(const Duration(milliseconds: GameConfig.mismatchHoldDuration));
    expect(stateOf(tester, 3), CardState.hidden);
    expect(stateOf(tester, 4), CardState.hidden);
    await tester.pump(turnBack);
    await tester.pump();
    expect(find.text('Sıra sende'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a pending card left behind long ago is not shown', (tester) async {
    await openScreen(tester, onTurn: _opponent);

    await firestore.doc('games/g1').update({
      PendingCard.field: {
        'oddserId': _opponent,
        'position': 3,
        'moveCount': 0,
        'at': Timestamp.fromDate(DateTime.now().subtract(const Duration(minutes: 5))),
      },
    });
    await deliver(tester);

    expect(stateOf(tester, 3), CardState.hidden);
    expect(audio.played, isEmpty);
    await finish(tester);
  });

  testWidgets('my first card is sent at once; my mismatch holds, shakes and turns back',
      (tester) async {
    await openScreen(tester, onTurn: _me);

    await tester.tap(find.byKey(const ValueKey('card_g1_0')));
    await deliver(tester);

    expect(stateOf(tester, 0), CardState.revealed);
    final pending = (await firestore.doc('games/g1').get()).data()![PendingCard.field] as Map;
    expect(pending['oddserId'], _me);
    expect(pending['position'], 0);
    expect(pending['moveCount'], 0);
    // My own pending card is not replayed back to me.
    expect(audio.played, [SoundEffect.cardFlip]);

    await tester.tap(find.byKey(const ValueKey('card_g1_1')));
    await deliver(tester);
    expect(stateOf(tester, 1), CardState.revealed);
    expect(card(tester, 3).isDisabled, isTrue);

    await tester.pump(flip);
    expect(audio.played, [SoundEffect.cardFlip, SoundEffect.cardFlip, SoundEffect.cardMismatch]);

    // The move is in the game, the pending card is gone, the turn passed.
    final data = (await firestore.doc('games/g1').get()).data()!;
    expect(data['moves'], hasLength(1));
    expect(data.containsKey(PendingCard.field), isFalse);
    expect(data['currentPlayerIndex'], 0);

    // Same hold as the opponent's pair, counted from the second tap.
    await tester.pump(
      const Duration(milliseconds: GameConfig.mismatchHoldDuration) - flip - const Duration(milliseconds: 50),
    );
    expect(stateOf(tester, 0), CardState.revealed);
    expect(stateOf(tester, 1), CardState.revealed);
    await tester.pump(const Duration(milliseconds: 50));
    expect(stateOf(tester, 0), CardState.hidden);
    expect(stateOf(tester, 1), CardState.hidden);

    await tester.pump(turnBack);
    await tester.pump();
    expect(stateOf(tester, 0), CardState.hidden);
    // No haptic for flips or for handing the turn away.
    expect(haptics.played, isEmpty);
    expect(find.text('Sıra sende'), findsNothing);
    await finish(tester);
  });

  testWidgets('my match plays the match sound and haptic and keeps my turn', (tester) async {
    await openScreen(tester, onTurn: _me);

    await tester.tap(find.byKey(const ValueKey('card_g1_0')));
    await deliver(tester);
    await tester.tap(find.byKey(const ValueKey('card_g1_2')));
    await deliver(tester);

    await tester.pump(flip);
    expect(stateOf(tester, 0), CardState.matched);
    expect(stateOf(tester, 2), CardState.matched);
    expect(audio.played.last, SoundEffect.cardMatch);
    expect(haptics.played, [HapticType.success]);

    await tester.pump(const Duration(seconds: 1));
    expect(stateOf(tester, 0), CardState.matched);
    expect(card(tester, 1).isDisabled, isFalse);
    expect(find.text('Sıra sende'), findsNothing);
    await finish(tester);
  });

  testWidgets('sound and vibration follow the Settings switches', (tester) async {
    await openScreen(tester, onTurn: _opponent, prefs: {'sound': false, 'vibration': false});

    await opponentMoves(tester, 0, 1);
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('Sıra sende'), findsOneWidget);
    expect(audio.played, isEmpty);
    expect(haptics.played, isEmpty);
    await finish(tester);
  });

  testWidgets('the opponent\'s avatar pulses on their turn, and stays still with Reduce Motion',
      (tester) async {
    await openScreen(tester, onTurn: _opponent);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.hasRunningAnimations, isTrue);
    await finish(tester);

    await openScreen(tester, onTurn: _opponent, reduceMotion: true);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.hasRunningAnimations, isFalse);
    await finish(tester);
  });

  testWidgets('with Reduce Motion the opponent\'s pair fades back without the shake',
      (tester) async {
    await openScreen(tester, onTurn: _opponent, reduceMotion: true);

    await opponentMoves(tester, 0, 1);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: GameConfig.mismatchHoldDuration));
    expect(stateOf(tester, 0), CardState.hidden);

    // The cross-fade keeps its 250 ms; the board opens right after it.
    await tester.pump(const Duration(milliseconds: GameConfig.cardFadeDuration));
    await tester.pump();
    expect(card(tester, 3).isDisabled, isFalse);
    expect(find.text('Sıra sende'), findsOneWidget);
    await finish(tester);
  });
  testWidgets('VoiceOver hears the opponent\'s cards and how the pair ended', (tester) async {
    final announced = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final data = (message as Map)['data'] as Map?;
        if (message['type'] == 'announce' && data != null) announced.add(data['message'] as String);
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, null));

    await openScreen(tester, onTurn: _opponent, screenReader: true);
    await opponentMoves(tester, 0, 1);
    await tester.pump(const Duration(seconds: 3));

    expect(announced, containsAllInOrder(['Rakip açtı: 🐶', 'Rakip açtı: 🐱', 'Rakip eşleştiremedi']));
    await finish(tester);
  });

  testWidgets('without a screen reader nothing is announced', (tester) async {
    final announced = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        if ((message as Map)['type'] == 'announce') announced.add(message);
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, null));

    await openScreen(tester, onTurn: _opponent);
    await opponentMoves(tester, 0, 2);
    await tester.pump(const Duration(seconds: 3));

    expect(announced, isEmpty);
    await finish(tester);
  });
  testWidgets('a failed game stream says what to do, not the exception', (tester) async {
    await openScreen(tester, onTurn: _me, overrides: [
      onlineGameProvider.overrideWith((ref, id) => Stream.error(FirebaseException(
            plugin: 'cloud_firestore',
            code: 'unavailable',
            message: 'The service is currently unavailable.',
          ))),
    ]);
    await tester.pump();

    expect(find.text('Bağlantı kurulamadı. İnternetini kontrol edip tekrar dene.'), findsOneWidget);
    expect(find.textContaining('cloud_firestore'), findsNothing);
    expect(find.textContaining('unavailable'), findsNothing);
  });
}
