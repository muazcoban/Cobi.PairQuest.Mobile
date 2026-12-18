import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/game.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../core/services/age_signals_service.dart';
import '../../../core/services/notification_service.dart';
import '../../providers/ads_provider.dart';
import '../../providers/age_provider.dart';
import '../../providers/auth_provider.dart';
import '../onboarding/age_screen.dart';
import '../../providers/daily_quest_provider.dart';
import '../../providers/daily_reward_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/leaderboard_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/dialogs/daily_reward_dialog.dart';
import '../../widgets/home/sign_in_prompt_card.dart';
import '../achievements/achievements_screen.dart';
import '../game/game_screen.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../levels/level_select_screen.dart';
import '../multiplayer/multiplayer_lobby_screen.dart';
import '../online/online_lobby_screen.dart';
import '../quests/daily_quests_screen.dart';
import '../settings/settings_screen.dart';
import '../shop/shop_screen.dart';
import '../stats/statistics_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Check for daily reward on app start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startupFlow();
      _syncPendingScores();
      // The store replays unfinished purchases at start; listen right away.
      ref.read(removeAdsProvider);
      // Schedules the daily reminder now, so its text follows the language
      // and sign-in state without the settings screen being opened.
      ref.read(notificationSettingsProvider);
    });
  }

  /// Sync any pending leaderboard scores in the background
  Future<void> _syncPendingScores() async {
    final leaderboardNotifier = ref.read(leaderboardProvider.notifier);
    await leaderboardNotifier.waitForLoad();

    // Sync in background - don't block UI
    leaderboardNotifier.syncPending();
  }

  /// The one-time age screen comes first, then the store's age signal, then
  /// the daily reward.
  Future<void> _startupFlow() async {
    final ageNotifier = ref.read(ageGroupProvider.notifier);
    await ageNotifier.ready;
    if (!mounted) return;

    // Every player answers the app's own neutral age screen once, before
    // any store prompt or ad (Google Play Families policy, neutral age
    // screen). The store's signal does not stand in for it: Play rejected
    // version code 10, where an adult signal skipped the screen.
    final firstLaunch = ref.read(ageScreenNeededProvider);
    if (firstLaunch) {
      await Navigator.of(context).push(
        MaterialPageRoute(fullscreenDialog: true, builder: (_) => const AgeScreen()),
      );
      if (!mounted) return;
    }

    // The app store's age range, where it shares one (Texas and other US
    // states with app store laws). It only makes the group stricter. Read
    // on every start and kept in memory only.
    final signal = await ref.read(ageSignalsSourceProvider).check();
    if (!mounted) return;
    ref.read(storeAgeSignalProvider.notifier).state = signal;
    if (signal != null && signal.adultNotificationRequired && signal.isAdult) {
      await _acknowledgeAdsUpdate();
      if (!mounted) return;
    }
    // A child on a device that was already signed in: online features
    // close, so the account signs out too. Progress on the device stays.
    if (!ref.read(onlineAllowedProvider) && ref.read(authProvider).isAuthenticated) {
      await ref.read(authProvider.notifier).signOut();
      if (!mounted) return;
    }
    // Nothing reaches an ad network before the age is known (COPPA 312.2).
    // Preloading here keeps the first "watch ad" button from waiting.
    ref.read(adServiceProvider).initialize();
    // Push messages only for 13+; a child's device gets no push token.
    if (ref.read(onlineAllowedProvider)) {
      NotificationService().enableRemoteMessaging();
    }
    // On the first launch the age screen has just closed: a second window
    // on top of it hid the menu (HIG Alerts: avoid an alert at launch). The
    // first daily reward waits for the next launch; it stays claimable.
    if (!firstLaunch) await _checkDailyReward();
  }

  /// The update that added ads and the purchase is a "significant change"
  /// under Texas SB 2420; where the law asks for it, Apple's sheet tells
  /// adults about it once.
  Future<void> _acknowledgeAdsUpdate() async {
    const key = 'significant_update_ack';
    const change = 'ads-and-remove-ads-2026';
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(key) == change || !mounted) return;
    final shown = await acknowledgeSignificantUpdate(AppLocalizations.of(context)!.significantUpdateAds);
    if (shown) await prefs.setString(key, change);
  }

  Future<void> _checkDailyReward() async {
    final rewardNotifier = ref.read(dailyRewardProvider.notifier);

    // Wait for progress to be loaded from storage
    await rewardNotifier.waitForLoad();

    // Check if reward can be claimed after loading
    if (!mounted) return;
    // No snackbar after the claim: it covered the bottom of the menu, and
    // the wallet at the top already shows the new amount.
    if (rewardNotifier.canClaim) {
      showDialog(
        context: context,
        builder: (context) => const DailyRewardDialog(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final musicEnabled = settings.musicEnabled;
    final onlineAllowed = ref.watch(onlineAllowedProvider);
    // Rewards waiting on the home screen: today's daily reward (its window
    // opens only at launch) and finished quests not yet taken.
    final dailyRewardReady = ref.watch(dailyRewardProvider).canClaimToday &&
        ref.read(dailyRewardProvider.notifier).isLoaded;
    final questRewardsReady = ref.watch(dailyQuestProvider).claimableCount;

    // White status bar icons on the teal gradient
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              // White text needs 4.5:1 on every part of the gradient;
              // primaryLight gives only 3.74:1.
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Top bar - wallet and music toggle. Outside the scroll view,
                // so scrolled content does not pass under it.
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Wallet display
                      _WalletButton(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ShopScreen(),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (dailyRewardReady)
                            IconButton(
                              tooltip: l10n.dailyRewardReady,
                              onPressed: () => showDialog(
                                context: context,
                                builder: (context) => const DailyRewardDialog(),
                              ),
                              icon: const _Badge(
                                child: Icon(
                                  Icons.card_giftcard_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                            ),
                      // Music toggle; VoiceOver reads the on/off state too
                      Semantics(
                        toggled: musicEnabled,
                        child: IconButton(
                          tooltip: AppLocalizations.of(context)!.music,
                          onPressed: () {
                            ref.read(settingsProvider.notifier).toggleMusic();
                          },
                          icon: Icon(
                            musicEnabled
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Main content with scroll
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: Column(
                      children: [
                        // Logo / Title
                        const Icon(
                          Icons.psychology,
                          size: 64,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.appTitle,
                          style: Theme.of(context).textTheme.displayMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.appSubtitle,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: AppColors.textLightSecondary),
                        ),
                        const SizedBox(height: 32),

                        // Play Button - Classic Mode
                        _MenuButton(
                          icon: Icons.play_arrow_rounded,
                          label: l10n.classicMode,
                          sublabel: l10n.classicModeDesc,
                          onTap: () => _startGame(context, GameMode.classic),
                        ),
                        const SizedBox(height: 12),

                        // Timed Mode Button
                        _MenuButton(
                          icon: Icons.timer,
                          label: l10n.timedMode,
                          sublabel: l10n.timedModeDesc,
                          onTap: () => _startGame(context, GameMode.timed),
                        ),
                        const SizedBox(height: 12),

                        // Online Multiplayer Mode Button: 13+ only, since it
                        // needs an account and pairs players with strangers
                        if (onlineAllowed) ...[
                          _MenuButton(
                            icon: Icons.public,
                            label: l10n.onlineMultiplayer,
                            sublabel: l10n.onlineMultiplayerDesc,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const OnlineLobbyScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Local Multiplayer Mode Button
                        _MenuButton(
                          icon: Icons.people,
                          label: l10n.localMultiplayer,
                          sublabel: l10n.localMultiplayerDesc,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const MultiplayerLobbyScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Level Selection
                        _MenuButton(
                          icon: Icons.grid_view_rounded,
                          label: l10n.selectLevel,
                          sublabel: l10n.selectLevelDesc,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const LevelSelectScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Settings Button
                        _MenuButton(
                          icon: Icons.settings,
                          label: l10n.settings,
                          sublabel: l10n.settingsDesc,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const SettingsScreen(),
                            ),
                          ),
                        ),

                        // Only for players who have not signed in, 13+, and
                        // only after their first game
                        if (onlineAllowed) const SignInPromptCard(),

                        const SizedBox(height: 24),

                        // Quick access row for gamification features
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _QuickAccessButton(
                              icon: Icons.insights_rounded,
                              label: l10n.statistics,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const StatisticsScreen(),
                                ),
                              ),
                            ),
                            _QuickAccessButton(
                              icon: Icons.emoji_events_rounded,
                              label: l10n.achievements,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AchievementsScreen(),
                                ),
                              ),
                            ),
                            _QuickAccessButton(
                              icon: Icons.today_rounded,
                              label: l10n.dailyQuests,
                              badgeCount: questRewardsReady,
                              badgeLabel: l10n.rewardsReady(questRewardsReady),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const DailyQuestsScreen(),
                                ),
                              ),
                            ),
                            _QuickAccessButton(
                              icon: Icons.leaderboard_rounded,
                              label: l10n.leaderboard,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const LeaderboardScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Classic and Timed mode continue from the highest unlocked level, so a
  /// new player starts on the 2x2 tutorial level instead of 4x4. After the
  /// last level they open the first level without three stars.
  Future<void> _startGame(BuildContext context, GameMode mode) async {
    await ref.read(progressProvider.notifier).ready;
    if (!context.mounted) return;
    final level = ref.read(progressProvider).nextGoalLevel;

    ref.read(gameProvider.notifier).startGame(level: level, mode: mode);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => GameScreen(
          level: level,
          mode: mode == GameMode.timed ? 'timed' : 'classic',
        ),
      ),
    );
  }
}

class _QuickAccessButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Rewards waiting behind this button; 0 shows no badge.
  final int badgeCount;

  /// What VoiceOver adds to the label while the badge shows.
  final String? badgeLabel;

  const _QuickAccessButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeCount = 0,
    this.badgeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final semanticsLabel = badgeCount > 0 && badgeLabel != null ? '$label, $badgeLabel' : label;
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: badgeCount > 0
                ? _Badge(count: badgeCount, child: Icon(icon, color: Colors.white, size: 26))
                : Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textLightSecondary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      ),
    );
  }
}

/// A small marker on an icon for a reward that waits: a number when
/// [count] is given, a dot otherwise. It is drawn white with a dark edge so
/// it does not rely on colour alone on the teal background.
class _Badge extends StatelessWidget {
  final Widget child;
  final int? count;

  const _Badge({required this.child, this.count});

  @override
  Widget build(BuildContext context) {
    final text = count == null ? null : (count! > 9 ? '9+' : '$count');
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          top: -6,
          right: -8,
          child: Container(
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            padding: EdgeInsets.symmetric(horizontal: text == null ? 0 : 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primaryDark, width: 1.5),
            ),
            alignment: Alignment.center,
            child: text == null
                ? null
                : Text(
                    text,
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sublabel;
  final VoidCallback onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    sublabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textLightSecondary,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.textLightSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletButton extends ConsumerWidget {
  final VoidCallback onTap;

  const _WalletButton({required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);

    // VoiceOver read only the two numbers; it now says what they are and
    // that the button opens the shop.
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.walletButtonLabel(wallet.coins, wallet.gems),
      excludeSemantics: true,
      child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.monetization_on_rounded,
              color: Colors.amber,
              size: 20,
            ),
            const SizedBox(width: 4),
            _PoppingAmount(text: _formatAmount(wallet.coins)),
            const SizedBox(width: 8),
            const Icon(
              Icons.diamond_rounded,
              color: Colors.purpleAccent,
              size: 18,
            ),
            const SizedBox(width: 4),
            _PoppingAmount(text: wallet.gems.toString()),
          ],
        ),
      ),
      ),
    );
  }

  String _formatAmount(int amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toString();
  }
}

/// A wallet amount that pops in when it changes, so a reward shows up where
/// the money is instead of in a snackbar over the menu.
class _PoppingAmount extends StatelessWidget {
  final String text;

  const _PoppingAmount({required this.text});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: Tween<double>(begin: 1.4, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        ),
        child: FadeTransition(opacity: animation, child: child),
      ),
      // Only the new amount is drawn; the old one does not fade out beside it.
      layoutBuilder: (current, previous) => current ?? const SizedBox.shrink(),
      child: Text(
        text,
        key: ValueKey(text),
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
