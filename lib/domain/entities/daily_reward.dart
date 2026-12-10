import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Daily reward types
enum RewardType {
  coins,
  gems,
  powerUp,
}

/// Daily reward model
class DailyReward extends Equatable {
  final int day;
  final RewardType type;
  final int coins;
  final int gems;
  final String? powerUpId; // For power-up rewards
  final IconData icon;

  const DailyReward({
    required this.day,
    required this.type,
    this.coins = 0,
    this.gems = 0,
    this.powerUpId,
    required this.icon,
  });

  /// Legacy getter for backward compatibility
  int get amount => coins;

  @override
  List<Object?> get props => [day, type, coins, gems, powerUpId];
}

/// Daily reward progress
class DailyRewardProgress extends Equatable {
  /// One missed day in this many days keeps the streak going. A missed day
  /// used to reset it to day 1, which hit children the hardest.
  static const int graceEveryDays = 7;

  final int currentStreak;
  final DateTime? lastClaimedAt;
  final int totalClaimed;

  /// The missed day the grace last covered, or null if it was never used.
  final DateTime? graceUsedOn;

  const DailyRewardProgress({
    this.currentStreak = 0,
    this.lastClaimedAt,
    this.totalClaimed = 0,
    this.graceUsedOn,
  });

  /// Calendar days from [from] to [to]. Counted on dates, so a daylight
  /// saving change (a 23 or 25 hour day) does not change the count.
  static int _daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day)
          .difference(DateTime.utc(from.year, from.month, from.day))
          .inDays;

  /// True on a calendar day after the last claim. A day before it (the clock
  /// set back) does not count: before, switching the device clock between two
  /// days gave a reward on every switch. Setting the clock forward still
  /// works until the real date catches up; stopping that needs server time.
  bool get canClaimToday {
    if (lastClaimedAt == null) return true;
    return _daysBetween(lastClaimedAt!, DateTime.now()) > 0;
  }

  /// The day after the last claim: the day a claim two days later missed.
  DateTime? get _missedDay => lastClaimedAt == null
      ? null
      : DateTime.utc(lastClaimedAt!.year, lastClaimedAt!.month, lastClaimedAt!.day + 1);

  /// Whether the weekly missed day is still free: it was never used, or it
  /// covered a day at least [graceEveryDays] before the one missed now.
  bool get _graceAvailable {
    final missed = _missedDay;
    if (missed == null) return false;
    if (graceUsedOn == null) return true;
    return _daysBetween(graceUsedOn!, missed) >= graceEveryDays;
  }

  /// True when a claim today keeps the streak only thanks to the weekly
  /// missed day. The reward window says so.
  bool get usesGraceToday =>
      lastClaimedAt != null &&
      _daysBetween(lastClaimedAt!, DateTime.now()) == 2 &&
      _graceAvailable;

  /// Whether a claim today continues the streak: the last claim was today
  /// or yesterday, or one day was missed and the weekly grace is free.
  bool get isStreakValid {
    if (lastClaimedAt == null) return true;
    final days = _daysBetween(lastClaimedAt!, DateTime.now());
    return days <= 1 || usesGraceToday;
  }

  /// Progress after a claim at [now] that reaches [streak] and pays [coins].
  DailyRewardProgress claimed({
    required DateTime now,
    required int streak,
    required int coins,
  }) {
    return DailyRewardProgress(
      currentStreak: streak,
      lastClaimedAt: now,
      totalClaimed: totalClaimed + coins,
      graceUsedOn: usesGraceToday ? _missedDay : graceUsedOn,
    );
  }

  /// The streak the reward window shows. Before today's claim it counts
  /// today, so a new player reads "day 1" instead of "day 0".
  int get displayStreak {
    if (!canClaimToday) return currentStreak;
    return isStreakValid ? currentStreak + 1 : 1;
  }

  /// Get current day in the reward cycle (1-7)
  int get currentDay {
    if (!isStreakValid) return 1;
    return ((currentStreak - 1) % 7) + 1;
  }

  /// Get next reward day
  int get nextRewardDay {
    if (!canClaimToday) {
      return ((currentStreak) % 7) + 1;
    }
    if (!isStreakValid) return 1;
    return (currentStreak % 7) + 1;
  }

  DailyRewardProgress copyWith({
    int? currentStreak,
    DateTime? lastClaimedAt,
    int? totalClaimed,
    DateTime? graceUsedOn,
  }) {
    return DailyRewardProgress(
      currentStreak: currentStreak ?? this.currentStreak,
      lastClaimedAt: lastClaimedAt ?? this.lastClaimedAt,
      totalClaimed: totalClaimed ?? this.totalClaimed,
      graceUsedOn: graceUsedOn ?? this.graceUsedOn,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentStreak': currentStreak,
      'lastClaimedAt': lastClaimedAt?.toIso8601String(),
      'totalClaimed': totalClaimed,
      'graceUsedOn': graceUsedOn?.toIso8601String(),
    };
  }

  factory DailyRewardProgress.fromJson(Map<String, dynamic> json) {
    return DailyRewardProgress(
      currentStreak: json['currentStreak'] ?? 0,
      lastClaimedAt: json['lastClaimedAt'] != null
          ? DateTime.parse(json['lastClaimedAt'])
          : null,
      totalClaimed: json['totalClaimed'] ?? 0,
      graceUsedOn: json['graceUsedOn'] != null
          ? DateTime.parse(json['graceUsedOn'])
          : null,
    );
  }

  @override
  List<Object?> get props => [currentStreak, lastClaimedAt, totalClaimed, graceUsedOn];
}

/// Predefined daily rewards for a 7-day cycle
class DailyRewards {
  static const List<DailyReward> week = [
    DailyReward(
      day: 1,
      type: RewardType.coins,
      coins: 50,
      icon: Icons.monetization_on_rounded,
    ),
    DailyReward(
      day: 2,
      type: RewardType.coins,
      coins: 75,
      icon: Icons.monetization_on_rounded,
    ),
    DailyReward(
      day: 3,
      type: RewardType.coins,
      coins: 100,
      icon: Icons.monetization_on_rounded,
    ),
    DailyReward(
      day: 4,
      type: RewardType.powerUp,
      coins: 50,
      powerUpId: 'hint', // 1x Hint power-up
      icon: Icons.lightbulb_rounded,
    ),
    DailyReward(
      day: 5,
      type: RewardType.coins,
      coins: 125,
      icon: Icons.monetization_on_rounded,
    ),
    DailyReward(
      day: 6,
      type: RewardType.coins,
      coins: 150,
      icon: Icons.monetization_on_rounded,
    ),
    DailyReward(
      day: 7,
      type: RewardType.gems,
      coins: 200,
      gems: 5,
      icon: Icons.diamond_rounded,
    ),
  ];

  static DailyReward getRewardForDay(int day) {
    final index = ((day - 1) % 7);
    return week[index];
  }
}
