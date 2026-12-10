import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/game_config.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/services/haptic_service.dart';
import '../../../data/repositories/moderation_repository.dart';
import '../../../domain/entities/card.dart';
import '../../../domain/entities/game.dart';
import '../../../domain/entities/online_game.dart';
import '../../../domain/entities/online_player.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/error_l10n.dart';
import '../../providers/auth_provider.dart';
import '../../providers/friends_provider.dart';
import '../../providers/online_game_provider.dart';
import '../../providers/online_leaderboard_provider.dart';
import '../../providers/online_profile_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/game/game_board.dart';
import '../../widgets/game/memory_card.dart';
import '../../widgets/moderation/player_safety.dart';

/// Online multiplayer game screen
///
/// CRITICAL DEPENDENCY: [currentPlayerIdProvider] must be set BEFORE navigating
/// to this screen. Otherwise [myId] will be null and turn detection fails.
///
/// This provider is set in:
/// - [GameInvitationDialog._accept] - for invitation receiver
/// - [_InvitationWaitingDialog] in friends_screen.dart - for invitation sender
/// - [OnlineProfileNotifier.initializeProfile] - for matchmaking flow
class OnlineGameScreen extends ConsumerStatefulWidget {
  final String gameId;

  const OnlineGameScreen({super.key, required this.gameId});

  @override
  ConsumerState<OnlineGameScreen> createState() => _OnlineGameScreenState();
}

