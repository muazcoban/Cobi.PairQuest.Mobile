// freezed moves @JsonKey from the factory parameter to the generated field,
// where it applies; the analyzer only sees the parameter.
// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'online_player.dart';

part 'online_game.freezed.dart';
part 'online_game.g.dart';

/// Online game status
enum OnlineGameStatus {
  /// Waiting for players to join
  waiting,

  /// Game is in progress
  inProgress,

  /// Game completed successfully
  completed,

  /// Game was abandoned (player left)
  abandoned,

  /// Game was cancelled
  cancelled,
}

/// Online game mode
enum OnlineGameMode {
  /// Casual match - no rating change
  casual,

  /// Ranked match - affects rating
  ranked,

  /// Friend match - private game with friend
  friend,
}

/// Timestamp converter for Firestore
class TimestampConverter implements JsonConverter<DateTime?, Timestamp?> {
  const TimestampConverter();

  @override
  DateTime? fromJson(Timestamp? timestamp) => timestamp?.toDate();

  @override
  Timestamp? toJson(DateTime? date) =>
      date != null ? Timestamp.fromDate(date) : null;
}

/// Non-nullable timestamp converter
class TimestampConverterNonNull implements JsonConverter<DateTime, Timestamp> {
  const TimestampConverterNonNull();

  @override
  DateTime fromJson(Timestamp timestamp) => timestamp.toDate();

  @override
  Timestamp toJson(DateTime date) => Timestamp.fromDate(date);
}

/// Represents an online multiplayer game session
@freezed
abstract class OnlineGame with _$OnlineGame {
  const OnlineGame._();

  const factory OnlineGame({
    /// Unique game identifier (Firestore document ID)
    required String id,

    /// Current game status
    @Default(OnlineGameStatus.waiting) OnlineGameStatus status,

    /// Game mode (casual, ranked, friend)
    @Default(OnlineGameMode.casual) OnlineGameMode mode,

    /// Difficulty level (1-20)
    required int level,

    /// Grid rows
    required int rows,

    /// Grid columns
    required int cols,

    /// Card theme
    @Default('animals') String theme,

    /// List of players (2 players for 1v1)
    @Default([]) List<OnlinePlayer> players,

    /// Index of current player's turn
    @Default(0) int currentPlayerIndex,

    /// Card pair IDs in order (encrypted positions)
    /// Format: ["pairId1", "pairId1", "pairId2", "pairId2", ...]
    @Default([]) List<String> cardPairIds,

    /// Set of matched pair IDs
    @Default([]) List<String> matchedPairIds,

    /// List of moves made in the game
    @Default([]) List<GameMove> moves,

    /// Winner's user ID (null if not completed or draw)
    String? winnerId,

    /// Whether current player earned extra turn
    @Default(false) bool extraTurnAwarded,

    /// Game creation time
    @TimestampConverterNonNull() required DateTime createdAt,

    /// Game start time (when both players ready)
    @TimestampConverter() DateTime? startedAt,

    /// Game completion time
    @TimestampConverter() DateTime? completedAt,

    /// Last activity timestamp (for timeout detection)
    @TimestampConverter() DateTime? lastActivityAt,

    /// First card of the current turn, before the move exists; see
    /// [PendingCard]. Read by hand in [OnlineGame.fromFirestore] and left
    /// out of [toFirestore]: only the player on turn writes it, on its own.
    @JsonKey(includeFromJson: false, includeToJson: false)
    PendingCard? pendingCard,
  }) = _OnlineGame;

  factory OnlineGame.fromJson(Map<String, dynamic> json) =>
      _$OnlineGameFromJson(json);

