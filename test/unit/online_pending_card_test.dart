import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/data/repositories/online_game_repository.dart';
import 'package:pair_quest/domain/entities/online_game.dart';
import 'package:pair_quest/domain/entities/online_player.dart';

void main() {
  final now = DateTime(2026, 11, 29, 20, 0, 0);

  OnlinePlayer player(String id) => OnlinePlayer(
        oddserId: id,
        displayName: id,
        lastActivityAt: DateTime(2026, 11, 29),
      );

  // 2x3 board: dog at 0 and 2, cat at 1 and 4, mouse at 3 and 5.
  OnlineGame game({
    int currentPlayerIndex = 0,
    List<GameMove> moves = const [],
    List<String> matchedPairIds = const [],
    OnlineGameStatus status = OnlineGameStatus.inProgress,
    PendingCard? pendingCard,
  }) =>
      OnlineGame(
        id: 'g1',
        status: status,
        level: 2,
        rows: 2,
        cols: 3,
        players: [player('alice'), player('bob')],
        currentPlayerIndex: currentPlayerIndex,
        cardPairIds: const ['🐶', '🐱', '🐶', '🐭', '🐱', '🐭'],
        matchedPairIds: matchedPairIds,
        moves: moves,
        createdAt: DateTime(2026, 11, 29),
        pendingCard: pendingCard,
      );

  GameMove move(String by, int c1, int c2, {bool matched = false}) => GameMove(
        oddserId: by,
        card1Position: c1,
        card2Position: c2,
        pairId: '🐶',
        matched: matched,
        timestamp: now,
      );

  PendingCard pending({
    String by = 'alice',
    int position = 3,
    int moveCount = 0,
    DateTime? at,
  }) =>
      PendingCard(oddserId: by, position: position, moveCount: moveCount, at: at ?? now);

  group('PendingCard.tryParse', () {
    test('reads the field the app writes', () {
      final card = PendingCard.tryParse({
        'oddserId': 'alice',
        'position': 3,
        'moveCount': 4,
        'at': Timestamp.fromDate(now),
      });
      expect(card, pending(moveCount: 4));
    });

    test('a missing field, as from 2.4.0 and 2.4.1, reads as no card', () {
      expect(PendingCard.tryParse(null), isNull);
    });

    test('a malformed field reads as no card', () {
      expect(PendingCard.tryParse('3'), isNull);
      expect(PendingCard.tryParse({'oddserId': 'alice', 'position': '3', 'moveCount': 0}), isNull);
      expect(PendingCard.tryParse({'position': 3, 'moveCount': 0}), isNull);
    });

    test('the writer\'s own copy has no time until the server sets it', () {
      final card = PendingCard.tryParse({'oddserId': 'alice', 'position': 3, 'moveCount': 0, 'at': null});
      expect(card, isNotNull);
      expect(card!.at, isNull);
    });
  });

  group('opponentPendingPosition', () {
    test('shows the first card of the player on turn to the other player', () {
      final g = game(pendingCard: pending());
      expect(g.opponentPendingPosition('bob', now: now), 3);
    });

    test('a player does not get their own card back', () {
      final g = game(pendingCard: pending());
      expect(g.opponentPendingPosition('alice', now: now), isNull);
    });

    test('no field, no card', () {
      expect(game().opponentPendingPosition('bob', now: now), isNull);
    });

    test('ignores a card of the player who is not on turn', () {
      final g = game(currentPlayerIndex: 1, pendingCard: pending());
      expect(g.opponentPendingPosition('bob', now: now), isNull);
    });

    test('ignores a card written for an earlier move', () {
      final g = game(moves: [move('alice', 0, 2, matched: true)], matchedPairIds: ['🐶'], pendingCard: pending());
      expect(g.opponentPendingPosition('bob', now: now), isNull);
    });

    test('ignores a card left behind by an app closed mid-turn', () {
      final old = now.subtract(PendingCard.maxAge + const Duration(seconds: 1));
      final g = game(pendingCard: pending(at: old));
      expect(g.opponentPendingPosition('bob', now: now), isNull);

      final recent = now.subtract(const Duration(seconds: 25));
      expect(game(pendingCard: pending(at: recent)).opponentPendingPosition('bob', now: now), 3);
    });

    test('a device clock behind the server still shows the card', () {
      final ahead = now.add(const Duration(minutes: 3));
      expect(game(pendingCard: pending(at: ahead)).opponentPendingPosition('bob', now: now), 3);
      final noTime = PendingCard(oddserId: 'alice', position: 3, moveCount: 0);
      expect(game(pendingCard: noTime).opponentPendingPosition('bob', now: now), 3);
    });

    test('ignores a matched card or a position off the board', () {
      final matched = game(
        moves: [move('alice', 0, 2, matched: true)],
        matchedPairIds: ['🐶'],
        pendingCard: pending(position: 2, moveCount: 1),
      );
      expect(matched.opponentPendingPosition('bob', now: now), isNull);
      expect(game(pendingCard: pending(position: 6)).opponentPendingPosition('bob', now: now), isNull);
      expect(game(pendingCard: pending(position: -1)).opponentPendingPosition('bob', now: now), isNull);
    });

    test('ignores the card once the game has ended', () {
      final g = game(status: OnlineGameStatus.abandoned, pendingCard: pending());
      expect(g.opponentPendingPosition('bob', now: now), isNull);
    });
  });

  group('game document', () {
    late FakeFirebaseFirestore firestore;
    late OnlineGameRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = OnlineGameRepository(firestore: firestore);
    });

    Future<Map<String, dynamic>> data() async =>
        (await firestore.doc('games/g1').get()).data()!;

    test('a new game is written without pendingCard', () {
      expect(game(pendingCard: pending()).toFirestore().containsKey(PendingCard.field), isFalse);
    });

    test('a game written by 2.4.1, without the field, reads as before', () async {
      await firestore.doc('games/g1').set(game().toFirestore());
      final read = await repository.getGame('g1');
      expect(read!.pendingCard, isNull);
      expect(read.cardPairIds, hasLength(6));
    });

    test('the player on turn writes only pendingCard, with the server time', () async {
      await firestore.doc('games/g1').set(game().toFirestore());
      final before = await data();

      await repository.setPendingCard('g1', const PendingCard(oddserId: 'alice', position: 3, moveCount: 0));

      final after = await data();
      final field = Map<String, dynamic>.from(after[PendingCard.field] as Map);
      expect(field['oddserId'], 'alice');
      expect(field['position'], 3);
      expect(field['moveCount'], 0);
      expect(field['at'], isA<Timestamp>());
      // Nothing else changes (firestore.rules: a write of its own).
      after.remove(PendingCard.field);
      expect(after, before);

      final read = await repository.getGame('g1');
      expect(read!.opponentPendingPosition('bob'), 3);
    });

    test('submitting the move clears the pending card', () async {
      await firestore.doc('games/g1').set(game().toFirestore());
      await repository.setPendingCard('g1', const PendingCard(oddserId: 'alice', position: 3, moveCount: 0));

      await repository.submitMove('g1', move('alice', 3, 1));

      final after = await data();
      expect(after.containsKey(PendingCard.field), isFalse);
      expect(after['moves'], hasLength(1));
      expect(after['currentPlayerIndex'], 1);
    });

    test('a skipped turn clears the pending card', () async {
      await firestore.doc('games/g1').set(game().toFirestore());
      await repository.setPendingCard('g1', const PendingCard(oddserId: 'alice', position: 3, moveCount: 0));

      await repository.skipTurn('g1', 'alice', expectedMoveCount: 0);

      final after = await data();
      expect(after.containsKey(PendingCard.field), isFalse);
      expect(after['currentPlayerIndex'], 1);
    });

    test('moves still work on a game that never had the field', () async {
      await firestore.doc('games/g1').set(game().toFirestore());

      await repository.submitMove('g1', move('alice', 0, 2, matched: true));

      final after = await data();
      expect(after.containsKey(PendingCard.field), isFalse);
      expect(after['matchedPairIds'], ['🐶']);
    });

    test('a card left by a 2.4.1-style end of game is ignored, not cleared', () async {
      // An opponent on 2.4.1 leaves the game; that version knows nothing of
      // the field and leaves it in place.
      await firestore.doc('games/g1').set({
        ...game().toFirestore(),
        PendingCard.field: {'oddserId': 'alice', 'position': 3, 'moveCount': 0, 'at': Timestamp.fromDate(now)},
      });
      await firestore.doc('games/g1').update({'status': OnlineGameStatus.abandoned.name, 'winnerId': 'alice'});

      final read = await repository.getGame('g1');
      expect(read!.pendingCard, isNotNull);
      expect(read.opponentPendingPosition('bob', now: now), isNull);
    });
  });
}
