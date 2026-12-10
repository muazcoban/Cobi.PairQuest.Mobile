import 'dart:math';
import 'package:uuid/uuid.dart';
import '../../domain/entities/card.dart';

/// Utility class for shuffling and generating cards
class CardShuffle {
  static const _uuid = Uuid();
  static final _random = Random();

  /// List of available theme keys (excluding 'random')
  static List<String> get availableThemes => themeImages.keys.toList();

  /// Get a random theme, excluding the specified theme
  /// This ensures the same theme doesn't appear consecutively
  static String getRandomTheme({String? excludeTheme}) {
    final themes = availableThemes;
    if (excludeTheme != null && themes.length > 1) {
      themes.remove(excludeTheme);
    }
    return themes[_random.nextInt(themes.length)];
  }

  /// Available images for each theme.
  /// Every theme needs at least as many unique images as the largest level
  /// has pairs (level 20: 10x10 = 50 pairs), otherwise that level cannot start;
  /// a [lookAlikes] group counts as one image ([maxPairs]).
  ///
  /// Only emoji from Emoji 5.0 (2017) or older: Android 8 and iOS 11 draw
  /// them. Newer ones (🫐 🪴 🪸 🦘 🧁 ...) are empty boxes on older phones, so
  /// two different cards looked the same there.
  static const Map<String, List<String>> themeImages = {
    'animals': [
      '🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼',
      '🐨', '🐯', '🦁', '🐮', '🐷', '🐸', '🐵', '🐔',
      '🐧', '🐦', '🐤', '🦆', '🦅', '🦉', '🦇', '🐺',
      '🐗', '🐴', '🦄', '🐝', '🐛', '🦋', '🐌', '🐞',
      '🐢', '🐍', '🦎', '🐙', '🐠', '🐬', '🐳', '🦈',
      '🐊', '🐘', '🦒', '🦓', '🦏', '🐪', '🦍', '🦔',
      '🦌', '🐑', '🦕', '🦖',
    ],
    'fruits': [
      '🍎', '🍐', '🍊', '🍋', '🍌', '🍉', '🍇', '🍓',
      '🍡', '🍈', '🍒', '🍑', '🍙', '🍍', '🥥', '🥝',
      '🍅', '🍆', '🥑', '🥦', '🥗', '🥒', '🌶️', '🍿',
      '🌽', '🥕', '🥚', '🍵', '🥔', '🍠', '🥐', '🍞',
      '🥜', '🌰', '🍄', '🥧', '🍯', '🥛', '🥤', '🍰',
      '🍦', '🍨', '🍮', '🍬', '🍭', '🥖', '🥨', '🍪',
      '🍩', '🍫', '🧀', '🥞',
    ],
    'flags': [
      '🇹🇷', '🇺🇸', '🇬🇧', '🇩🇪', '🇫🇷', '🇮🇹', '🇪🇸', '🇯🇵',
      '🇰🇷', '🇨🇳', '🇧🇷', '🇷🇺', '🇮🇳', '🇦🇺', '🇨🇦', '🇲🇽',
      '🇳🇱', '🇧🇪', '🇸🇪', '🇳🇴', '🇩🇰', '🇫🇮', '🇵🇱', '🇺🇦',
      '🇬🇷', '🇵🇹', '🇦🇷', '🇨🇭', '🇦🇹', '🇮🇪', '🇳🇿', '🇿🇦',
      '🇪🇬', '🇸🇦', '🇰🇿', '🇦🇿', '🇬🇪', '🇨🇿', '🇸🇨', '🇧🇹',
      '🇯🇲', '🇧🇩', '🇨🇴', '🇬🇭', '🇳🇬', '🇰🇪', '🇳🇵', '🇧🇼',
      '🇹🇭', '🇲🇳', '🇧🇧', '🇦🇪', '🇧🇦', '🇲🇰', '🇹🇹', '🇸🇴',
      '🇱🇰', '🇬🇾', '🇦🇱', '🇺🇬', '🇻🇦', '🇰🇮', '🇦🇬', '🇹🇲',
      '🇱🇨',
    ],
    'sports': [
      '⚽', '🏀', '🏈', '⚾', '🏃', '🎾', '🏐', '🏉',
      '🤹', '🎱', '🎲', '🏓', '🏸', '🏒', '🏑', '⛹️',
      '🏏', '🏟️', '🥅', '⛳', '🧘', '🏹', '🎣', '🤽',
      '🥊', '🥋', '🎿', '⛷️', '🏂', '⛵', '🏋️', '🤸',
      '🏆', '🥇', '🏎️', '🛷', '⛸️', '🥌', '🏊', '🏄',
      '🚴', '🏇', '🤺', '🤾', '🎽', '🧗', '🏌️', '🤼',
      '🛶', '🎳', '🎯', '🏁',
    ],
    'nature': [
      '🌸', '🌹', '🌺', '🌻', '🌼', '🌷', '⛄', '🌱',
      '🌧️', '🌲', '🌳', '🌴', '🌵', '🌾', '🌿', '☘️',
      '🍀', '🍁', '🍂', '🍃', '🐌', '🌕', '🍄', '🌰',
      '🦀', '🐠', '🦐', '🦑', '🐢', '🐚', '🌅', '🏜️',
      '💐', '🏝️', '🌍', '🌙', '⭐', '☀️', '🌈', '⛅',
      '❄️', '🔥', '💧', '🌊', '⚡', '🌋', '🏔️', '🌪️',
      '☔', '☄️', '🐡', '🐙',
    ],
    'travel': [
      '🚗', '🚕', '🚙', '🚌', '🚎', '🏎️', '🚓', '🚑',
      '🚒', '🚐', '⛲', '🚚', '🚛', '🚜', '🛵', '🏍️',
      '🚲', '🛴', '✈️', '🚀', '🛸', '🚁', '⛵', '🚢',
      '🚂', '🚆', '🚇', '🚊', '🚉', '🚝', '🚞', '🚋',
      '🚤', '🚡', '🚟', '🎈', '🗺️', '🏰', '🗼', '🗽',
      '🎡', '🎢', '🎠', '⛽', '🚦', '🚧', '⚓', '🗿',
      '🏖️', '⛺', '🎒', '🛎️',
    ],
    'food': [
      '🍕', '🍔', '🍟', '🌭', '🥪', '🌮', '🌯', '🥐',
      '🥙', '🥢', '🥚', '🍳', '🥘', '🍲', '🥛', '🥣',
      '🥗', '🍿', '🍦', '🍭', '🥫', '🍱', '🍘', '🍙',
      '🍚', '🍛', '🍜', '🍝', '🍠', '🍢', '🍣', '🍤',
      '🍥', '🥟', '🥠', '🥡', '🍖', '🥩', '🥓', '🧀',
      '🥞', '🍞', '🥖', '🥨', '🍡', '🎂', '🍩', '🍪',
      '☕', '🍫', '🥤', '🍯',
    ],
    'objects': [
      '⌚', '📱', '💻', '⌨️', '🖥️', '🖨️', '🖱️', '💾',
      '💿', '📀', '📷', '📸', '📹', '🎥', '📽️', '🎞️',
      '📞', '☎️', '📺', '📻', '🎙️', '🎚️', '🎛️', '🔍',
      '⏱️', '⏲️', '⏰', '🕰️', '💡', '🔦', '🏮', '🎸',
      '🔑', '🔒', '🔔', '📦', '✏️', '📎', '✂️', '📌',
      '📚', '🎁', '✉️', '🔨', '🔧', '🔬', '🔋', '🔌',
      '🔭', '☂️', '🎒', '👓',
    ],
  };

