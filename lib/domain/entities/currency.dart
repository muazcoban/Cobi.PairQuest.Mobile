/// Currency types in the game
enum CurrencyType {
  /// Coins - earned through gameplay, daily rewards, quests
  coins,

  /// Gems - premium currency, rare rewards
  gems,
}

/// Player's wallet containing all currencies
class PlayerWallet {
  final int coins;
  final int gems;

  const PlayerWallet({
    this.coins = 0,
    this.gems = 0,
  });

  PlayerWallet copyWith({
    int? coins,
    int? gems,
  }) {
    return PlayerWallet(
      coins: coins ?? this.coins,
      gems: gems ?? this.gems,
    );
  }

  /// Add coins to wallet
  PlayerWallet addCoins(int amount) {
    return copyWith(coins: coins + amount);
  }

  /// Add gems to wallet
  PlayerWallet addGems(int amount) {
    return copyWith(gems: gems + amount);
  }

  /// Spend coins (returns null if insufficient)
  PlayerWallet? spendCoins(int amount) {
    if (coins < amount) return null;
    return copyWith(coins: coins - amount);
  }

  /// Spend gems (returns null if insufficient)
  PlayerWallet? spendGems(int amount) {
    if (gems < amount) return null;
    return copyWith(gems: gems - amount);
  }

  /// Check if can afford coins
  bool canAffordCoins(int amount) => coins >= amount;

  /// Check if can afford gems
  bool canAffordGems(int amount) => gems >= amount;

  Map<String, dynamic> toJson() {
    return {
      'coins': coins,
      'gems': gems,
    };
  }

  factory PlayerWallet.fromJson(Map<String, dynamic> json) {
    return PlayerWallet(
      coins: json['coins'] ?? 0,
      gems: json['gems'] ?? 0,
    );
  }

  @override
  String toString() => 'PlayerWallet(coins: $coins, gems: $gems)';
}

/// Coin rewards configuration
class CoinRewards {
  // Game completion rewards (base, multiplied by level)
  static const int gameWinBase = 10;
  static const int gameWinPerLevel = 5;
  static const int threeStarBonus = 20;
  static const int perfectGameBonus = 50;

  // Combo rewards
  static const int comboBonus = 2; // per combo level

  // Quest rewards
  static const int questEasy = 20;
  static const int questMedium = 50;
  static const int questHard = 100;

  // Achievement rewards by rarity
  static const int achievementCommon = 50;
  static const int achievementRare = 100;
  static const int achievementEpic = 250;
  static const int achievementLegendary = 500;

  /// Share of the coins a level pays when it was already won before.
  static const double repeatShare = 0.2;

  /// Coins for winning [level]. The first win pays in full. A level that was
  /// already won pays [repeatShare] of that: replaying the 2x2 level paid
  /// 87 coins every time, which made power-ups (30-100 coins) almost free.
  /// Reaching three stars for the first time still pays its bonuses, so
  /// improving an old result is worth it.
  static int forLevelWin({
    required int level,
    required int stars,
    required bool isPerfect,
    required int maxCombo,
    required bool wonBefore,
    required int previousStars,
  }) {
    final combo = maxCombo > 1 ? (maxCombo - 1) * comboBonus : 0;
    final full = calculateGameWinCoins(level, stars, isPerfect) + combo;
    if (!wonBefore) return full;

    var coins = (full * repeatShare).round();
    if (stars == 3 && previousStars < 3) {
      coins += threeStarBonus + (isPerfect ? perfectGameBonus : 0);
    }
    return coins < 1 ? 1 : coins;
  }

  /// Coins per matched pair when a timed game runs out of time.
  static const int timedLossPerPair = 5;

  /// Coins for a timed game lost on [level] with [matches] pairs found.
  /// It never pays more than half of the level's base win reward, and a
  /// level that was already won pays [repeatShare] of that, like a win.
  /// Before this cap, losing level 20 with 49 pairs paid 245 coins while
  /// winning it paid 110, so losing on purpose was the better deal.
  static int forTimedLoss({
    required int level,
    required int matches,
    required bool wonBefore,
  }) {
    if (matches <= 0) return 0;
    final cap = (gameWinBase + level * gameWinPerLevel) ~/ 2;
    final raw = matches * timedLossPerPair;
    final coins = raw < cap ? raw : cap;
    if (!wonBefore) return coins;
    final repeat = (coins * repeatShare).round();
    return repeat < 1 ? 1 : repeat;
  }

  /// Calculate game win coins based on level
  static int calculateGameWinCoins(int level, int stars, bool isPerfect) {
    int coins = gameWinBase + (level * gameWinPerLevel);

    if (stars == 3) {
      coins += threeStarBonus;
    }

    if (isPerfect) {
      coins += perfectGameBonus;
    }

    return coins;
  }
}
