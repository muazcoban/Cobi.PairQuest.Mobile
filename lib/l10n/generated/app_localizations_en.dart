// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Memoko';

  @override
  String get appSubtitle => 'Memory Match Game';

  @override
  String get classicMode => 'Classic Mode';

  @override
  String get classicModeDesc => 'Play without time limit';

  @override
  String get timedMode => 'Timed Mode';

  @override
  String get timedModeDesc => 'Race against the clock';

  @override
  String get selectLevel => 'Select Level';

  @override
  String get selectLevelDesc => 'Choose your level';

  @override
  String get settings => 'Settings';

  @override
  String get level => 'Level';

  @override
  String levelNumber(int number) {
    return 'Level $number';
  }

  @override
  String get score => 'Score';

  @override
  String get moves => 'Moves';

  @override
  String get pairs => 'Pairs';

  @override
  String get remaining => 'Left';

  @override
  String get time => 'Time';

  @override
  String get combo => 'Combo';

  @override
  String get maxCombo => 'Max Combo';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get restart => 'Restart';

  @override
  String get quit => 'Quit';

  @override
  String get mainMenu => 'Main Menu';

  @override
  String get gamePaused => 'Game Paused';

  @override
  String get continueQuestion => 'Do you want to continue?';

  @override
  String get congratulations => 'Congratulations!';

  @override
  String levelCompleted(int level) {
    return 'Level $level completed!';
  }

  @override
  String get perfectGame => 'Perfect Game!';

  @override
  String get playAgain => 'Play Again';

  @override
  String get nextLevel => 'Next Level';

  @override
  String get timeUp => 'Time\'s Up!';

  @override
  String get timeUpMessage => 'Unfortunately, time ran out.';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get matched => 'Matched';

  @override
  String get tutorial => 'Tutorial';

  @override
  String get veryEasy => 'Very Easy';

  @override
  String get easy => 'Easy';

  @override
  String get medium => 'Medium';

  @override
  String get hard => 'Hard';

  @override
  String get veryHard => 'Very Hard';

  @override
  String get expert => 'Expert';

  @override
  String get legendary => 'Legendary';

  @override
  String get master => 'Master';

  @override
  String get language => 'Language';

  @override
  String get turkish => 'Türkçe';

  @override
  String get english => 'English';

  @override
  String get sound => 'Sound';

  @override
  String get music => 'Music';

  @override
  String get musicDesc => 'Background music';

  @override
  String get soundEffects => 'Sound Effects';

  @override
  String get soundEffectsDesc => 'Game sounds and UI feedback';

  @override
  String get vibration => 'Vibration';

  @override
  String get theme => 'Theme';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get systemDefault => 'System Default';

  @override
  String get cardTheme => 'Card Theme';

  @override
  String get randomTheme => 'Random';

  @override
  String get animals => 'Animals';

  @override
  String get fruits => 'Fruits';

  @override
  String get flags => 'Flags';

  @override
  String get sports => 'Sports';

  @override
  String get nature => 'Nature';

  @override
  String get travel => 'Transportation';

  @override
  String get food => 'Food';

  @override
  String get objects => 'Objects';

  @override
  String get stars => 'Stars';

  @override
  String get bestScore => 'Best Score';

  @override
  String get bestTime => 'Best Time';

  @override
  String get statistics => 'Statistics';

  @override
  String get totalGames => 'Total Games';

  @override
  String get gamesWon => 'Games Won';

  @override
  String get totalPlayTime => 'Total Play Time';

  @override
  String get locked => 'Locked';

  @override
  String get unlocked => 'Unlocked';

  @override
  String get overview => 'Overview';

  @override
  String get performance => 'Performance';

  @override
  String get records => 'Records';

  @override
  String get progress => 'Progress';

  @override
  String get playTime => 'Play Time';

  @override
  String get winRate => 'Win Rate';

  @override
  String get avgMoves => 'Avg. Moves';

  @override
  String get totalMatches => 'Total Matches';

  @override
  String get starsEarned => 'Stars Earned';

  @override
  String get highestCombo => 'Best Combo';

  @override
  String get longestStreak => 'Best Streak';

  @override
  String get perfectGames => 'Perfect Games';

  @override
  String get threeStarLevels => '3-Star Levels';

  @override
  String get levelProgress => 'Level Progress';

  @override
  String get achievements => 'Achievements';

  @override
  String get achievementUnlocked => 'Achievement Unlocked!';

  @override
  String achievementsEarned(Object count, Object total) {
    return '$count / $total Earned';
  }

  @override
  String get locked_achievement => 'Keep playing to unlock';

  @override
  String get dailyQuests => 'Daily Quests';

  @override
  String questsCompleted(Object count, Object total) {
    return '$count / $total Completed';
  }

  @override
  String get claimReward => 'Claim';

  @override
  String get claimed => 'Claimed';

  @override
  String questRefresh(Object hours, Object minutes) {
    return 'New quests in ${hours}h ${minutes}m';
  }

  @override
  String get leaderboard => 'Leaderboard';

  @override
  String get yourRank => 'Your Rank';

  @override
  String get topPlayers => 'Top Players';

  @override
  String get noScoresYet => 'No scores yet';

  @override
  String get playGamesToSeeScores => 'Play games to see your scores!';

  @override
  String get allLevels => 'All Levels';

  @override
  String get you => 'You';

  @override
  String get playerName => 'Player Name';

  @override
  String get tapToChange => 'Tap to change';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get dailyReward => 'Daily Reward';

  @override
  String get dailyRewardClaimed => 'Come back tomorrow!';

  @override
  String get claimDailyReward => 'Claim Your Reward';

  @override
  String streakBonus(Object day) {
    return 'Streak Bonus: Day $day';
  }

  @override
  String get memorize => 'Memorize!';

  @override
  String get localMultiplayer => 'Local Multiplayer';

  @override
  String get localMultiplayerDesc => 'Play with friends';

  @override
  String get playerCount => 'Number of Players';

  @override
  String get players => 'Players';

  @override
  String get startGame => 'Start Game';

  @override
  String get yourTurn => 'Your Turn';

  @override
  String get gameOver => 'Game Over';

  @override
  String get wins => 'wins';

  @override
  String get player => 'Player';

  @override
  String get signIn => 'Sign In';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get signInToSaveProgress =>
      'Sign in to save your progress and compete on leaderboards';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get account => 'Account';

  @override
  String get guest => 'Guest';

  @override
  String get linkAccount => 'Link Account';

  @override
  String get linkAccountDesc => 'Link your account to save progress';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountConfirm =>
      'Are you sure you want to delete your account? This action cannot be undone.';

  @override
  String get accountLinked => 'Account linked successfully!';

  @override
  String get signInRequired => 'Sign in required';

  @override
  String get signInToSubmitScore =>
      'Sign in to submit your score to the global leaderboard';

  @override
  String get globalLeaderboard => 'Global Leaderboard';

  @override
  String get localLeaderboard => 'Local Scores';

  @override
  String get notifications => 'Notifications';

  @override
  String get dailyReminder => 'Daily Reminder';

  @override
  String get dailyReminderDesc => 'Remind me to play';

  @override
  String get achievementAlerts => 'Achievement Alerts';

  @override
  String get achievementAlertsDesc => 'Notify when achievements unlock';

  @override
  String get questAlerts => 'Quest Alerts';

  @override
  String get questAlertsDesc => 'Notify when quests complete';

  @override
  String get reminderTime => 'Reminder Time';

  @override
  String get coins => 'Coins';

  @override
  String get gems => 'Gems';

  @override
  String get wallet => 'Wallet';

  @override
  String get notEnoughCoins => 'Not enough coins';

  @override
  String get notEnoughGems => 'Not enough gems';

  @override
  String get purchase => 'Purchase';

  @override
  String get purchaseSuccess => 'Purchase successful!';

  @override
  String get powerUps => 'Power-Ups';

  @override
  String get powerUpPeek => 'Peek';

  @override
  String get powerUpPeekDesc => 'Show all cards for a few seconds';

  @override
  String get powerUpFreeze => 'Freeze';

  @override
  String get powerUpFreezeDesc => 'Pause the timer for 10 seconds';

  @override
  String get powerUpHint => 'Hint';

  @override
  String get powerUpHintDesc => 'Highlight a matching pair';

  @override
  String get powerUpShuffle => 'Shuffle';

  @override
  String get powerUpShuffleDesc => 'Reshuffle unmatched cards';

  @override
  String get powerUpTimeBonus => 'Time Bonus';

  @override
  String get powerUpTimeBonusDesc => 'Add extra time';

  @override
  String get powerUpMagnet => 'Magnet';

  @override
  String get powerUpMagnetDesc => 'Next card automatically finds its match';

  @override
  String get powerUpUsed => 'Power-up used!';

  @override
  String powerUpActive(Object seconds) {
    return 'Active: ${seconds}s';
  }

  @override
  String get powerUpLimitReached => 'Limit reached for this game';

  @override
  String get timedModeOnly => 'Only available in Timed Mode';

  @override
  String get buyPowerUp => 'Buy Power-Up';

  @override
  String get usePowerUp => 'Use';

  @override
  String owned(Object count) {
    return 'Owned: $count';
  }

  @override
  String get shop => 'Shop';

  @override
  String get inventory => 'Inventory';

  @override
  String get emptyInventory => 'No power-ups yet';

  @override
  String get timeFrozen => 'TIME FROZEN';

  @override
  String get tapAnyCard => 'TAP ANY CARD';

  @override
  String get onlineMultiplayer => 'Online 1v1';

  @override
  String get onlineMultiplayerDesc => 'Play against real players';

  @override
  String get loginRequired => 'Login Required';

  @override
  String get loginToPlayOnline => 'Sign in to play online matches';

  @override
  String get login => 'Login';

  @override
  String get errorOccurred => 'An error occurred';

  @override
  String get retry => 'Retry';

  @override
  String get quickPlay => 'Quick Play';

  @override
  String get quickPlayDesc => 'Find a casual match';

  @override
  String get rankedPlay => 'Ranked';

  @override
  String get rankedPlayDesc => 'Compete for rating';

  @override
  String get ranked => 'Ranked';

  @override
  String get casual => 'Casual';

  @override
  String get moreOptions => 'More Options';

  @override
  String get playWithFriend => 'Play with Friend';

  @override
  String get comingSoon => 'Coming Soon';

  @override
  String get findingMatch => 'Finding Match';

  @override
  String get searchingForOpponent => 'Searching for opponent...';

  @override
  String get matchFound => 'Match Found!';

  @override
  String get searchTimeout => 'Search Timeout';

  @override
  String get noOpponentFound => 'No opponent found. Try again?';

  @override
  String get preparingMatch => 'Preparing match...';

  @override
  String get searchTime => 'Time';

  @override
  String get ratingRange => 'Rating';

  @override
  String get ok => 'OK';

  @override
  String get gameNotFound => 'Game not found';

  @override
  String get goBack => 'Go Back';

  @override
  String get opponentTurn => 'Opponent\'s Turn';

  @override
  String get pairsRemaining => 'pairs left';

  @override
  String get draw => 'Draw!';

  @override
  String get youWin => 'You Win!';

  @override
  String get youLose => 'You Lose';

  @override
  String get opponentLeft => 'Opponent Left';

  @override
  String get youLeftGame => 'You forfeited the game';

  @override
  String get leaveGame => 'Leave Game?';

  @override
  String get leaveGameConfirm => 'Leaving will count as a loss. Are you sure?';

  @override
  String get leave => 'Leave';

  @override
  String get losses => 'Losses';

  @override
  String get friends => 'Friends';

  @override
  String get friendsList => 'Friends List';

  @override
  String get friendRequests => 'Friend Requests';

  @override
  String get noFriendsYet => 'No Friends Yet';

  @override
  String get addFriendsToPlay => 'Add friends to play together!';

  @override
  String get addFriend => 'Add Friend';

  @override
  String get noFriendRequests => 'No friend requests';

  @override
  String get offline => 'Offline';

  @override
  String get online => 'Online';

  @override
  String get inviteToGame => 'Invite to Game';

  @override
  String get removeFriend => 'Remove Friend';

  @override
  String get invitationSent => 'Invitation sent!';

  @override
  String get invitationFailed => 'Failed to send invitation';

  @override
  String get removeFriendConfirm =>
      'Are you sure you want to remove this friend?';

  @override
  String get remove => 'Remove';

  @override
  String get friendRemoved => 'Friend removed';

  @override
  String get wantsToBeYourFriend => 'wants to be your friend';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get friendRequestAccepted => 'Friend request accepted!';

  @override
  String get friendRequestDeclined => 'Friend request declined';

  @override
  String get searchByName => 'Search by name...';

  @override
  String get noUsersFound => 'No users found';

  @override
  String get searchForFriends => 'Search for friends';

  @override
  String get enterAtLeast3Chars => 'Enter at least 3 characters';

  @override
  String get pending => 'Pending';

  @override
  String get friendRequestSent => 'Friend request sent!';

  @override
  String get gameInvitation => 'Game Invitation';

  @override
  String get wantsToPlayWithYou => 'wants to play with you';

  @override
  String get waitingForResponse => 'Waiting for Response';

  @override
  String get invitationSentTo => 'Invitation sent to';

  @override
  String get invitationDeclined => 'Invitation was declined';

  @override
  String get invitationExpired => 'Invitation expired';

  @override
  String get onlineLeaderboard => 'Online Leaderboard';

  @override
  String get global => 'Global';

  @override
  String get pointsToNext => 'points to next tier';

  @override
  String get onlineNow => 'Online';

  @override
  String get noFriendsOnLeaderboard => 'No friends on leaderboard yet';

  @override
  String get noPlayersYet => 'No players yet';

  @override
  String get noRankedPlayersYet =>
      'Nobody has played a ranked match yet. Play one to get on the list.';

  @override
  String get unranked => 'Unranked';

  @override
  String get matchEndedNoResult => 'Match ended without a result';

  @override
  String get opponentNeverPlayed =>
      'Your opponent never made a move. This match does not count toward your rating or stats.';

  @override
  String winsShort(int count) {
    return '${count}W';
  }

  @override
  String lossesShort(int count) {
    return '${count}L';
  }

  @override
  String rankedRecord(int wins, int losses) {
    return '${wins}W - ${losses}L';
  }

  @override
  String get tierBronze => 'Bronze';

  @override
  String get tierSilver => 'Silver';

  @override
  String get tierGold => 'Gold';

  @override
  String get tierPlatinum => 'Platinum';

  @override
  String get tierDiamond => 'Diamond';

  @override
  String get tierMaster => 'Master';

  @override
  String get rating => 'Rating';

  @override
  String get turnTimedOut => 'Time\'s up, the turn passed to your opponent';

  @override
  String get opponentNotResponding => 'Opponent is not responding';

  @override
  String get claimWin => 'Claim the win';

  @override
  String get deleteAccountDetails =>
      'Your profile, rating, friends, invitations, cloud wallet and global scores are deleted permanently. Single-player progress on this device stays.';

  @override
  String get deleteAccountReauth =>
      'You will be asked to sign in with Google again to continue.';

  @override
  String get accountDeleted => 'Your account was deleted';

  @override
  String get accountDeletionFailed =>
      'The account could not be deleted. Check your connection and try again.';

  @override
  String get accountDeletionWrongAccount =>
      'Sign in with the account you want to delete';

  @override
  String cardPosition(int row, int column) {
    return 'Row $row, column $column';
  }

  @override
  String get cardFaceDown => 'face down';

  @override
  String cardFaceUp(String image) {
    return 'face up, $image';
  }

  @override
  String cardMatchedState(String image) {
    return 'matched, $image';
  }

  @override
  String get pairFoundAnnouncement => 'Match';

  @override
  String get pairMissedAnnouncement => 'No match';

  @override
  String powerUpButtonLabel(String name, int count) {
    return '$name, $count left';
  }

  @override
  String get timerFrozen => 'FROZEN';

  @override
  String get comboAmazing => 'AMAZING!';

  @override
  String get comboFantastic => 'FANTASTIC!';

  @override
  String get comboGreat => 'GREAT!';

  @override
  String get comboTitle => 'COMBO!';

  @override
  String get signInWithApple => 'Sign in with Apple';

  @override
  String get signedInWithApple => 'Using Sign in with Apple';

  @override
  String get deleteAccountReauthApple =>
      'You will be asked to sign in with Apple again to continue.';

  @override
  String get reportPlayer => 'Report';

  @override
  String get blockPlayer => 'Block';

  @override
  String reportPlayerTitle(String name) {
    return 'Report $name';
  }

  @override
  String get reportReasonOffensiveName => 'Offensive name';

  @override
  String get reportReasonOffensivePhoto => 'Offensive profile photo';

  @override
  String get reportReasonHarassment => 'Harassment or unwanted invitations';

  @override
  String get reportReasonCheating => 'Cheating';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportAlsoBlock => 'Block this player';

  @override
  String get reportSend => 'Send';

  @override
  String get reportSent =>
      'We received your report. We will review it and remove the player\'s name or account if needed.';

  @override
  String get reportFailed =>
      'The report could not be sent. Check your connection and try again.';

  @override
  String blockPlayerTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get blockPlayerDesc =>
      'This player can\'t send you friend requests or game invitations and won\'t be matched with you. If you are friends, the friendship ends. You can unblock them in Settings.';

  @override
  String playerBlocked(String name) {
    return '$name is blocked';
  }

  @override
  String get blockFailed => 'The player could not be blocked. Try again.';

  @override
  String get playerOptions => 'Player options';

  @override
  String get blockedPlayers => 'Blocked players';

  @override
  String get noBlockedPlayers => 'You haven\'t blocked anyone';

  @override
  String get unblock => 'Unblock';

  @override
  String get contactUs => 'Contact us';

  @override
  String get nameNotAllowed => 'This name can\'t be used. Choose another one.';

  @override
  String get signInPromptTitle => 'Put your scores on the global leaderboard';

  @override
  String get signInPromptBody =>
      'Sign in to play online and keep your coins and power-ups on every device.';

  @override
  String get notNow => 'Not now';

  @override
  String pairsCount(int count) {
    return '$count pairs';
  }

  @override
  String bestScoreValue(int score) {
    return 'Best: $score';
  }

  @override
  String dayNumber(int day) {
    return 'Day $day';
  }

  @override
  String rewardClaimed(String items) {
    return '$items claimed!';
  }

  @override
  String rewardCoins(int count) {
    return '+$count coins';
  }

  @override
  String rewardGems(int count) {
    return '+$count gems';
  }

  @override
  String get rewardPowerUp => '+1 power-up';

  @override
  String get reminderRewardTitle => 'Your daily reward is ready';

  @override
  String get reminderRewardBody => 'Drop by to collect today\'s coins.';

  @override
  String get reminderStreakBody =>
      'Keep your streak going: collect today\'s reward.';

  @override
  String get reminderQuestsTitle => 'New daily quests';

  @override
  String get reminderQuestsBody =>
      'Finish today\'s quests and collect the rewards.';

  @override
  String get reminderLevelTitle => 'Your next level is waiting';

  @override
  String get reminderLevelBody => 'Play a round to keep your memory sharp.';

  @override
  String get reminderRankTitle => 'Your place on the leaderboard';

  @override
  String get reminderRankBody => 'Play a round and raise your score.';

  @override
  String get reminderSignInBody =>
      'Sign in to compare your score with other players.';

  @override
  String get reminderFriendTitle => 'Race a friend';

  @override
  String get reminderFriendBody => 'Play local multiplayer on one device.';

  @override
  String get settingsDesc => 'Account, sound, theme and notifications';

  @override
  String get questCompleted => 'Quest completed';

  @override
  String durationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get chooseAccountName => 'Choose your player name';

  @override
  String get chooseAccountNameDesc =>
      'This name appears in online games, on leaderboards and in friend requests.';

  @override
  String get watchAdDoubleCoins => 'Watch an ad: 2× coins';

  @override
  String get coinsDoubled => 'Coins doubled';

  @override
  String watchAdContinue(int seconds) {
    return 'Watch an ad: +$seconds s';
  }

  @override
  String get watchAdDoubleReward => 'Watch an ad: 2× coins';

  @override
  String get watchAdHint => 'Free hint for watching an ad';

  @override
  String get adNotAvailable =>
      'No ad is available right now. Try again in a moment.';

  @override
  String get adsSection => 'Ads';

  @override
  String get removeAds => 'Remove ads';

  @override
  String get removeAdsDesc =>
      'One-time purchase. Ads between levels stop; the optional reward videos stay.';

  @override
  String get adsRemoved => 'Ads removed. Thank you!';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get restoreNothing => 'No earlier purchase was found.';

  @override
  String get restoreDone => 'Purchase restored. Ads are off.';

  @override
  String get purchaseFailed =>
      'The purchase did not go through. You were not charged.';

  @override
  String get storeUnavailable => 'The store is not available right now.';

  @override
  String get reportAd => 'Report an inappropriate ad';

  @override
  String get reportAdDesc => 'Tell us what you saw and we will block it.';

  @override
  String get adPrivacyOptions => 'Ad privacy choices';

  @override
  String get ageScreenTitle => 'Let\'s get to know you!';

  @override
  String get ageScreenBody =>
      'What year were you born? We ask to set up the game for you; only the result stays on this device.';

  @override
  String get ageScreenContinue => 'Continue';

  @override
  String get significantUpdateAds =>
      'This update adds ads and an optional one-time purchase that removes the ads between levels.';

  @override
  String get ageScreenPickYear => 'Pick your year';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get shopBuy => 'Buy';

  @override
  String get shopUsedInSolo => 'Used in single-player games.';

  @override
  String get shopQuantity => 'Quantity';

  @override
  String get shopPayWith => 'Pay with';

  @override
  String shopBuyForCoins(Object amount) {
    return 'Buy · $amount coins';
  }

  @override
  String shopBuyForGems(Object amount) {
    return 'Buy · $amount gems';
  }

  @override
  String get shopGemConfirmTitle => 'Buy with gems?';

  @override
  String shopGemConfirmBody(Object amount, Object count, Object item) {
    return 'This spends $amount gems on $item ×$count.';
  }

  @override
  String shopPurchased(Object count, Object item) {
    return '$item ×$count bought';
  }

  @override
  String get cardMotion => 'Card animation';

  @override
  String get cardMotionSystem => 'Follow the device';

  @override
  String get cardMotionFlip => 'Flip the cards';

  @override
  String get cardMotionFade => 'Fade';

  @override
  String get shopUndo => 'Undo';

  @override
  String get shopUndone => 'Purchase undone';

  @override
  String get shopUndoFailed => 'Can\'t undo: some were already used';

  @override
  String get ageScreenPickDecade => 'Which years were you born between?';

  @override
  String get ageScreenChangeDecade => 'Change';

  @override
  String get tabletopSeatingTitle => 'Seating';

  @override
  String get tabletopSeatingFaceToFace => 'Face to face';

  @override
  String get tabletopSeatingFaceToFaceHint =>
      'Put the phone on the table. Player 1 sits at the bottom edge, player 2 at the top edge.';

  @override
  String get tabletopSeatingPass => 'Pass the phone';

  @override
  String get tabletopSeatingPassHint => 'Whoever has the turn holds the phone.';

  @override
  String get tabletopSeatingGroupNote =>
      'With 3 or 4 players, the phone is passed around.';

  @override
  String get tabletopTurnBanner => 'Your turn';

  @override
  String tabletopTurnFor(String name) {
    return '$name, your turn';
  }

  @override
  String get tabletopHandoffPass => 'Pass the phone';

  @override
  String get tabletopHandoffBody =>
      'Tap the button when you are ready. The board stays hidden until then.';

  @override
  String get tabletopHandoffReady => 'I\'m ready';

  @override
  String get tabletopExtraTurn => '+1 turn';

  @override
  String get tabletopExtraTurnLabel => 'found a pair, plays again';

  @override
  String tabletopScoreLabel(String name, int score, int matches) {
    String _temp0 = intl.Intl.pluralLogic(
      matches,
      locale: localeName,
      other: '$matches pairs',
      one: '1 pair',
    );
    return '$name: $score points, $_temp0';
  }

  @override
  String get tabletopTurnState => 'playing now';

  @override
  String get onlineYourTurnBanner => 'Your turn';

  @override
  String threeStarGoal(int moves) {
    return '3 stars: $moves moves or fewer';
  }

  @override
  String get dailyRewardReady => 'Daily reward ready';

  @override
  String rewardsReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rewards ready',
      one: '1 reward ready',
    );
    return '$_temp0';
  }

  @override
  String get dailyRewardGraceUsed =>
      'You took a day off and your streak goes on. One day off a week does not break it.';

  @override
  String get previewOverAnnouncement => 'Cards are face down, the game starts';

  @override
  String opponentCardAnnouncement(String card) {
    return 'Opponent turned over $card';
  }

  @override
  String get opponentPairFoundAnnouncement => 'Opponent found a pair';

  @override
  String get opponentPairMissedAnnouncement => 'Opponent missed';

  @override
  String starsEarnedLabel(int count) {
    return '$count of 3 stars';
  }

  @override
  String walletButtonLabel(int coins, int gems) {
    return '$coins coins, $gems gems. Opens the shop';
  }

  @override
  String powerUpConfirmStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count, and this uses one.',
      one: 'You have 1, and this uses it.',
    );
    return '$_temp0';
  }

  @override
  String get errorNetwork =>
      'Could not connect. Check your internet connection and try again.';

  @override
  String get errorGeneric =>
      'Something went wrong. Please try again in a moment.';
}