class _OnlineGameScreenState extends ConsumerState<OnlineGameScreen>
    with TickerProviderStateMixin {
  static const int _turnSeconds = 30;

  /// The opponent's client passes the turn after [_turnSeconds]. If nothing
  /// happens for this long, their app is gone and the player may claim the win.
  static const int _forfeitAfterSeconds = 60;

  int? _firstCardIndex;
  int? _secondCardIndex;
  bool _isProcessing = false;
  Timer? _turnTimer;
  int _turnTimeRemaining = _turnSeconds;
  bool _ratingUpdated = false;

  /// Last move count and player to move seen on this device; a change of
  /// either starts a new turn.
  int? _seenMoveCount;
  int? _seenPlayerIndex;
  int _opponentIdleSeconds = 0;
  bool _skipRequested = false;
  bool _claimingWin = false;

  /// When the opponent's move brings both cards at once, the second one
  /// turns over this much later, as if it had just been tapped.
  static const Duration _secondCardDelay = Duration(milliseconds: 500);

  /// Length of the match bounce on [MemoryCard].
  static const Duration _matchBounce = Duration(milliseconds: 400);

  /// How long the "your turn" banner stays up.
  static const Duration _turnBannerTime = Duration(milliseconds: 1500);

  /// Cards whose shown state comes from a running reveal instead of the
  /// game document: the opponent's pair while it turns over and back, and
  /// my own pair from the second tap until it has turned back.
  final Map<int, CardState> _cardOverrides = {};

  /// Reveals play one after another: my own result, each opponent move,
  /// then the "your turn" cue. The board takes no taps while one is queued.
  Future<void> _revealQueue = Future.value();
  int _queuedReveals = 0;
  bool get _isRevealing => _queuedReveals > 0;

  /// The opponent's first card of this turn, shown from `pendingCard`
  /// before their move arrives.
  int? _opponentPending;

  /// My last `pendingCard` write; the move waits for it so that the write
  /// cannot land after the move.
  Future<void>? _pendingCardWrite;

  bool _showTurnBanner = false;
  Timer? _turnBannerTimer;

  @override
  void initState() {
    super.initState();
    _turnTimer = Timer.periodic(const Duration(seconds: 1), (_) => _onTurnTick());
  }

  @override
  void dispose() {
    _turnTimer?.cancel();
    _turnBannerTimer?.cancel();
    super.dispose();
  }

  /// Starts a new turn on this device when the move count or the player to
  /// move changed, plays back the opponent's new moves card by card, and
  /// shows the opponent's first card as soon as `pendingCard` names it.
  void _observeGame(OnlineGame game, String? myId) {
    final moveCount = game.moves.length;
    if (moveCount != _seenMoveCount || game.currentPlayerIndex != _seenPlayerIndex) {
      final firstSeen = _seenMoveCount == null;
      final previousMoveCount = _seenMoveCount ?? moveCount;
      final turnChanged = game.currentPlayerIndex != _seenPlayerIndex;
      _seenMoveCount = moveCount;
      _seenPlayerIndex = game.currentPlayerIndex;
      _turnTimeRemaining = _turnSeconds;
      _opponentIdleSeconds = 0;
      _skipRequested = false;

      // Opening the screen is not a turn change: no replay and no cue.
      if (!firstSeen) {
        if (moveCount > previousMoveCount) {
          _queueOpponentMoves(game, myId, previousMoveCount);
        }
        if (turnChanged && myId != null && game.isPlayerTurn(myId)) {
          _enqueueReveal(() async => _playTurnCue());
        }
      }
    }

    // Read after the moves: a move that ends a pending card keeps it face
    // up through the override set above instead of turning it back.
    final pending = game.opponentPendingPosition(myId);
    if (pending != _opponentPending) {
      if (pending != null) {
        _playSound(SoundEffect.cardFlip);
        _announceOpponentCard(pending);
      }
      _opponentPending = pending;
    }
  }

  /// VoiceOver hears what the opponent turns over and how the pair ends;
  /// the board changes by itself, so nothing else would tell them.
  void _announce(String message) {
    if (!mounted || !MediaQuery.accessibleNavigationOf(context)) return;
    SemanticsService.sendAnnouncement(View.of(context), message, Directionality.of(context));
  }

  void _announceOpponentCard(int position) {
    final cards = ref.read(onlineGameProvider(widget.gameId)).valueOrNull?.cardPairIds;
    if (cards == null || position < 0 || position >= cards.length) return;
    _announce(AppLocalizations.of(context)!.opponentCardAnnouncement(cards[position]));
  }

  /// Plays back the opponent's moves since [from]. After a long gap (a
  /// reconnect) only the last two are played; older ones are already in
  /// place on the board.
  void _queueOpponentMoves(OnlineGame game, String? myId, int from) {
    final opponentMoves =
        game.moves.skip(from).where((m) => m.oddserId != myId).toList();
    final toPlay = opponentMoves.length > 2
        ? opponentMoves.sublist(opponentMoves.length - 2)
        : opponentMoves;

    var faceUp = _opponentPending;
    for (final move in toPlay) {
      final firstCardShown = faceUp == move.card1Position;
      faceUp = null;
      // Until its turn in the queue, a pair stays as it was: a matched
      // pair would otherwise show up at once, before its cards turn over.
      _cardOverrides[move.card1Position] =
          firstCardShown ? CardState.revealed : CardState.hidden;
      _cardOverrides[move.card2Position] = CardState.hidden;
      _enqueueReveal(
        () => _playOpponentMove(move, firstCardShown: firstCardShown),
      );
    }
  }

  /// Runs [step] after the reveals already queued. A failing step is
  /// logged and does not stop the queue.
  Future<void> _enqueueReveal(Future<void> Function() step) {
    _queuedReveals++;
    final run = _revealQueue.then((_) async {
      try {
        if (mounted) await step();
      } catch (e) {
        debugPrint('Online reveal failed: $e');
      } finally {
        _queuedReveals--;
        // Taps, and the result screen after the last pair, wait for this.
        if (mounted) setState(() {});
      }
    });
    _revealQueue = run;
    return run;
  }

  /// The opponent's move, card by card: the first card (unless it is
  /// already face up from `pendingCard`), the second one
  /// [_secondCardDelay] later, then the result.
  Future<void> _playOpponentMove(GameMove move, {required bool firstCardShown}) async {
    if (!firstCardShown) {
      _showCards({move.card1Position: CardState.revealed});
      _playSound(SoundEffect.cardFlip);
      _announceOpponentCard(move.card1Position);
      await Future.delayed(_secondCardDelay);
      if (!mounted) return;
    }
    _showCards({move.card2Position: CardState.revealed});
    _playSound(SoundEffect.cardFlip);
    _announceOpponentCard(move.card2Position);
    await _playResult(move.card1Position, move.card2Position,
        matched: move.matched, mine: false);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    _announce(move.matched ? l10n.opponentPairFoundAnnouncement : l10n.opponentPairMissedAnnouncement);
    setState(() {
      _cardOverrides.remove(move.card1Position);
      _cardOverrides.remove(move.card2Position);
    });
  }

  /// The result of a pair whose second card just started to turn over:
  /// the match or mismatch sound once it is face up; a mismatched pair
  /// then stays open as long as in the local game, shakes and turns back.
  /// The caller removes the overrides.
  Future<void> _playResult(int first, int second,
      {required bool matched, required bool mine}) async {
    await Future.delayed(const Duration(milliseconds: GameConfig.cardFlipDuration));
    if (!mounted) return;
    if (matched) {
      _showCards({first: CardState.matched, second: CardState.matched});
      _playSound(SoundEffect.cardMatch);
      if (mine) _playHaptic(HapticType.success);
      await Future.delayed(_matchBounce);
      return;
    }

    _playSound(SoundEffect.cardMismatch);
    // mismatchHoldDuration counts from the second tap, flip included.
    await Future.delayed(const Duration(
      milliseconds: GameConfig.mismatchHoldDuration - GameConfig.cardFlipDuration,
    ));
    if (!mounted) return;
    _showCards({first: CardState.hidden, second: CardState.hidden});
    // MemoryCard shakes, then turns back; with less motion it only fades.
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    await Future.delayed(Duration(
      milliseconds: reduceMotion
          ? GameConfig.cardFadeDuration
          : GameConfig.cardShakeDuration + GameConfig.cardFlipDuration,
    ));
  }

  void _showCards(Map<int, CardState> states) {
    if (!mounted) return;
    setState(() => _cardOverrides.addAll(states));
  }

  /// The turn passed to me: one short haptic, one sound and the banner.
  void _playTurnCue() {
    if (!mounted) return;
    final game = ref.read(onlineGameProvider(widget.gameId)).valueOrNull;
    final myId = ref.read(currentPlayerIdProvider);
    if (game == null || myId == null || !game.isPlayerTurn(myId)) return;
    // There is no dedicated turn sound; the short tap sound is used
    // nowhere else and does not sound like a card.
    _playSound(SoundEffect.buttonTap);
    _playHaptic(HapticType.medium);
    setState(() => _showTurnBanner = true);
    _turnBannerTimer?.cancel();
    _turnBannerTimer = Timer(_turnBannerTime, () {
      if (mounted) setState(() => _showTurnBanner = false);
    });
  }

  /// Sound and haptics follow the Settings switches like the local game,
  /// which sets the same shared services from the same settings.
  void _playSound(SoundEffect effect) {
    if (!mounted) return;
    final audio = ref.read(audioServiceProvider)
      ..setSoundEnabled(ref.read(settingsProvider).soundEnabled);
    audio.playSound(effect);
  }

  void _playHaptic(HapticType type) {
    if (!mounted) return;
    final haptics = ref.read(hapticServiceProvider)
      ..setEnabled(ref.read(settingsProvider).vibrationEnabled);
    haptics.trigger(type);
  }

  void _onTurnTick() {
    if (!mounted) return;
    final game = ref.read(onlineGameProvider(widget.gameId)).valueOrNull;
    final myId = ref.read(currentPlayerIdProvider);
    if (game == null || myId == null || game.status != OnlineGameStatus.inProgress) {
      return;
    }

    final isMyTurn = game.isPlayerTurn(myId);
    setState(() {
      _observeGame(game, myId);
      if (_turnTimeRemaining > 0) _turnTimeRemaining--;
      if (!isMyTurn) _opponentIdleSeconds++;
    });

    // My time is up: pass the turn instead of leaving the game stuck
    if (isMyTurn && _turnTimeRemaining == 0 && !_isProcessing && !_skipRequested) {
      _skipRequested = true;
      setState(() => _firstCardIndex = null);
      ref.read(onlineGameRepositoryProvider).skipTurn(
            widget.gameId,
            myId,
            expectedMoveCount: game.moves.length,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.turnTimedOut)),
      );
    }
  }

  Future<void> _claimWin(OnlineGame game, String myId) async {
    setState(() => _claimingWin = true);
    await ref.read(onlineGameRepositoryProvider).claimForfeitWin(
          widget.gameId,
          myId,
          expectedMoveCount: game.moves.length,
          expectedPlayerIndex: game.currentPlayerIndex,
        );
    // On success the game stream switches to the abandoned (won) view
    if (mounted) setState(() => _claimingWin = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gameAsync = ref.watch(onlineGameProvider(widget.gameId));
    final myId = ref.watch(currentPlayerIdProvider);

    ref.listen<AsyncValue<OnlineGame?>>(onlineGameProvider(widget.gameId), (_, next) {
      final game = next.valueOrNull;
      if (game != null) {
        setState(() => _observeGame(game, ref.read(currentPlayerIdProvider)));
      }
    });

    // Only a running game asks for confirmation; a result screen just closes
    final status = gameAsync.valueOrNull?.status;
    final isInPlay = status == OnlineGameStatus.inProgress ||
        status == OnlineGameStatus.waiting;

    return PopScope(
      canPop: !isInPlay,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldLeave = await _showLeaveConfirmation(l10n);
        if (shouldLeave && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: AppColors.background(context),
        body: SafeArea(
          child: gameAsync.when(
            data: (game) {
              if (game == null) {
                return _buildGameNotFound(l10n);
              }
              return _buildGameContent(l10n, game, myId);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _buildError(l10n, l10n.errorMessage(e)),
          ),
        ),
      ),
    );
  }

  Widget _buildGameNotFound(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(l10n.gameNotFound),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.goBack),
          ),
        ],
      ),
    );
  }

  Widget _buildError(AppLocalizations l10n, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(error, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.goBack),
          ),
        ],
      ),
    );
  }

  Widget _buildGameContent(AppLocalizations l10n, OnlineGame game, String? myId) {
    // Check game status
    if (game.status == OnlineGameStatus.completed) {
      // Update stats when game is completed (only once, for all game modes)
      if (!_ratingUpdated && myId != null) {
        _ratingUpdated = true;
        _updateStatsAfterGame(game, myId);
      }
      // The last pair turns over before the result covers the board.
      if (!_isRevealing) return _buildGameOver(l10n, game, myId);
    }
    if (game.status == OnlineGameStatus.abandoned) {
      // Update stats when game is abandoned (only once, for all game modes)
      if (!_ratingUpdated && myId != null) {
        _ratingUpdated = true;
        _updateStatsAfterGame(game, myId);
      }
      return _buildGameAbandoned(l10n, game, myId);
    }

    final isMyTurn = game.isPlayerTurn(myId ?? '');
    final myPlayer = game.players.firstWhere(
      (p) => p.oddserId == myId,
      orElse: () => game.players.first,
    );
    final opponent = game.players.firstWhere(
      (p) => p.oddserId != myId,
      orElse: () => game.players.last,
    );
    final inProgress = game.status == OnlineGameStatus.inProgress;

    return Column(
      children: [
        // Top bar - Opponent info
        _buildPlayerBar(
          opponent,
          isOpponent: true,
          isCurrentTurn: !isMyTurn,
          isThinking: !isMyTurn && inProgress,
        ),
        const SizedBox(height: 8),

        // Game info bar
        _buildGameInfoBar(l10n, game, isMyTurn),
        const SizedBox(height: 8),

        if (inProgress &&
            !isMyTurn &&
            myId != null &&
            _opponentIdleSeconds >= _forfeitAfterSeconds)
          _buildOpponentIdleBanner(l10n, game, myId),

        // Game board, with the "your turn" banner over its top edge
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: _buildGameBoard(game, isMyTurn)),
              Positioned(
                top: 0,
                left: 16,
                right: 16,
                child: _buildTurnBanner(l10n, myPlayer),
              ),
            ],
          ),
        ),

        // Bottom bar - My info
        const SizedBox(height: 8),
        _buildPlayerBar(myPlayer, isOpponent: false, isCurrentTurn: isMyTurn),
        const SizedBox(height: 16),
      ],
    );
  }

  /// "Sıra sende" when the turn passes to me. It does not block the board,
  /// and VoiceOver reads it when it appears.
  Widget _buildTurnBanner(AppLocalizations l10n, OnlinePlayer me) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        // With Reduce Motion the banner only fades.
        transitionBuilder: (child, animation) => reduceMotion
            ? FadeTransition(opacity: animation, child: child)
            : FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -0.4),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
        child: !_showTurnBanner
            ? const SizedBox.shrink()
            : Center(
                key: const ValueKey('onlineTurnBanner'),
                child: Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      // Darkened so the white text keeps its contrast on
                      // every player colour, green and orange included.
                      color: Color.lerp(me.color, Colors.black, 0.3),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.touch_app, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            l10n.onlineYourTurnBanner,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildPlayerBar(OnlinePlayer player, {
    required bool isOpponent,
    required bool isCurrentTurn,
    bool isThinking = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrentTurn
            ? player.color.withOpacity(0.15)
            : AppColors.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrentTurn ? player.color : AppColors.cardBorder(context),
          width: isCurrentTurn ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          _ThinkingPulse(
            active: isThinking,
            color: player.color,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: player.color.withOpacity(0.2),
                  backgroundImage: player.photoUrl != null
                      ? NetworkImage(player.photoUrl!)
                      : null,
                  child: player.photoUrl == null
                      ? Text(
                          player.displayName.isNotEmpty
                              ? player.displayName[0].toUpperCase()
                              : '?',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: player.color,
                          ),
                        )
                      : null,
                ),
                // Connection indicator
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: player.isConnected ? Colors.green : Colors.grey,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Name and rating
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (isCurrentTurn)
                      Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: player.color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    Text(
                      isOpponent ? player.displayName : AppLocalizations.of(context)!.you,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${player.tierName} • ${player.rating}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),

          // Score
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: player.color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '${player.score}',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: player.color,
                  ),
                ),
                Text(
                  AppLocalizations.of(context)!.pairsCount(player.matches),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),
          if (isOpponent)
            PlayerSafetyButton(
              userId: player.oddserId,
              displayName: player.displayName,
              source: ReportSource.game,
              color: AppColors.textSecondary(context),
            ),
        ],
      ),
    );
  }

  Widget _buildGameInfoBar(AppLocalizations l10n, OnlineGame game, bool isMyTurn) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground(context),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Leave game button
          GestureDetector(
            onTap: () => _showLeaveConfirmation(l10n),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.exit_to_app,
                size: 18,
                color: Colors.red,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Turn indicator
          Expanded(
            child: Row(
              children: [
                Icon(
                  isMyTurn ? Icons.touch_app : Icons.hourglass_empty,
                  color: isMyTurn ? Colors.green : Colors.orange,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    isMyTurn ? l10n.yourTurn : l10n.opponentTurn,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isMyTurn ? Colors.green : Colors.orange,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Pairs remaining
          Row(
            children: [
              const Icon(Icons.grid_view, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                '${game.remainingPairs}',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary(context),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),

          // Turn timer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: _turnTimeRemaining < 10
                  ? Colors.red.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.timer,
                  size: 14,
                  color: _turnTimeRemaining < 10 ? Colors.red : Colors.grey,
                ),
                const SizedBox(width: 4),
                Text(
                  '${_turnTimeRemaining}s',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _turnTimeRemaining < 10 ? Colors.red : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpponentIdleBanner(AppLocalizations l10n, OnlineGame game, String myId) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: Colors.orange, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.opponentNotResponding,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary(context),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: _claimingWin ? null : () => _claimWin(game, myId),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.claimWin),
          ),
        ],
      ),
    );
  }

  Widget _buildGameBoard(OnlineGame game, bool isMyTurn) {
    final matchedPairIds = Set<String>.from(game.matchedPairIds);
    // Wait until the opponent's pair has been shown before allowing taps
    final canTap = isMyTurn && !_isProcessing && !_isRevealing;

    final grid = GridSize(rows: game.rows, cols: game.cols);

    // Same fitting as the single-player board: the whole grid stays on
    // screen on iPad and in short windows.
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = BoardLayout.fit(constraints.biggest, grid);
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(BoardLayout.padding),
            child: SizedBox.fromSize(
              size: layout.gridSizeFor(grid),
              child: GridView.builder(
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: game.cols,
                  crossAxisSpacing: layout.spacing,
                  mainAxisSpacing: layout.spacing,
                  childAspectRatio: 1 / BoardLayout.cardAspectRatio,
                ),
                itemCount: game.totalCards,
                itemBuilder: (context, index) {
                  final pairId = game.cardPairIds[index];
                  // The single-player card: it flips, shakes on a
                  // mismatch, fades with Reduce Motion and reads its place
                  // and picture to VoiceOver. It takes taps only face down.
                  return MemoryCard(
                    key: ValueKey('card_${game.id}_$index'),
                    card: GameCard(
                      id: '${game.id}_$index',
                      pairId: pairId,
                      imageAsset: _cardFace(pairId),
                      position: index,
                      state: _cardState(index, pairId, matchedPairIds),
                    ),
                    row: index ~/ game.cols + 1,
                    column: index % game.cols + 1,
                    isDisabled: !canTap,
                    onTap: () => _onCardTap(index, game),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  /// What a card shows: a running reveal decides first, then the game
  /// (matched pairs), then my own picks and the opponent's pending card.
  CardState _cardState(int index, String pairId, Set<String> matchedPairIds) {
    final override = _cardOverrides[index];
    if (override != null) return override;
    if (matchedPairIds.contains(pairId)) return CardState.matched;
    if (index == _firstCardIndex ||
        index == _secondCardIndex ||
        index == _opponentPending) {
      return CardState.revealed;
    }
    return CardState.hidden;
  }

  /// Games store the picture itself; the earliest ones stored "pair_N".
  static String _cardFace(String pairId) {
    if (!pairId.startsWith('pair_')) return pairId;
    return '${(int.tryParse(pairId.substring('pair_'.length)) ?? 0) + 1}';
  }

  Future<void> _onCardTap(int index, OnlineGame game) async {
    if (_firstCardIndex == null) {
      // First card
      if (!mounted) return;
      setState(() => _firstCardIndex = index);
      _playSound(SoundEffect.cardFlip);
      // The opponent sees this card turn over now instead of with the move.
      _pendingCardWrite = ref.read(onlineGameRepositoryProvider).setPendingCard(
            widget.gameId,
            PendingCard(
              oddserId: ref.read(currentPlayerIdProvider) ?? '',
              position: index,
              moveCount: game.moves.length,
            ),
          );
    } else if (_secondCardIndex == null && index != _firstCardIndex) {
      // Second card
      if (!mounted) return;
      final firstIndex = _firstCardIndex!;
      setState(() {
        _secondCardIndex = index;
        _isProcessing = true;
      });
      _playSound(SoundEffect.cardFlip);

      // Check for match
      final pairId1 = game.cardPairIds[firstIndex];
      final pairId2 = game.cardPairIds[index];
      final isMatch = pairId1 == pairId2;

      // Calculate score
      int scoreAwarded = 0;
      if (isMatch) {
        scoreAwarded = 100; // Base score for match
      }

      // Create move
      final move = GameMove(
        oddserId: ref.read(currentPlayerIdProvider) ?? '',
        card1Position: firstIndex,
        card2Position: index,
        pairId: pairId1,
        matched: isMatch,
        scoreAwarded: scoreAwarded,
        timestamp: DateTime.now(),
      );

      // The move is sent while the pair plays out with the same timing as
      // the opponent's pair. The board stays closed until both are done:
      // after a match the next move must find this one in the game.
      final submitted = _submitMove(move);
      _enqueueReveal(() async {
        await Future.wait([
          submitted,
          _playResult(firstIndex, index, matched: isMatch, mine: true),
        ]);
        if (!mounted) return; // Prevent setState after dispose
        setState(() {
          _cardOverrides.remove(firstIndex);
          _cardOverrides.remove(index);
          _firstCardIndex = null;
          _secondCardIndex = null;
          _isProcessing = false;
        });
      });
      // The turn clock restarts in _observeGame when the move arrives
    }
  }

  /// Sends the move after my `pendingCard` write. Sent the other way round,
  /// the write could land after the move and name a card that is no longer
  /// pending; the rules reject that write, but only once it arrives.
  Future<void> _submitMove(GameMove move) async {
    final pendingWrite = _pendingCardWrite;
    _pendingCardWrite = null;
    if (pendingWrite != null) {
      await pendingWrite.timeout(const Duration(seconds: 2), onTimeout: () {});
    }
    await ref.read(onlineGameNotifierProvider.notifier).submitMove(
          widget.gameId,
          move,
        );
  }

  Widget _buildGameOver(AppLocalizations l10n, OnlineGame game, String? myId) {
    final isWinner = game.winnerId == myId;
    final isDraw = game.winnerId == null;

    // Find opponent
    final opponent = game.players.firstWhere(
      (p) => p.oddserId != myId,
      orElse: () => game.players.last,
    );

    // Check if already friends
    final areFriends = myId != null
        ? ref.watch(areFriendsProvider((myId, opponent.oddserId)))
        : false;
    final hasPendingRequest = myId != null
        ? ref.watch(friendRequestPendingProvider((myId, opponent.oddserId)))
        : false;

    return Center(
      child: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.cardBackground(context),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isDraw
                    ? Icons.handshake
                    : isWinner
                        ? Icons.emoji_events
                        : Icons.sentiment_dissatisfied,
                size: 80,
                color: isDraw
                    ? Colors.orange
                    : isWinner
                        ? Colors.amber
                        : Colors.grey,
              ),
              const SizedBox(height: 24),
              Text(
                isDraw
                    ? l10n.draw
                    : isWinner
                        ? l10n.youWin
                        : l10n.youLose,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: isDraw
                      ? Colors.orange
                      : isWinner
                          ? Colors.green
                          : Colors.red,
                ),
              ),
              const SizedBox(height: 16),

              // Final scores
              _buildFinalScores(game),
              const SizedBox(height: 24),

              // Add friend suggestion (only if not already friends)
              if (!areFriends && !hasPendingRequest && myId != null)
                _buildAddFriendSuggestion(l10n, opponent, myId),

              const SizedBox(height: 24),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Flexible(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.goBack),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Return to matchmaking
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(l10n.playAgain),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddFriendSuggestion(
    AppLocalizations l10n,
    OnlinePlayer opponent,
    String myId,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_add, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              Text(
                l10n.addFriend,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${opponent.displayName} ile arkadaş olmak ister misin?',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary(context),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                // Get my display name from auth
                final authState = ref.read(authProvider);
                await ref.read(friendsNotifierProvider.notifier).sendFriendRequest(
                      fromUserId: myId,
                      toUserId: opponent.oddserId,
                      fromDisplayName: authState.displayName,
                      toDisplayName: opponent.displayName,
                    );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.friendRequestSent)),
                  );
                }
              },
              icon: const Icon(Icons.person_add, size: 18),
              label: Text(l10n.addFriend),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinalScores(OnlineGame game) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: game.rankedPlayers.asMap().entries.map((entry) {
        final index = entry.key;
        final player = entry.value;
        final isFirst = index == 0;

        // Get player's profile for win/loss stats
        final profileAsync = ref.watch(onlineProfileProvider(player.oddserId));
        final profile = profileAsync.valueOrNull;

        return Flexible(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: player.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isFirst ? Colors.amber : AppColors.cardBorder(context),
                width: isFirst ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isFirst)
                  const Icon(Icons.star, color: Colors.amber, size: 24),
                Text(
                  player.displayName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary(context),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                Text(
                  '${player.score}',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: player.color,
                  ),
                ),
                // Show win/loss record
                if (profile != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${profile.wins}W - ${profile.losses}L',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGameAbandoned(AppLocalizations l10n, OnlineGame game, String? myId) {
    // Check if I won (opponent left) or I lost (I left). No winner: the
    // opponent never made a move, and no result was recorded.
    final noResult = game.winnerId == null;
    final isWinner = game.winnerId == myId;

    return Center(
      child: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.cardBackground(context),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                noResult
                    ? Icons.hourglass_disabled
                    : (isWinner ? Icons.emoji_events : Icons.exit_to_app),
                size: 80,
                color: noResult
                    ? AppColors.textSecondary(context)
                    : (isWinner ? Colors.amber : Colors.orange),
              ),
              const SizedBox(height: 24),
              Text(
                noResult
                    ? l10n.matchEndedNoResult
                    : (isWinner ? l10n.youWin : l10n.youLose),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: noResult ? 24 : 32,
                  fontWeight: FontWeight.bold,
                  color: noResult
                      ? AppColors.textPrimary(context)
                      : (isWinner ? Colors.green : Colors.red),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                noResult
                    ? l10n.opponentNeverPlayed
                    : (isWinner ? l10n.opponentLeft : l10n.youLeftGame),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary(context),
                ),
              ),
              const SizedBox(height: 24),

              // Final scores
              _buildFinalScores(game),
              const SizedBox(height: 24),

              // Go back button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(l10n.goBack),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _showLeaveConfirmation(AppLocalizations l10n) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.leaveGame),
        content: Text(l10n.leaveGameConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(onlineGameNotifierProvider.notifier)
                  .leaveGame(widget.gameId);
              if (context.mounted) Navigator.of(context).pop(true);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(l10n.leave),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Record the finished game in this player's stats.
  ///
  /// The repository applies each game once per player inside a transaction,
  /// so a second call (rebuilds, the lobby's catch-up for games that ended
  /// while the app was away) changes nothing. Draws count, and a ranked draw
  /// moves the rating by half a win.
  Future<void> _updateStatsAfterGame(OnlineGame game, String myId) async {
    final recorded = await ref
        .read(onlineProfileNotifierProvider.notifier)
        .recordGameResult(gameId: game.id, oddserId: myId);
    if (recorded && mounted) {
      // The rank card and the ranking read the new rating.
      ref.invalidate(currentUserRankProvider(myId));
      ref.invalidate(globalLeaderboardProvider);
    }
  }
}

/// A soft glow that pulses around the opponent's avatar while they are on
/// turn, so a waiting player sees that the other side is thinking. With
/// Reduce Motion the glow stays still, like a hinted card on the board.
class _ThinkingPulse extends StatefulWidget {
  const _ThinkingPulse({
    required this.active,
    required this.color,
    required this.child,
  });

  final bool active;
  final Color color;
  final Widget child;

  @override
  State<_ThinkingPulse> createState() => _ThinkingPulseState();
}

class _ThinkingPulseState extends State<_ThinkingPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: 900),
    vsync: this,
  );
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _sync();
  }

  @override
  void didUpdateWidget(_ThinkingPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) _sync();
  }

  void _sync() {
    if (widget.active && !_reduceMotion) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller
        ..stop()
        ..reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The same widgets with or without the glow, so the avatar keeps its
    // element (and its loaded photo) when the turn changes.
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final glow = _reduceMotion ? 0.5 : _controller.value;
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              if (widget.active)
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.2 + 0.35 * glow),
                  blurRadius: 4 + 8 * glow,
                  spreadRadius: 1 + 3 * glow,
                ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}
