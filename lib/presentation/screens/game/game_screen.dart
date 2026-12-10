import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/game_config.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/review_prompt_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/achievement.dart';
import '../../../domain/entities/card.dart';
import '../../../domain/entities/currency.dart';
import '../../../domain/entities/game.dart';
import '../../../l10n/achievement_l10n.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/quest_l10n.dart';
import '../../providers/achievement_provider.dart';
import '../../providers/ads_provider.dart';
import '../../providers/daily_quest_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/leaderboard_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/stats_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/dialogs/game_complete_dialog.dart';
import '../../widgets/dialogs/game_over_dialog.dart';
import '../../widgets/dialogs/multiplayer_result_dialog.dart';
import '../../widgets/game/combo_popup.dart';
import '../../widgets/game/game_board.dart';
import '../../widgets/game/game_header.dart';
import '../../widgets/game/local_turn_widgets.dart';
import '../../widgets/game/multiplayer_header.dart';
import '../../widgets/game/power_up_bar.dart';

/// Main game screen
class GameScreen extends ConsumerStatefulWidget {
  final int level;
  final String mode;

  const GameScreen({
    super.key,
    required this.level,
    this.mode = 'classic',
  });

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> with WidgetsBindingObserver {
  late ConfettiController _confettiController;
  int? _currentCombo;
  bool _showTimeBonusAnimation = false;
  bool _showPeekFlash = false;
  int _previousTimeRemaining = 0;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    // Load saved achievements before the game ends. Created only at the end,
    // the notifier would mark the new unlocks as already known while loading
    // and show no notification for them.
    ref.read(achievementProvider.notifier);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startGame();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _confettiController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Leaving the app pauses the game; on Android the countdown and music
    // kept running in the background and a timed game could be lost there
    if (state != AppLifecycleState.hidden && state != AppLifecycleState.paused) return;
    if (ref.read(gameProvider).currentGame?.state != GameState.inProgress) return;
    // Android reports a full-screen ad as the app going to the background.
    if (ref.read(adServiceProvider).isShowingFullScreenAd) return;

    ref.read(gameProvider.notifier).pauseGame();
    _showPauseDialog();
  }

  void _startGame() {
    // Skip if multiplayer - game is started from lobby
    if (widget.mode == 'multiplayer') return;

    // End any existing game first (startGame also resets per-game power-up usage)
    ref.read(gameProvider.notifier).endGame();

    final gameMode = widget.mode == 'timed' ? GameMode.timed : GameMode.classic;
    final cardTheme = ref.read(settingsProvider).cardTheme;

    ref.read(gameProvider.notifier).startGame(
          level: widget.level,
          mode: gameMode,
          theme: cardTheme,
        );
  }

  int _lastCoinsEarned = 0;

  Future<void> _saveProgress(Game game, int stars) async {
    final timeSpent = game.endTime != null && game.startTime != null
        ? game.endTime!.difference(game.startTime!).inSeconds
        : 0;

    // Award coins for game completion. Read the level's record first:
    // a level that was already won pays less (CoinRewards.forLevelWin).
    final before = ref.read(progressProvider).getLevelProgress(game.level);
    _lastCoinsEarned = await ref.read(walletProvider.notifier).awardGameCompletion(
      level: game.level,
      stars: stars,
      isPerfect: game.isPerfectGame,
      maxCombo: game.maxCombo,
      wonBefore: (before?.timesCompleted ?? 0) > 0,
      previousStars: before?.stars ?? 0,
    );

    // Save level progress
    ref.read(progressProvider.notifier).completeLevelProgress(
          level: game.level,
          score: game.score,
          moves: game.moves,
          pairs: game.gridSize.pairs,
          timeSpent: timeSpent,
          isPerfectGame: game.isPerfectGame,
        );

    // Update player stats
    ref.read(statsProvider.notifier).recordGameWin(
          level: game.level,
          score: game.score,
          moves: game.moves,
          matches: game.matches,
          timeSeconds: timeSpent,
          maxCombo: game.maxCombo,
          stars: stars,
          isPerfectGame: game.isPerfectGame,
        );

    // Update daily quests
    final gameState = ref.read(gameProvider);
    final completedQuests = await ref.read(dailyQuestProvider.notifier).recordGameResult(
          won: true,
          matches: game.matches,
          maxCombo: game.maxCombo,
          isPerfect: game.isPerfectGame,
          starsEarned: stars,
          powerUpsUsed: gameState.powerUpsUsedCount,
          isTimedMode: game.mode == GameMode.timed,
        );
    _announceCompletedQuests(completedQuests);

    // Add to leaderboard
    final playerName = ref.read(settingsProvider).playerName;
    ref.read(leaderboardProvider.notifier).addEntry(
          playerName: playerName,
          level: game.level,
          score: game.score,
          stars: stars,
          moves: game.moves,
          timeSeconds: timeSpent,
        );

    await _checkAchievements();
  }

