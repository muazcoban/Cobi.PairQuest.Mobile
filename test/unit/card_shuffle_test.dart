import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/core/constants/game_config.dart';
import 'package:pair_quest/core/utils/card_shuffle.dart';
import 'package:pair_quest/domain/entities/game.dart';

void main() {
  group('CardShuffle', () {
    test('generateCards returns correct number of pairs', () {
      const pairs = 8;
      final cards = CardShuffle.generateCards(
        pairs: pairs,
        theme: 'animals',
      );

      expect(cards.length, pairs * 2);
    });

    test('generateCards creates matching pairs', () {
      final cards = CardShuffle.generateCards(
        pairs: 4,
        theme: 'animals',
      );

      // Count pairs by pairId
      final pairCounts = <String, int>{};
      for (final card in cards) {
        pairCounts[card.pairId] = (pairCounts[card.pairId] ?? 0) + 1;
      }

      // Each pair should appear exactly twice
      for (final count in pairCounts.values) {
        expect(count, 2);
      }
    });

    test('generateCards uses theme images', () {
      final cards = CardShuffle.generateCards(
        pairs: 4,
        theme: 'animals',
      );

      final animalImages = CardShuffle.themeImages['animals']!;
      for (final card in cards) {
        expect(animalImages.contains(card.imageAsset), true);
      }
    });

    test('all themes have enough unique images for the largest level', () {
      final maxPairs = GameConfig.levels
          .map((l) => GridSize(rows: l.rows, cols: l.cols).pairs)
          .reduce((a, b) => a > b ? a : b);

      for (final theme in CardShuffle.themeImages.keys) {
        final images = CardShuffle.themeImages[theme]!;
        expect(images.toSet().length, images.length,
            reason: 'Theme $theme has duplicate images');
        expect(CardShuffle.maxPairs(theme) >= maxPairs, true,
            reason: 'Theme $theme holds ${CardShuffle.maxPairs(theme)} pairs, '
                'level grids need up to $maxPairs pairs');
      }
    });

    test('no theme uses an emoji newer than Emoji 5.0', () {
      // Android 8 and iOS 11 draw Emoji 5.0; newer emoji are empty boxes on
      // older phones. These ranges hold the emoji added in Emoji 11.0-15.1.
      const newer = [
        [0x265F, 0x265F], // chess pawn (11)
        [0x267E, 0x267E], // infinity (11)
        [0x1F6D5, 0x1F6DF], // hindu temple, hut, elevator... (12-15)
        [0x1F6F9, 0x1F6FF], // skateboard, pickup truck, roller skate... (11-13)
        [0x1F7E0, 0x1F7FF], // coloured circles and squares (12-14)
        [0x1F900, 0x1F90F], // pinched fingers, white heart... (12-13)
        [0x1F93F, 0x1F93F], // diving mask (12)
        [0x1F94D, 0x1F94F], // lacrosse, softball, flying disc (11)
        [0x1F96C, 0x1F97F], // leafy green, mango, bagel, yawning face... (11-14)
        [0x1F998, 0x1F9BF], // kangaroo, llama, parrot, sloth... (11-13)
        [0x1F9C1, 0x1F9CF], // cupcake, salt, beverage box... (11-14)
        [0x1F9E7, 0x1F9FF], // red envelope, compass, teddy bear, magnet... (11)
        [0x1FA00, 0x1FAFF], // yo-yo, kite, blueberries, coral, lotus... (12-15)
      ];
      for (final entry in CardShuffle.themeImages.entries) {
        for (final image in entry.value) {
          expect(image.runes.contains(0x200D), false,
              reason: '$image in ${entry.key} is a ZWJ sequence (Emoji 13+)');
          for (final rune in image.runes) {
            final isNewer = newer.any((r) => rune >= r[0] && rune <= r[1]);
            expect(isNewer, false,
                reason: '$image in ${entry.key} needs a newer emoji font '
                    '(U+${rune.toRadixString(16).toUpperCase()})');
          }
        }
      }
    });

    test('look-alike groups belong to their theme and do not overlap', () {
      for (final entry in CardShuffle.lookAlikes.entries) {
        final images = CardShuffle.themeImages[entry.key]!;
        final seen = <String>{};
        for (final group in entry.value) {
          expect(group.length, greaterThan(1));
          for (final image in group) {
            expect(images.contains(image), true,
                reason: '$image is not in theme ${entry.key}');
            expect(seen.add(image), true,
                reason: '$image is in two groups of ${entry.key}');
          }
        }
      }
    });

    test('a board never shows two flags of the same look-alike group', () {
      final groups = CardShuffle.lookAlikes['flags']!;
      final largest = CardShuffle.maxPairs('flags');
      for (var seed = 0; seed < 300; seed++) {
        final count = [4, 18, 32, 50, largest][seed % 5];
        final picked = CardShuffle.pickImages('flags', count, random: Random(seed));
        expect(picked.length, count);
        expect(picked.toSet().length, count);
        for (final group in groups) {
          final onBoard = picked.where(group.contains).length;
          expect(onBoard, lessThanOrEqualTo(1),
              reason: 'Seed $seed put ${picked.where(group.contains)} on one board');
        }
      }
    });

    test('asking for more pairs than a theme holds fails clearly', () {
      expect(
        () => CardShuffle.pickImages('flags', CardShuffle.maxPairs('flags') + 1),
        throwsArgumentError,
      );
    });

    test('every level can be generated with every theme', () {
      for (final level in GameConfig.levels) {
        final pairs = GridSize(rows: level.rows, cols: level.cols).pairs;
        for (final theme in CardShuffle.themeImages.keys) {
          final cards = CardShuffle.generateCards(pairs: pairs, theme: theme);
          expect(cards.length, pairs * 2,
              reason: 'Level ${level.level}, theme $theme');
        }
      }
    });

    test('different themes have different images', () {
      final animals = CardShuffle.themeImages['animals']!;
      final fruits = CardShuffle.themeImages['fruits']!;

      // First few images should be different between themes
      expect(animals.first != fruits.first, true);
    });
  });
}