  /// Create from Firestore document
  factory OnlineGame.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OnlineGame.fromJson({...data, 'id': doc.id}).copyWith(
      pendingCard: PendingCard.tryParse(data[PendingCard.field]),
    );
  }

  /// Position of the opponent's first card of this turn, to show face up
  /// before their move arrives; null when there is nothing to show.
  ///
  /// The field is only a hint. App versions up to 2.4.1 never write or
  /// clear it, and an app closed mid-turn leaves it behind, so it is
  /// ignored unless it belongs to the player on turn (not [viewerId]),
  /// was written for the current move, is younger than
  /// [PendingCard.maxAge] and points at a card that is still in play.
  int? opponentPendingPosition(String? viewerId, {DateTime? now}) {
    final card = pendingCard;
    final mover = currentPlayer;
    if (card == null ||
        mover == null ||
        status != OnlineGameStatus.inProgress ||
        card.oddserId != mover.oddserId ||
        card.oddserId == viewerId ||
        card.moveCount != moves.length ||
        card.position < 0 ||
        card.position >= cardPairIds.length ||
        matchedPairIds.contains(cardPairIds[card.position])) {
      return null;
    }
    // The writer's own copy has no time until the server sets it. A clock
    // that runs behind gives a negative age, which still counts as fresh.
    final at = card.at;
    if (at != null &&
        (now ?? DateTime.now()).difference(at) > PendingCard.maxAge) {
      return null;
    }
    return card.position;
  }

  /// Total cards in the grid
  int get totalCards => rows * cols;

  /// Total pairs to match
  int get totalPairs => totalCards ~/ 2;

  /// Check if game is full (2 players)
  bool get isFull => players.length >= 2;

  /// Check if game can start
  bool get canStart =>
      isFull && status == OnlineGameStatus.waiting;

  /// Check if it's a specific player's turn
  bool isPlayerTurn(String oddserId) =>
      status == OnlineGameStatus.inProgress &&
      currentPlayerIndex < players.length &&
      players[currentPlayerIndex].oddserId == oddserId;

  /// Get current player
  OnlinePlayer? get currentPlayer =>
      currentPlayerIndex < players.length ? players[currentPlayerIndex] : null;

  /// Check if all pairs are matched
  bool get isCompleted => matchedPairIds.length >= totalPairs;

  /// Remaining pairs to match
  int get remainingPairs => totalPairs - matchedPairIds.length;

  /// Get winner player
  OnlinePlayer? get winner {
    if (winnerId == null) return null;
    return players.firstWhere(
      (p) => p.oddserId == winnerId,
      orElse: () => players.first,
    );
  }

  /// Get players sorted by score (descending)
  List<OnlinePlayer> get rankedPlayers {
    final sorted = List<OnlinePlayer>.from(players);
    sorted.sort((a, b) => b.score.compareTo(a.score));
    return sorted;
  }

  /// Check if game is timed out (no activity for 2 minutes)
  bool get isTimedOut {
    if (lastActivityAt == null) return false;
    return DateTime.now().difference(lastActivityAt!).inMinutes >= 2;
  }

  /// Convert to Firestore map (without id)
  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id'); // ID is the document ID, not a field
    // Players listesini manuel olarak serialize et
    json['players'] = players.map((p) => p.toJson()).toList();
    // Moves listesini manuel olarak serialize et
    json['moves'] = moves.map((m) => m.toJson()).toList();
    // Lets account deletion find a player's games with one query
    json['playerIds'] = players.map((p) => p.oddserId).toList();
    return json;
  }
}

/// Represents a single move in the game
@freezed
abstract class GameMove with _$GameMove {
  const GameMove._();

  const factory GameMove({
    /// Player who made the move
    required String oddserId,

    /// First card position
    required int card1Position,

    /// Second card position
    required int card2Position,

    /// Pair ID of the cards
    required String pairId,

    /// Whether the cards matched
    required bool matched,

    /// Score awarded for this move
    @Default(0) int scoreAwarded,

    /// Move timestamp
    @TimestampConverterNonNull() required DateTime timestamp,
  }) = _GameMove;

  factory GameMove.fromJson(Map<String, dynamic> json) =>
      _$GameMoveFromJson(json);
}

/// The first card the player on turn has tapped, stored on the game as
/// `pendingCard` so the opponent sees it turn over at once instead of
/// waiting for the whole move.
///
/// Only the player on turn sets it (see firestore.rules), and the same
/// player clears it when the move is submitted or the turn is skipped.
/// [moveCount] ties it to one move: a late write after the move landed no
/// longer matches. App versions up to 2.4.1 neither write nor read it.
@immutable
class PendingCard {
  const PendingCard({
    required this.oddserId,
    required this.position,
    required this.moveCount,
    this.at,
  });

  /// Field name on the game document.
  static const String field = 'pendingCard';

  /// A turn lasts 30 seconds; anything older was left behind by an app
  /// that closed mid-turn. The margin covers small clock differences
  /// between the server and this device.
  static const Duration maxAge = Duration(seconds: 40);

  /// Player who tapped the card. Keeps the historical `oddserId` spelling
  /// used by the rest of the game document.
  final String oddserId;

  /// Card index on the board.
  final int position;

  /// Number of moves in the game when the card was tapped.
  final int moveCount;

  /// Server time of the write; null in the writer's own copy until the
  /// server has set it.
  final DateTime? at;

  /// Reads the field, or returns null when it is missing or malformed.
  static PendingCard? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final oddserId = raw['oddserId'];
    final position = raw['position'];
    final moveCount = raw['moveCount'];
    final at = raw['at'];
    if (oddserId is! String || position is! int || moveCount is! int) {
      return null;
    }
    return PendingCard(
      oddserId: oddserId,
      position: position,
      moveCount: moveCount,
      at: at is Timestamp ? at.toDate() : null,
    );
  }

  /// The field as written; the server sets the time, which the rules check.
  Map<String, dynamic> toFirestore() => {
        'oddserId': oddserId,
        'position': position,
        'moveCount': moveCount,
        'at': FieldValue.serverTimestamp(),
      };

  @override
  bool operator ==(Object other) =>
      other is PendingCard &&
      other.oddserId == oddserId &&
      other.position == position &&
      other.moveCount == moveCount &&
      other.at == at;

  @override
  int get hashCode => Object.hash(oddserId, position, moveCount, at);
}