  /// Images that differ mostly by colour. One board never shows two images
  /// of the same group, so a colour-blind player can tell every pair apart.
  static const Map<String, List<List<String>>> lookAlikes = {
    'flags': [
      ['🇫🇷', '🇮🇹', '🇮🇪', '🇲🇽', '🇳🇬'], // vertical tricolours
      ['🇳🇱', '🇷🇺', '🇹🇭'], // red, white and blue stripes
      ['🇧🇪', '🇩🇪'], // black, yellow and red
      ['🇸🇪', '🇳🇴', '🇩🇰', '🇫🇮'], // Nordic crosses
      ['🇯🇵', '🇧🇩'], // a disc on a plain field
      ['🇦🇺', '🇳🇿'], // blue ensign with stars
    ],
    'objects': [
      ['💿', '📀'], // CD and DVD
    ],
  };

  static String _themeKey(String theme) =>
      themeImages.containsKey(theme) ? theme : 'animals';

  /// The most pairs one board of [theme] can hold: every image counts once,
  /// and every [lookAlikes] group counts as one image.
  static int maxPairs(String theme) {
    final key = _themeKey(theme);
    var pairs = themeImages[key]!.length;
    for (final group in lookAlikes[key] ?? const <List<String>>[]) {
      pairs -= group.length - 1;
    }
    return pairs;
  }

  /// Picks [count] different images of [theme] for one board, at most one
  /// from each [lookAlikes] group. Online games use it too.
  static List<String> pickImages(String theme, int count, {Random? random}) {
    final key = _themeKey(theme);
    final groups = lookAlikes[key] ?? const <List<String>>[];
    final groupOf = <String, int>{
      for (var i = 0; i < groups.length; i++)
        for (final image in groups[i]) image: i,
    };

    final shuffled = List<String>.from(themeImages[key]!);
    _fisherYatesShuffle(shuffled, random ?? _random);

    final usedGroups = <int>{};
    final picked = <String>[];
    for (final image in shuffled) {
      if (picked.length == count) break;
      final group = groupOf[image];
      if (group != null && !usedGroups.add(group)) continue;
      picked.add(image);
    }
    if (picked.length < count) {
      throw ArgumentError(
        'Requested $count pairs but theme $key holds only ${maxPairs(key)}',
      );
    }
    return picked;
  }

  /// Generates a shuffled list of cards for the game
  ///
  /// [pairs] - Number of pairs to generate
  /// [theme] - Theme name to get images from
  static List<GameCard> generateCards({
    required int pairs,
    String theme = 'animals',
  }) {
    // Take random images for the required number of pairs
    final selectedImages = pickImages(theme, pairs);

    final cards = <GameCard>[];

    // Create two cards for each image (pair)
    for (int i = 0; i < pairs; i++) {
      final pairId = _uuid.v4();
      final image = selectedImages[i];

      // First card of the pair
      cards.add(GameCard(
        id: _uuid.v4(),
        pairId: pairId,
        imageAsset: image,
        position: -1, // Will be set after shuffle
        theme: theme,
      ));

      // Second card of the pair
      cards.add(GameCard(
        id: _uuid.v4(),
        pairId: pairId,
        imageAsset: image,
        position: -1,
        theme: theme,
      ));
    }

    // Shuffle using Fisher-Yates algorithm
    _fisherYatesShuffle(cards);

    // Assign positions after shuffle
    for (int i = 0; i < cards.length; i++) {
      cards[i] = cards[i].copyWith(position: i);
    }

    return cards;
  }

  /// Fisher-Yates shuffle algorithm for unbiased shuffling
  static void _fisherYatesShuffle<T>(List<T> list, [Random? random]) {
    final rng = random ?? _random;
    for (int i = list.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final temp = list[i];
      list[i] = list[j];
      list[j] = temp;
    }
  }
}
