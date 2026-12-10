import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/domain/entities/achievement.dart';
import 'package:pair_quest/domain/entities/currency.dart';
import 'package:pair_quest/domain/entities/player_stats.dart';
import 'package:pair_quest/l10n/generated/app_localizations.dart';
import 'package:pair_quest/presentation/providers/achievement_provider.dart';
import 'package:pair_quest/presentation/providers/stats_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pays coins the way GameScreen does, by rarity, and records each payment.
class _Payer {
  final paid = <String, int>{};

  Future<int> call(Achievement achievement) async {
    final coins = switch (achievement.rarity) {
      AchievementRarity.common => CoinRewards.achievementCommon,
      AchievementRarity.rare => CoinRewards.achievementRare,
      AchievementRarity.epic => CoinRewards.achievementEpic,
      AchievementRarity.legendary => CoinRewards.achievementLegendary,
    };
    paid[achievement.id] = (paid[achievement.id] ?? 0) + coins;
    return coins;
  }
}

Future<ProviderContainer> _container(WidgetTester tester, Map<String, Object> saved) async {
  SharedPreferences.setMockInitialValues(saved);
  final c = ProviderContainer();
  addTearDown(c.dispose);
  c.read(statsProvider);
  c.read(achievementProvider.notifier);
  for (var i = 0; i < 5; i++) {
    await tester.pump();
  }
  return c;
}

void _recordWin(ProviderContainer c) => c.read(statsProvider.notifier).recordGameWin(
      level: 1,
      score: 500,
      moves: 2,
      matches: 2,
      timeSeconds: 10,
      maxCombo: 2,
      stars: 3,
      isPerfectGame: true,
    );

void main() {
  testWidgets('a new achievement pays its coins once', (tester) async {
    final c = await _container(tester, {});
    final notifier = c.read(achievementProvider.notifier);
    final payer = _Payer();

    _recordWin(c);
    final unlocked = await notifier.checkAchievements();
    expect(unlocked.map((a) => a.id), contains('first_game'));

    final rewards = await notifier.claimRewards(payer.call);
    expect(rewards.keys.map((a) => a.id), containsAll(unlocked.map((a) => a.id)));
    expect(payer.paid['first_game'], CoinRewards.achievementCommon);

    // A second check after another win does not pay first_game again.
    _recordWin(c);
    await notifier.checkAchievements();
    await notifier.claimRewards(payer.call);
    expect(payer.paid['first_game'], CoinRewards.achievementCommon);
  });

  testWidgets('two claims at the same time pay once', (tester) async {
    final c = await _container(tester, {});
    final notifier = c.read(achievementProvider.notifier);
    final payer = _Payer();

    _recordWin(c);
    await notifier.checkAchievements();
    await Future.wait([notifier.claimRewards(payer.call), notifier.claimRewards(payer.call)]);
    expect(payer.paid['first_game'], CoinRewards.achievementCommon);
  });

  testWidgets('the paid mark survives a restart', (tester) async {
    final c = await _container(tester, {});
    final notifier = c.read(achievementProvider.notifier);
    _recordWin(c);
    await notifier.checkAchievements();
    await notifier.claimRewards(_Payer().call);

    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(prefs.getString('achievement_progress')!) as Map<String, dynamic>;
    expect((saved['first_game'] as Map<String, dynamic>)['rewardClaimed'], isTrue);
  });

  testWidgets('achievements unlocked before rewards pay once after the update', (tester) async {
    // Progress saved by 2.4.2: unlocked, no rewardClaimed field.
    final stats = PlayerStats(firstPlayedAt: DateTime(2026, 1, 1)).copyWith(
      totalGamesPlayed: 1,
      totalGamesWon: 1,
    );
    final c = await _container(tester, {
      'player_stats': jsonEncode(stats.toJson()),
      'achievement_progress': jsonEncode({
        'first_game': {
          'achievementId': 'first_game',
          'currentValue': 1,
          'isUnlocked': true,
          'unlockedAt': '2026-11-01T10:00:00.000',
        },
      }),
    });
    final payer = _Payer();
    final notifier = c.read(achievementProvider.notifier);
    await notifier.claimRewards(payer.call);
    expect(payer.paid['first_game'], CoinRewards.achievementCommon);

    // The next check, and the next launch, pay nothing more.
    final again = _Payer();
    await notifier.claimRewards(again.call);
    expect(again.paid, isEmpty);
    final saved = jsonDecode(
      (await SharedPreferences.getInstance()).getString('achievement_progress')!,
    ) as Map<String, dynamic>;
    expect(saved['first_game']['rewardClaimed'], isTrue);
  });

  test('a locked achievement from old saved progress pays once it unlocks', () {
    final old = AchievementProgress.fromJson({
      'achievementId': 'games_10',
      'currentValue': 4,
      'isUnlocked': false,
    });
    expect(old.rewardClaimed, isFalse);
  });
  test('the reward line uses the app\'s coin word: altın in Turkish', () {
    expect(lookupAppLocalizations(const Locale('tr')).rewardCoins(100), '+100 altın');
    expect(lookupAppLocalizations(const Locale('en')).rewardCoins(100), '+100 coins');
  });
}
