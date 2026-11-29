import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/core/constants/game_config.dart';
import 'package:pair_quest/core/services/audio_service.dart';
import 'package:pair_quest/core/services/haptic_service.dart';
import 'package:pair_quest/domain/entities/card.dart';
import 'package:pair_quest/domain/entities/game.dart';
import 'package:pair_quest/domain/entities/local_seating.dart';
import 'package:pair_quest/domain/entities/player.dart';
import 'package:pair_quest/presentation/providers/game_provider.dart';
import 'package:pair_quest/presentation/providers/settings_provider.dart';
import 'package:pair_quest/presentation/widgets/game/game_board.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Audio stand-in that remembers what was played; the real service creates
/// platform audio players.
class _RecordingAudioService implements AudioService {
  final played = <SoundEffect>[];

  @override
  void setSoundEnabled(bool enabled) {}
  @override
  void setMusicEnabled(bool enabled) {}
  @override
  Future<void> playSound(SoundEffect effect) async => played.add(effect);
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

/// Haptics stand-in that remembers each requested feedback.
class _RecordingHaptics extends HapticService {
  final triggered = <HapticType>[];

  @override
  Future<void> trigger(HapticType type) async => triggered.add(type);
}

late _RecordingAudioService _audio;
late _RecordingHaptics _haptics;

/// Creates a container whose settings are already loaded. gameProvider
/// watches settingsProvider, so a late settings load would rebuild the
/// notifier and drop the running game.
Future<ProviderContainer> _createContainer(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  _audio = _RecordingAudioService();
  _haptics = _RecordingHaptics();
  final container = ProviderContainer(overrides: [
    audioServiceProvider.overrideWithValue(_audio),
    hapticServiceProvider.overrideWithValue(_haptics),
  ]);
  addTearDown(container.dispose);

  container.read(settingsProvider);
  await tester.pump();
  await tester.pump();
  return container;
}

GameStateData _state(ProviderContainer c) => c.read(gameProvider);
Game _game(ProviderContainer c) => _state(c).currentGame!;

Future<void> _waitUntilInProgress(WidgetTester tester, ProviderContainer c) async {
  for (var i = 0; i < 100; i++) {
    if (_state(c).currentGame?.state == GameState.inProgress) return;
    await tester.pump(const Duration(milliseconds: 100));
  }
  fail('Game did not leave the preview phase');
}

/// Starts a local game on level 2 (3 pairs) and waits for the preview.
Future<GameNotifier> _startLocal(
  WidgetTester tester,
  ProviderContainer c, {
  required int players,
  LocalSeating seating = LocalSeating.tabletop,
}) async {
  final notifier = c.read(gameProvider.notifier);
  await notifier.startMultiplayerGame(
    level: 2,
    playerNames: [for (var i = 1; i <= players; i++) 'P$i'],
    theme: 'animals',
    seating: seating,
  );
  await _waitUntilInProgress(tester, c);
  return notifier;
}

List<GameCard> _hidden(ProviderContainer c) =>
    _game(c).cards.where((card) => card.state == CardState.hidden).toList();

CardState _stateOf(ProviderContainer c, String cardId) =>
    _game(c).cards.firstWhere((card) => card.id == cardId).state;

/// Opens two cards that do not match and waits until the pair closes. The
/// turn has not passed yet: that waits for [GameConfig.turnPassDelay].
Future<void> _miss(WidgetTester tester, ProviderContainer c, GameNotifier n) async {
  final hidden = _hidden(c);
  final a = hidden.first;
  final b = hidden.firstWhere((card) => card.pairId != a.pairId);
  await n.selectCard(a.id);
  final check = n.selectCard(b.id);
  await tester.pump(const Duration(milliseconds: GameConfig.mismatchHoldDuration));
  await check;
}

void main() {
  testWidgets('face to face: a miss locks the board until the banner ends',
      (tester) async {
    final c = await _createContainer(tester);
    final n = await _startLocal(tester, c, players: 2);
    expect(_state(c).isTabletop, isTrue);

    await _miss(tester, c, n);
    expect(_state(c).isTurnLocked, isTrue);
    expect(_game(c).currentPlayerIndex, 0, reason: 'the pair is still closing');
    expect(_state(c).showTurnTransition, isFalse);

    // A card tapped while the turn passes stays closed.
    final card = _hidden(c).first;
    await n.selectCard(card.id);
    expect(_stateOf(c, card.id), CardState.hidden);
    expect(_state(c).selectedCards, isEmpty);

    _audio.played.clear();
    _haptics.triggered.clear();
    await tester.pump(const Duration(milliseconds: GameConfig.turnPassDelay));
    expect(_game(c).currentPlayerIndex, 1);
    expect(_state(c).showTurnTransition, isTrue);
    expect(_state(c).awaitingHandoff, isFalse);
    expect(_state(c).isTurnLocked, isTrue);
    // One short sound and one haptic mark the turn change.
    expect(_audio.played, [SoundEffect.buttonTap]);
    expect(_haptics.triggered, [HapticType.medium]);

    await n.selectCard(card.id);
    expect(_stateOf(c, card.id), CardState.hidden, reason: 'still locked under the banner');

    await tester.pump(const Duration(milliseconds: GameConfig.turnBannerDuration));
    expect(_state(c).showTurnTransition, isFalse);
    expect(_state(c).isTurnLocked, isFalse);

    await n.selectCard(card.id);
    expect(_stateOf(c, card.id), CardState.revealed);
    n.endGame();
  });

  testWidgets('pass the phone: the board stays locked until the next player is ready',
      (tester) async {
    final c = await _createContainer(tester);
    final n = await _startLocal(tester, c, players: 2, seating: LocalSeating.passAndPlay);
    expect(_state(c).isTabletop, isFalse);

    await _miss(tester, c, n);
    await tester.pump(const Duration(milliseconds: GameConfig.turnPassDelay));
    expect(_game(c).currentPlayerIndex, 1);
    expect(_state(c).awaitingHandoff, isTrue);
    expect(_state(c).showTurnTransition, isFalse, reason: 'no banner when passing the phone');
    expect(_state(c).isTurnLocked, isTrue);

    // However long the hand-off takes, no card opens before "ready".
    await tester.pump(const Duration(seconds: 10));
    final card = _hidden(c).first;
    await n.selectCard(card.id);
    expect(_stateOf(c, card.id), CardState.hidden);
    expect(_state(c).awaitingHandoff, isTrue);

    n.confirmHandoff();
    expect(_state(c).awaitingHandoff, isFalse);
    expect(_state(c).isTurnLocked, isFalse);
    await n.selectCard(card.id);
    expect(_stateOf(c, card.id), CardState.revealed);
    n.endGame();
  });

  testWidgets('3 players always pass the phone and the turn goes round',
      (tester) async {
    final c = await _createContainer(tester);
    final n = await _startLocal(tester, c, players: 3, seating: LocalSeating.tabletop);
    expect(_state(c).seating, LocalSeating.passAndPlay);
    expect(_state(c).isTabletop, isFalse);

    for (final next in [1, 2, 0]) {
      await _miss(tester, c, n);
      await tester.pump(const Duration(milliseconds: GameConfig.turnPassDelay));
      expect(_state(c).awaitingHandoff, isTrue);
      expect(_game(c).currentPlayerIndex, next);
      n.confirmHandoff();
    }
    n.endGame();
  });

  testWidgets('a match keeps the turn, marks the extra turn and does not lock',
      (tester) async {
    final c = await _createContainer(tester);
    final n = await _startLocal(tester, c, players: 2);

    final hidden = _hidden(c);
    final a = hidden.first;
    final b = hidden.firstWhere((card) => card.pairId == a.pairId && card.id != a.id);
    await n.selectCard(a.id);
    await n.selectCard(b.id);

    expect(_game(c).currentPlayerIndex, 0);
    expect(_game(c).extraTurnAwarded, isTrue);
    expect(_state(c).isTurnLocked, isFalse);
    expect(_audio.played, isNot(contains(SoundEffect.buttonTap)));

    // The extra turn ends with the next miss, before the turn passes.
    await _miss(tester, c, n);
    expect(_game(c).extraTurnAwarded, isFalse);
    await tester.pump(const Duration(
        milliseconds: GameConfig.turnPassDelay + GameConfig.turnBannerDuration));
    n.endGame();
  });

  testWidgets('play again keeps the seating and drops a turn that was passing',
      (tester) async {
    final c = await _createContainer(tester);
    final n = await _startLocal(tester, c, players: 2);

    await _miss(tester, c, n);
    expect(_state(c).isTurnLocked, isTrue);

    await n.resetGame();
    await _waitUntilInProgress(tester, c);
    expect(_state(c).seating, LocalSeating.tabletop);
    expect(_state(c).isTurnLocked, isFalse);
    expect(_game(c).currentPlayerIndex, 0);

    // The old game's timer must not pass the turn in the new game.
    await tester.pump(const Duration(
        milliseconds: GameConfig.turnPassDelay + GameConfig.turnBannerDuration));
    expect(_game(c).currentPlayerIndex, 0);
    expect(_state(c).showTurnTransition, isFalse);
    n.endGame();
  });

  testWidgets('leaving during a passing turn leaves nothing behind', (tester) async {
    final c = await _createContainer(tester);
    final n = await _startLocal(tester, c, players: 2);

    await _miss(tester, c, n);
    n.endGame();
    await tester.pump(const Duration(
        milliseconds: GameConfig.turnPassDelay + GameConfig.turnBannerDuration));

    expect(_state(c).currentGame, isNull);
    expect(_state(c).isTurnLocked, isFalse);
  });

  group('card faces', () {
    Game localGame({required int currentPlayerIndex, int players = 2}) => Game(
          id: 'g',
          mode: GameMode.multiplayer,
          level: 1,
          gridSize: const GridSize(rows: 2, cols: 2),
          cards: const [],
          players: [
            for (var i = 0; i < players; i++) Player(id: '$i', name: 'P$i', colorIndex: i),
          ],
          currentPlayerIndex: currentPlayerIndex,
        );

    test('face to face they turn toward the player whose turn it is', () {
      GameStateData stateFor(int player) => GameStateData(
            currentGame: localGame(currentPlayerIndex: player),
            seating: LocalSeating.tabletop,
          );

      expect(GameBoard.faceTurnsFor(stateFor(0)), 0.0);
      expect(GameBoard.faceTurnsFor(stateFor(1)), 0.5);
    });

    test('they never turn when the phone is passed or in single player', () {
      expect(
        GameBoard.faceTurnsFor(GameStateData(
          currentGame: localGame(currentPlayerIndex: 1),
          seating: LocalSeating.passAndPlay,
        )),
        isNull,
      );
      expect(
        GameBoard.faceTurnsFor(GameStateData(
          currentGame: const Game(
            id: 'solo',
            mode: GameMode.classic,
            level: 1,
            gridSize: GridSize(rows: 2, cols: 2),
            cards: [],
          ),
          seating: LocalSeating.tabletop,
        )),
        isNull,
      );
    });
  });
}
