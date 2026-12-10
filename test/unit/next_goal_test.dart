import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/l10n/generated/app_localizations.dart';
import 'package:pair_quest/presentation/providers/progress_provider.dart';
import 'package:pair_quest/presentation/widgets/dialogs/game_complete_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<int, LevelProgress> _levels(int Function(int level) stars, {int upTo = 20}) => {
      for (var level = 1; level <= upTo; level++)
        level: LevelProgress(level: level, stars: stars(level), timesCompleted: 1),
    };

void main() {
  group('nextGoalLevel', () {
    test('a new player starts on level 1', () {
      expect(const GameProgress().nextGoalLevel, 1);
    });

    test('during the campaign it is the highest unlocked level', () {
      final progress = GameProgress(levels: _levels((_) => 1, upTo: 6), highestUnlockedLevel: 7);
      expect(progress.nextGoalLevel, 7);
    });

    test('after the campaign it is the first level without three stars', () {
      final progress = GameProgress(
        levels: _levels((level) => level == 4 || level == 9 ? 2 : 3),
        highestUnlockedLevel: 20,
      );
      expect(progress.nextGoalLevel, 4);
    });

    test('with every level at three stars it stays on the last level', () {
      final progress = GameProgress(levels: _levels((_) => 3), highestUnlockedLevel: 20);
      expect(progress.nextGoalLevel, 20);
    });

    test('level 20 open but not won is still the campaign', () {
      final progress = GameProgress(levels: _levels((_) => 1, upTo: 19), highestUnlockedLevel: 20);
      expect(progress.nextGoalLevel, 20);
    });
  });

  test('the three-star move limit matches the star calculation', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final notifier = ProgressNotifier();
    for (var pairs = 2; pairs <= 50; pairs++) {
      final limit = ProgressNotifier.threeStarMaxMoves(pairs);
      int stars(int moves) => notifier.calculateStars(
            level: 1,
            score: 0,
            moves: moves,
            pairs: pairs,
            isPerfectGame: false,
          );
      expect(stars(limit), 3, reason: '$pairs pairs, $limit moves');
      expect(stars(limit + 1), lessThan(3), reason: '$pairs pairs, ${limit + 1} moves');
    }
    expect(ProgressNotifier.threeStarMaxMoves(8), 11); // 4x4
    expect(ProgressNotifier.threeStarMaxMoves(50), 70); // 10x10
  });

  group('game complete dialog', () {
    Future<void> show(WidgetTester tester, {required int stars}) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: GameCompleteDialog(
              level: 5,
              stars: stars,
              score: 500,
              moves: 14,
              maxCombo: 1,
              isPerfectGame: false,
              hasNextLevel: true,
              threeStarMoves: 11,
              onMainMenu: () {},
              onPlayAgain: () {},
            ),
          ),
        ),
      ));
    }

    testWidgets('shows the three-star goal below three stars', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      addTearDown(tester.view.reset);
      await show(tester, stars: 2);
      expect(find.text('3 yıldız: en çok 11 hamle'), findsOneWidget);
    });

    testWidgets('hides it once the level has three stars', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      addTearDown(tester.view.reset);
      await show(tester, stars: 3);
      expect(find.textContaining('3 yıldız:'), findsNothing);
    });
  });
}
