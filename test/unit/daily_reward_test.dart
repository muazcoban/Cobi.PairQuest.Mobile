import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/domain/entities/daily_reward.dart';

void main() {
  DailyRewardProgress claimedOn(Duration offset) => DailyRewardProgress(
        currentStreak: 1,
        lastClaimedAt: DateTime.now().add(offset),
        totalClaimed: 1,
      );

  group('DailyRewardProgress.canClaimToday', () {
    test('a first reward can be claimed', () {
      expect(const DailyRewardProgress().canClaimToday, isTrue);
    });

    test('a reward claimed yesterday allows a new one', () {
      expect(claimedOn(const Duration(days: -1)).canClaimToday, isTrue);
    });

    test('a reward claimed today does not', () {
      expect(claimedOn(Duration.zero).canClaimToday, isFalse);
    });

    test('a reward claimed on a later date (clock set back) does not', () {
      expect(claimedOn(const Duration(days: 1)).canClaimToday, isFalse);
      expect(claimedOn(const Duration(days: 30)).canClaimToday, isFalse);
    });
  });

  group('DailyRewardProgress.displayStreak', () {
    test('a new player sees day 1, not day 0', () {
      expect(const DailyRewardProgress().displayStreak, 1);
    });

    test("yesterday's claim continues the streak", () {
      expect(claimedOn(const Duration(days: -1)).displayStreak, 2);
    });

    test('after a missed day the streak starts again at 1', () {
      expect(claimedOn(const Duration(days: -3)).displayStreak, 1);
    });

    test("after today's claim it shows the streak reached", () {
      expect(claimedOn(Duration.zero).displayStreak, 1);
    });
  });
  group('one missed day a week', () {
    DateTime daysAgo(int days) {
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day - days, 12);
    }

    DailyRewardProgress lastClaim(int daysAgoValue, {int streak = 4, DateTime? graceUsedOn}) =>
        DailyRewardProgress(
          currentStreak: streak,
          lastClaimedAt: daysAgo(daysAgoValue),
          totalClaimed: 100,
          graceUsedOn: graceUsedOn,
        );

    test('one missed day keeps the streak', () {
      final progress = lastClaim(2);
      expect(progress.isStreakValid, isTrue);
      expect(progress.usesGraceToday, isTrue);
      expect(progress.displayStreak, 5);
    });

    test('two missed days in a row start again at day 1', () {
      final progress = lastClaim(3);
      expect(progress.isStreakValid, isFalse);
      expect(progress.usesGraceToday, isFalse);
      expect(progress.displayStreak, 1);
    });

    test('claiming yesterday does not use the grace', () {
      expect(lastClaim(1).usesGraceToday, isFalse);
    });

    test('a claim that uses the grace remembers the missed day', () {
      final claimed = lastClaim(2).claimed(now: DateTime.now(), streak: 5, coins: 50);
      final missed = daysAgo(1);
      expect(claimed.graceUsedOn, DateTime.utc(missed.year, missed.month, missed.day));
      expect(claimed.currentStreak, 5);
      expect(claimed.totalClaimed, 150);
    });

    test('a second missed day within the week resets the streak', () {
      // The grace covered a day four days before the one missed now.
      final progress = lastClaim(2, graceUsedOn: daysAgo(5));
      expect(progress.isStreakValid, isFalse);
      expect(progress.displayStreak, 1);
    });

    test('a week after the last grace a missed day is forgiven again', () {
      final progress = lastClaim(2, graceUsedOn: daysAgo(8));
      expect(progress.isStreakValid, isTrue);
      expect(progress.displayStreak, 5);
    });

    test('the grace day survives saving and loading', () {
      final progress = lastClaim(1, graceUsedOn: DateTime.utc(2026, 12, 1));
      final loaded = DailyRewardProgress.fromJson(progress.toJson());
      expect(loaded.graceUsedOn, DateTime.utc(2026, 12, 1));
      expect(loaded, progress);
    });

    test('progress saved before 2.4.3 loads without a grace day', () {
      final loaded = DailyRewardProgress.fromJson({
        'currentStreak': 3,
        'lastClaimedAt': daysAgo(2).toIso8601String(),
        'totalClaimed': 90,
      });
      expect(loaded.graceUsedOn, isNull);
      expect(loaded.isStreakValid, isTrue);
    });
  });
}
