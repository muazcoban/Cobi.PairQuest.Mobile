import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/domain/entities/currency.dart';

void main() {
  int win({
    int level = 1,
    int stars = 3,
    bool isPerfect = true,
    int maxCombo = 2,
    bool wonBefore = false,
    int previousStars = 0,
  }) =>
      CoinRewards.forLevelWin(
        level: level,
        stars: stars,
        isPerfect: isPerfect,
        maxCombo: maxCombo,
        wonBefore: wonBefore,
        previousStars: previousStars,
      );

  test('the first perfect win of level 1 pays in full', () {
    // 15 base + 20 three stars + 50 perfect + 2 combo
    expect(win(), 87);
  });

  test('replaying a level already won with three stars pays a fifth', () {
    expect(win(wonBefore: true, previousStars: 3), 17);
  });

  test('reaching three stars for the first time on a replay pays the bonuses', () {
    expect(win(wonBefore: true, previousStars: 2), 17 + 20 + 50);
  });

  test('a replay never pays nothing', () {
    expect(win(level: 1, stars: 1, isPerfect: false, maxCombo: 0, wonBefore: true, previousStars: 1),
        greaterThanOrEqualTo(1));
  });
  group('timed loss', () {
    int loss({int level = 20, int matches = 49, bool wonBefore = false}) =>
        CoinRewards.forTimedLoss(level: level, matches: matches, wonBefore: wonBefore);

    test('no pairs found pays nothing', () {
      expect(loss(matches: 0), 0);
    });

    test('a few pairs pay five coins each', () {
      // Level 20 caps at 55; two pairs stay under it.
      expect(loss(matches: 2), 10);
    });

    test('never pays more than half of the level base win reward', () {
      // Level 20 base win is 10 + 20 * 5 = 110; 49 pairs used to pay 245.
      expect(loss(), 55);
      expect(loss(level: 1, matches: 2), 7); // base 15 -> cap 7
    });

    test('a level already won pays the repeat share of the loss', () {
      expect(loss(wonBefore: true), 11); // 55 * 0.2
      expect(loss(level: 1, matches: 1, wonBefore: true), 1);
    });

    test('losing never pays more than winning the same level', () {
      for (var level = 1; level <= 20; level++) {
        final pairs = level * 5; // more than any board has
        for (final wonBefore in [false, true]) {
          final lost = loss(level: level, matches: pairs, wonBefore: wonBefore);
          final won = win(
            level: level,
            stars: 1,
            isPerfect: false,
            maxCombo: 0,
            wonBefore: wonBefore,
            previousStars: 1,
          );
          expect(lost, lessThan(won), reason: 'level $level, wonBefore $wonBefore');
        }
      }
    });
  });
}
