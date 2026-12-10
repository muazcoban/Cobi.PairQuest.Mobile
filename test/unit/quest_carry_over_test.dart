import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/domain/entities/daily_quest.dart';
import 'package:pair_quest/presentation/providers/daily_quest_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved quests of [date]: the first is finished and untaken, the second
/// finished and taken, the third open.
Map<String, Object> _savedDay(DateTime date) {
  final quests = [QuestTemplates.easy[0], QuestTemplates.medium[0], QuestTemplates.hard[0]];
  return {
    'daily_quests': jsonEncode({
      'date': date.toIso8601String(),
      'quests': [
        for (final q in quests)
          {'id': q.id, 'type': q.type.index, 'targetValue': q.targetValue, 'rewardPoints': q.rewardPoints},
      ],
      'progress': {
        quests[0].id: QuestProgress(questId: quests[0].id, currentValue: 9, isCompleted: true).toJson(),
        quests[1].id: QuestProgress(
          questId: quests[1].id,
          currentValue: 9,
          isCompleted: true,
          isRewardClaimed: true,
        ).toJson(),
        quests[2].id: QuestProgress(questId: quests[2].id, currentValue: 0).toJson(),
      },
      'todayGamesPlayed': 3,
    }),
  };
}

Future<void> _loaded(DailyQuestNotifier notifier) async {
  // recordGameResult waits for the load; a loss with no matches changes
  // no reward.
  await notifier.recordGameResult(won: false, matches: 0, maxCombo: 0, isPerfect: false, starsEarned: 0);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("yesterday's finished, untaken quest pays when the new day starts", () async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    SharedPreferences.setMockInitialValues(_savedDay(yesterday));
    final paid = <String>[];
    final notifier = DailyQuestNotifier(payReward: (quest) async => paid.add(quest.id));

    await _loaded(notifier);

    expect(paid, [QuestTemplates.easy[0].id]);
    expect(notifier.state.needsRefresh, isFalse);
    expect(notifier.state.quests, hasLength(3));
    // Today starts from zero. Only the game _loaded records counts, and it
    // may finish a "play 1 game" quest drawn at random, so the claimable
    // count is not always 0; yesterday's 9 must not show up anywhere.
    for (final quest in notifier.state.quests) {
      expect(notifier.state.progress[quest.id]?.currentValue ?? 0, lessThanOrEqualTo(1),
          reason: quest.id);
    }
  });

  test("today's saved quests pay nothing by themselves", () async {
    SharedPreferences.setMockInitialValues(_savedDay(DateTime.now()));
    final paid = <String>[];
    final notifier = DailyQuestNotifier(payReward: (quest) async => paid.add(quest.id));

    await _loaded(notifier);

    expect(paid, isEmpty);
    expect(notifier.state.claimableCount, 1);
  });

  test('an earlier day counts no claimable quests on the home badge', () {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final quest = QuestTemplates.easy[0];
    final data = DailyQuestsData(
      date: yesterday,
      quests: [quest],
      progress: {quest.id: QuestProgress(questId: quest.id, isCompleted: true)},
    );
    expect(data.claimableCount, 0);
  });

  test('a carried-over reward pays once even if the screen refreshes too', () async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    SharedPreferences.setMockInitialValues(_savedDay(yesterday));
    final paid = <String>[];
    final notifier = DailyQuestNotifier(payReward: (quest) async => paid.add(quest.id));

    await _loaded(notifier);
    notifier.checkAndRefresh();
    await Future<void>.delayed(Duration.zero);

    expect(paid, [QuestTemplates.easy[0].id]);
  });
}
