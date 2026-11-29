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
}