  /// Unlocks achievements the game earned, pays their coins and tells the
  /// player. Also pays achievements unlocked earlier without a reward, such
  /// as one a lost game earned before the app restarted.
  Future<void> _checkAchievements() async {
    final achievements = ref.read(achievementProvider.notifier);
    final newAchievements = await achievements.checkAchievements();
    final wallet = ref.read(walletProvider.notifier);
    final rewards = await achievements.claimRewards(
      (achievement) => wallet.awardAchievement(achievement.rarity.name),
    );
    if (!mounted) return;

    final shown = <Achievement>{...newAchievements, ...rewards.keys};
    if (shown.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode;
    for (final achievement in shown) {
      final achievementTitle = AchievementTexts.title(achievement.id, language);
      final coins = rewards[achievement] ?? 0;

      // Show in-app SnackBar (always shown when in app)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(achievement.icon, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.achievementUnlocked,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(achievementTitle),
                  ],
                ),
              ),
              if (coins > 0) ...[
                const SizedBox(width: 8),
                Text(
                  l10n.rewardCoins(coins),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ],
          ),
          backgroundColor: AppColors.accentStrong,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 3),
        ),
      );

      // Show local notification only if user has enabled achievement notifications
      if (newAchievements.contains(achievement)) {
        ref.read(notificationSettingsProvider.notifier).showAchievementUnlocked(
          title: achievementTitle,
        );
      }
    }
  }

  Future<void> _saveGameLoss(Game game) async {
    final timeSpent = game.endTime != null && game.startTime != null
        ? game.endTime!.difference(game.startTime!).inSeconds
        : 0;

    // Update player stats
    ref.read(statsProvider.notifier).recordGameLoss(
          level: game.level,
          matches: game.matches,
          moves: game.moves,
          timeSeconds: timeSpent,
        );

    // Update daily quests
    final gameState = ref.read(gameProvider);
    final completedQuests = await ref.read(dailyQuestProvider.notifier).recordGameResult(
          won: false,
          matches: game.matches,
          maxCombo: game.maxCombo,
          isPerfect: false,
          starsEarned: 0,
          powerUpsUsed: gameState.powerUpsUsedCount,
          isTimedMode: game.mode == GameMode.timed,
        );
    _announceCompletedQuests(completedQuests);

    // A loss also adds matches and play time, which can unlock achievements.
    await _checkAchievements();
  }

  /// Tell the player about quests this game completed; the notification
  /// respects the quest notification setting.
  void _announceCompletedQuests(List<String> questIds) {
    if (questIds.isEmpty || !mounted) return;
    final language = Localizations.localeOf(context).languageCode;
    final notifications = ref.read(notificationSettingsProvider.notifier);
    for (final id in questIds) {
      notifications.showQuestCompleted(title: QuestTexts.title(id, language));
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);
    final game = gameState.currentGame;
    final isPreview = game?.state == GameState.preview;
    final isMultiplayer = game?.isMultiplayer ?? false;
    final isTabletop = gameState.isTabletop;

    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    ref.listen<GameStateData>(gameProvider, (previous, next) {
      _announceCardChanges(previous?.currentGame, next.currentGame);
      _announceTurnChange(previous?.currentGame, next.currentGame);

      // Check for combo changes (single player only)
      if (!isMultiplayer) {
        final prevCombo = previous?.currentGame?.combo ?? 0;
        final nextCombo = next.currentGame?.combo ?? 0;
        if (nextCombo > prevCombo && nextCombo >= 2) {
          setState(() => _currentCombo = nextCombo);
        }
      }

      // Check for Time Bonus power-up (+15 seconds)
      final prevTime = previous?.currentGame?.timeRemaining ?? 0;
      final nextTime = next.currentGame?.timeRemaining ?? 0;
      if (nextTime - prevTime >= 15 && _previousTimeRemaining > 0) {
        setState(() => _showTimeBonusAnimation = true);
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) setState(() => _showTimeBonusAnimation = false);
        });
      }
      _previousTimeRemaining = nextTime;

      // Check for Peek power-up (all cards revealed)
      if (next.isProcessing && !(previous?.isProcessing ?? false)) {
        final allRevealed = next.currentGame?.cards
            .where((c) => c.state != CardState.matched)
            .every((c) => c.state == CardState.revealed) ?? false;
        // The full-screen flash is skipped with Reduce Motion.
        if (allRevealed &&
            next.currentGame?.cards.isNotEmpty == true &&
            !reduceMotion) {
          setState(() => _showPeekFlash = true);
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted) setState(() => _showPeekFlash = false);
          });
        }
      }

      if (next.currentGame?.state == GameState.completed &&
          previous?.currentGame?.state != GameState.completed) {
        if (!reduceMotion) _confettiController.play();
        if (next.currentGame?.isMultiplayer ?? false) {
          _showMultiplayerResultDialog();
        } else {
          _showGameCompleteDialog();
        }
      } else if (next.currentGame?.state == GameState.failed &&
          previous?.currentGame?.state != GameState.failed) {
        _showGameOverDialog();
      }
    });

    return PopScope(
      // A running game pauses instead of closing, so a stray back press does
      // not throw away the board. The pause dialog offers Quit and Resume.
      canPop: game?.state != GameState.inProgress,
      // The back swipe and the Android back button skip the in-game buttons
      // that call endGame(), which left the timer and music running on the
      // home screen. Ending the game here covers every way of leaving.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          ref.read(gameProvider.notifier).endGame();
        } else {
          _pauseAndAsk();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background(context),
        body: Stack(
          children: [
            Column(
              children: [
                // Use different header for multiplayer. Face to face,
                // player 2's score runs along the top edge, upside down.
                if (isTabletop)
                  _buildTabletopBar(game!, playerIndex: 1)
                else if (isMultiplayer)
                  const MultiplayerHeader()
                else
                  const GameHeader(),
                if (!isTabletop) _buildControls(game),

                // Power-up bar (single player only). It stays mounted while
                // paused and draws nothing then: its confirmation and the
                // rewarded ad pause the game and finish their work afterwards.
                if (!isMultiplayer &&
                    (game?.state == GameState.inProgress || game?.state == GameState.paused))
                  PowerUpBar(
                    isTimedMode: game?.mode == GameMode.timed,
                  ),

                Expanded(
                  child: _buildBoardArea(gameState, isTabletop: isTabletop),
                ),

                // Face to face, the controls sit on player 1's side, next
                // to the phone's owner, above player 1's score.
                if (isTabletop) ...[
                  _buildControls(game),
                  _buildTabletopBar(game!, playerIndex: 0),
                ],
              ],
            ),

            // Preview overlay with countdown
            if (isPreview)
              _PreviewOverlay(progress: gameState.previewProgress),

            // Freeze power-up overlay
            if (ref.watch(isTimerFrozenProvider))
              const _FreezeOverlay(),

            // Time Bonus +15 floating text
            if (_showTimeBonusAnimation)
              const _TimeBonusFloatingText(),

            // Peek flash effect
            if (_showPeekFlash)
              const _PeekFlashOverlay(),

            // Magnet active indicator
            if (ref.watch(isMagnetActiveProvider))
              const _MagnetActiveOverlay(),

            // Combo popup (single player only)
            if (!isMultiplayer && _currentCombo != null && _currentCombo! >= 2)
              ComboPopup(
                combo: _currentCombo!,
                onComplete: () => setState(() => _currentCombo = null),
              ),

            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  AppColors.primary,
                  AppColors.accent,
                  AppColors.success,
                  AppColors.primaryLight,
                  AppColors.accentLight,
                ],
                numberOfParticles: 30,
                gravity: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// VoiceOver does not read a changed label by itself, so the revealed
  /// picture and the result of each pair are announced (HIG VoiceOver:
  /// "Inform VoiceOver when visible content or layout changes occur").
  void _announceCardChanges(Game? previous, Game? next) {
    if (previous == null || next == null) return;
    if (!MediaQuery.accessibleNavigationOf(context)) return;

    // The preview turns the cards over one by one; announcing each card
    // read up to 100 pictures in a row. It is announced once at the start
    // and once when the cards are face down again.
    if (next.state == GameState.preview || previous.state == GameState.preview) {
      final l10n = AppLocalizations.of(context)!;
      String? message;
      if (next.state == GameState.preview && previous.state != GameState.preview) {
        message = l10n.memorize;
      } else if (previous.state == GameState.preview && next.state == GameState.inProgress) {
        message = l10n.previewOverAnnouncement;
      }
      if (message != null) {
        SemanticsService.sendAnnouncement(View.of(context), message, Directionality.of(context));
      }
      return;
    }

    final before = {for (final card in previous.cards) card.id: card.state};
    final revealed = next.cards
        .where((c) => c.state == CardState.revealed && before[c.id] == CardState.hidden)
        .toList();
    final matched = next.cards
        .where((c) => c.state == CardState.matched && before[c.id] != CardState.matched)
        .length;
    final missed = next.cards
        .where((c) => c.state == CardState.hidden && before[c.id] == CardState.revealed)
        .length;

    final l10n = AppLocalizations.of(context)!;
    String? message;
    if (matched > 0) {
      message = l10n.pairFoundAnnouncement;
    } else if (missed >= 2) {
      message = l10n.pairMissedAnnouncement;
    } else if (revealed.length == 1) {
      // Peek reveals every card at once; announcing all of them is noise.
      message = revealed.first.imageAsset;
    }
    if (message == null) return;

    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
  }

  /// Local multiplayer: VoiceOver says whose turn starts. The banner may be
  /// drawn upside down and the hand-off screen replaces the board, so the
  /// change is announced instead of left to be found.
  void _announceTurnChange(Game? previous, Game? next) {
    if (previous == null || next == null || previous.id != next.id) return;
    if (!next.isMultiplayer) return;
    if (previous.currentPlayerIndex == next.currentPlayerIndex) return;
    if (!MediaQuery.accessibleNavigationOf(context)) return;
    final player = next.currentPlayer;
    if (player == null) return;

    SemanticsService.sendAnnouncement(
      View.of(context),
      AppLocalizations.of(context)!.tabletopTurnFor(player.name),
      Directionality.of(context),
    );
  }

  /// Face to face: player 1 (index 0) along the bottom edge, player 2
  /// (index 1) along the top edge.
  Widget _buildTabletopBar(Game game, {required int playerIndex}) {
    final isCurrentTurn = game.currentPlayerIndex == playerIndex;
    return TabletopScoreBar(
      player: game.players![playerIndex],
      isCurrentTurn: isCurrentTurn,
      hasExtraTurn: isCurrentTurn && game.extraTurnAwarded,
      atTop: playerIndex == 1,
    );
  }

  /// The board, plus what covers it while a local turn passes: the banner on
  /// the new player's edge (face to face) or the hand-off screen (pass the
  /// phone). The board stays the first child of the stack, so its cards keep
  /// their state while the overlays come and go.
  Widget _buildBoardArea(GameStateData gameState, {required bool isTabletop}) {
    final game = gameState.currentGame;
    Widget board = gameState.isLoading
        ? const Center(child: CircularProgressIndicator())
        : game == null && gameState.error != null
            ? _buildStartError()
            : const GameBoard();

    final player = game?.currentPlayer;
    if (gameState.isLoading || game == null || player == null) return board;

    if (isTabletop) {
      // The board sits between the two score bars; the bottom bar keeps
      // clear of the home indicator, so the board does not pad for it.
      board = MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: board,
      );
    }

    final bannerAtTop = isTabletop && game.currentPlayerIndex == 1;
    return Stack(
      fit: StackFit.expand,
      children: [
        board,
        Align(
          alignment: bannerAtTop ? Alignment.topCenter : Alignment.bottomCenter,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: isTabletop && gameState.showTurnTransition
                ? TurnBanner(
                    key: ValueKey(game.currentPlayerIndex),
                    player: player,
                    upsideDown: bannerAtTop,
                  )
                : const SizedBox.shrink(),
          ),
        ),
        if (gameState.awaitingHandoff)
          HandoffScreen(
            player: player,
            onReady: ref.read(gameProvider.notifier).confirmHandoff,
          ),
      ],
    );
  }

  /// Shown when the game could not be created, instead of an endless spinner
  Widget _buildStartError() {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.errorOccurred,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary(context),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            if (widget.mode != 'multiplayer')
              ElevatedButton(
                onPressed: _startGame,
                child: Text(l10n.retry),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.goBack),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(Game? game) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (game?.state == GameState.inProgress) {
                _pauseAndAsk();
                return;
              }
              ref.read(gameProvider.notifier).endGame();
              Navigator.of(context).pop();
            },
          ),
          if (game != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${AppLocalizations.of(context)!.level} ${game.level} • ${game.gridSize.rows}x${game.gridSize.cols}',
                style: TextStyle(
                  color: AppColors.primaryText(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Row(
            children: [
              if (game?.state == GameState.inProgress)
                IconButton(
                  tooltip: AppLocalizations.of(context)!.pause,
                  icon: const Icon(Icons.pause),
                  onPressed: _pauseAndAsk,
                ),
              IconButton(
                tooltip: AppLocalizations.of(context)!.restart,
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  ref.read(gameProvider.notifier).resetGame();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _pauseAndAsk() {
    ref.read(gameProvider.notifier).pauseGame();
    _showPauseDialog();
  }

  void _showPauseDialog() {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      barrierDismissible: false,
      // Back on the dialog means "never mind": without this the back button
      // closed the dialog and left the game paused with no Resume button.
      builder: (dialogContext) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          ref.read(gameProvider.notifier).resumeGame();
          Navigator.of(dialogContext).pop();
        },
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(l10n.gamePaused),
          content: Text(l10n.continueQuestion),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ref.read(gameProvider.notifier).endGame();
                Navigator.of(context).pop();
              },
              child: Text(l10n.quit),
            ),
            ElevatedButton(
              onPressed: () {
                ref.read(gameProvider.notifier).resumeGame();
                Navigator.of(dialogContext).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(l10n.resume),
            ),
          ],
        ),
      ),
    );
  }

  void _showGameCompleteDialog() async {
    final game = ref.read(gameProvider).currentGame;
    if (game == null) return;

    final stars = ref.read(progressProvider.notifier).calculateStars(
          level: game.level,
          score: game.score,
          moves: game.moves,
          pairs: game.gridSize.pairs,
          isPerfectGame: game.isPerfectGame,
        );

    // Save progress with stars and get coins earned (awaited to ensure coins are calculated)
    await _saveProgress(game, stars);

    // The first win is when the daily reminder starts to matter, so the
    // permission alert comes here instead of at launch.
    await NotificationService().requestPermissionAfterFirstWin();

    // A finished level is a natural break; the service skips the first wins.
    await ReviewPromptService().onLevelWon(stars: stars);

    final ads = ref.read(adServiceProvider);
    await ads.recordGameFinished();

    if (!mounted) return;
    final coinsToDouble = _lastCoinsEarned;

    showDialog(
      context: context,
      barrierDismissible: false,
      // The dialog is drawn white in both modes, so its colors come from the
      // light theme; in dark mode they made light text on the white card.
      builder: (dialogContext) => Theme(
        data: AppTheme.lightTheme,
        child: GameCompleteDialog(
          level: game.level,
          stars: stars,
          score: game.score,
          moves: game.moves,
          maxCombo: game.maxCombo,
          isPerfectGame: game.isPerfectGame,
          hasNextLevel: game.level < GameConfig.totalLevels,
          coinsEarned: coinsToDouble,
          threeStarMoves: ProgressNotifier.threeStarMaxMoves(game.gridSize.pairs),
          onWatchAdForDoubleCoins: coinsToDouble > 0 && ref.read(rewardedOfferProvider)
              ? () async {
                  final watched = await ads.showRewarded();
                  if (watched) {
                    await ref.read(walletProvider.notifier).addCoins(coinsToDouble);
                  }
                  return watched;
                }
              : null,
          onMainMenu: () async {
            Navigator.of(dialogContext).pop();
            ref.read(gameProvider.notifier).endGame();
            await ads.showInterstitialIfAllowed();
            if (!mounted) return;
            // The game can be opened from level select; "Main menu" goes home.
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
          onPlayAgain: () async {
            Navigator.of(dialogContext).pop();
            await ads.showInterstitialIfAllowed();
            if (!mounted) return;
            ref.read(gameProvider.notifier).resetGame();
          },
          onNextLevel: game.level < GameConfig.totalLevels
              ? () async {
                  Navigator.of(dialogContext).pop();
                  await ads.showInterstitialIfAllowed();
                  if (!mounted) return;
                  final cardTheme = ref.read(settingsProvider).cardTheme;
                  ref.read(gameProvider.notifier).startGame(
                        level: game.level + 1,
                        mode: game.mode,
                        theme: cardTheme,
                      );
                }
              : null,
        ),
      ),
    );
  }

  /// Seconds a rewarded ad adds to a timed game that ran out of time.
  static const _continueSeconds = 30;

  void _showGameOverDialog() {
    final game = ref.read(gameProvider).currentGame;
    if (game == null) return;

    // Partial completion coins, capped so that losing never beats winning.
    final before = ref.read(progressProvider).getLevelProgress(game.level);
    final partialCoins = CoinRewards.forTimedLoss(
      level: game.level,
      matches: game.matches,
      wonBefore: (before?.timesCompleted ?? 0) > 0,
    );
    final ads = ref.read(adServiceProvider);
    final gameNotifier = ref.read(gameProvider.notifier);

    // The loss counts only once the player gives up: until then a rewarded
    // ad can put the game back in play.
    Future<void> giveUp() async {
      if (partialCoins > 0) {
        await ref.read(walletProvider.notifier).addCoins(partialCoins);
      }
      await _saveGameLoss(game);
      await ads.recordGameFinished();
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Theme(
        data: AppTheme.lightTheme,
        child: GameOverDialog(
          score: game.score,
          matchedPairs: game.matches,
          totalPairs: game.gridSize.pairs,
          coinsEarned: partialCoins,
          continueSeconds: _continueSeconds,
          onWatchAdToContinue: gameNotifier.canContinueAfterTimeUp && ref.read(rewardedOfferProvider)
              ? () async {
                  if (!await ads.showRewarded()) return false;
                  if (!gameNotifier.continueAfterTimeUp(_continueSeconds)) return false;
                  if (dialogContext.mounted) Navigator.of(dialogContext).pop();
                  return true;
                }
              : null,
          onMainMenu: () async {
            Navigator.of(dialogContext).pop();
            await giveUp();
            ref.read(gameProvider.notifier).endGame();
            await ads.showInterstitialIfAllowed();
            if (!mounted) return;
            // The game can be opened from level select; "Main menu" goes home.
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
          onTryAgain: () async {
            Navigator.of(dialogContext).pop();
            await giveUp();
            await ads.showInterstitialIfAllowed();
            if (!mounted) return;
            ref.read(gameProvider.notifier).resetGame();
          },
        ),
      ),
    );
  }

  void _showMultiplayerResultDialog() {
    final game = ref.read(gameProvider).currentGame;
    if (game == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => MultiplayerResultDialog(
        game: game,
        onMainMenu: () {
          Navigator.of(dialogContext).pop();
          ref.read(gameProvider.notifier).endGame();
          // The game can be opened from level select; "Main menu" goes home.
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        onPlayAgain: () {
          Navigator.of(dialogContext).pop();
          ref.read(gameProvider.notifier).resetGame();
        },
      ),
    );
  }
}

/// Preview overlay widget with animated countdown
class _PreviewOverlay extends StatelessWidget {
  final double progress;

  const _PreviewOverlay({required this.progress});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // With Reduce Motion the tweens start at their end value: no zoom.
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          color: Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated "Memorize!" text
              TweenAnimationBuilder<double>(
                tween: Tween(begin: reduceMotion ? 1.2 : 0.8, end: 1.2),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: child,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withOpacity(0.9),
                        AppColors.accent.withOpacity(0.9),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.visibility,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        l10n.memorize,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Circular progress indicator
              SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 6,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progress > 0.3 ? AppColors.success : AppColors.error,
                        ),
                      ),
                    ),
                    // Pulsing eye icon
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: reduceMotion ? 1.1 : 0.9, end: 1.1),
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      builder: (context, scale, child) {
                        return Transform.scale(
                          scale: scale,
                          child: Icon(
                            Icons.remove_red_eye,
                            color: progress > 0.3 ? AppColors.success : AppColors.error,
                            size: 36,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Freeze power-up overlay with ice effect
class _FreezeOverlay extends StatelessWidget {
  const _FreezeOverlay();

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final label = Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.cyan.shade800,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.5),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.ac_unit, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            AppLocalizations.of(context)!.timeFrozen,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );

    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.cyan.withOpacity(0.15),
                Colors.blue.withOpacity(0.08),
                Colors.cyan.withOpacity(0.15),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Frost border effect
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.cyan.withOpacity(0.4),
                      width: 3,
                    ),
                  ),
                ),
              ),
              // Snowflake particles (falling and blinking: off with Reduce Motion)
              if (!reduceMotion) ...List.generate(6, (index) {
                final positions = [
                  const Offset(30, 100),
                  const Offset(80, 200),
                  const Offset(200, 150),
                  const Offset(280, 100),
                  const Offset(150, 300),
                  const Offset(320, 250),
                ];
                return Positioned(
                  left: positions[index].dx,
                  top: positions[index].dy,
                  child: const Icon(
                    Icons.ac_unit,
                    color: Colors.white54,
                    size: 20,
                  )
                      .animate(onPlay: (c) => c.repeat())
                      .fadeIn(duration: 500.ms)
                      .then()
                      .fadeOut(duration: 500.ms)
                      .slideY(begin: 0, end: 0.5, duration: 2000.ms),
                );
              }),
              // Center freeze indicator
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 100),
                  child: reduceMotion
                      ? label
                      : label
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .scale(
                            begin: const Offset(1.0, 1.0),
                            end: const Offset(1.05, 1.05),
                            duration: 800.ms,
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Time Bonus +15 floating text animation
class _TimeBonusFloatingText extends StatelessWidget {
  const _TimeBonusFloatingText();

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final badge = Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.purple.shade400, Colors.purple.shade600],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.timer_outlined, color: Colors.white, size: 28),
              SizedBox(width: 8),
              Text(
                '+15s',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );

    return Positioned(
      top: 120,
      left: 0,
      right: 0,
      child: Center(
        child: reduceMotion
            ? badge
                .animate()
                .fadeIn(duration: 200.ms)
                .then(delay: 900.ms)
                .fadeOut(duration: 400.ms)
            : badge
                .animate()
                .scale(
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1.1, 1.1),
                  duration: 300.ms,
                  curve: Curves.elasticOut,
                )
                .then()
                .scale(
                  begin: const Offset(1.1, 1.1),
                  end: const Offset(1.0, 1.0),
                  duration: 200.ms,
                )
                .then(delay: 600.ms)
                .fadeOut(duration: 400.ms)
                .slideY(begin: 0, end: -0.5, duration: 400.ms),
      ),
    );
  }
}

/// Peek flash effect overlay
class _PeekFlashOverlay extends StatelessWidget {
  const _PeekFlashOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                Colors.white.withOpacity(0.7),
                Colors.blue.withOpacity(0.2),
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: Center(
            child: const Icon(
              Icons.visibility,
              color: Colors.blue,
              size: 60,
            )
                .animate()
                .scale(
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1.5, 1.5),
                  duration: 300.ms,
                )
                .fadeOut(duration: 300.ms),
          ),
        )
            .animate()
            .fadeIn(duration: 100.ms)
            .then()
            .fadeOut(duration: 300.ms),
      ),
    );
  }
}

/// Magnet power-up active indicator
class _MagnetActiveOverlay extends StatelessWidget {
  const _MagnetActiveOverlay();

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final badge = Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.red.shade700,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.5),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🧲', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.tapAnyCard,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );

    return Positioned(
      bottom: 150,
      left: 0,
      right: 0,
      child: Center(
        child: reduceMotion
            ? badge
            : badge
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(
                  begin: const Offset(1.0, 1.0),
                  end: const Offset(1.05, 1.05),
                  duration: 600.ms,
                )
                .shimmer(duration: 1500.ms, color: Colors.white.withOpacity(0.3)),
      ),
    );
  }
}
