import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/game_config.dart';

/// Progress data for a single level
class LevelProgress {
  final int level;
  final int stars;
  final int bestScore;
  final int bestMoves;
  final int bestTime;
  final int timesPlayed;
  final int timesCompleted;

  const LevelProgress({
    required this.level,
    this.stars = 0,
    this.bestScore = 0,
    this.bestMoves = 0,
    this.bestTime = 0,
    this.timesPlayed = 0,
    this.timesCompleted = 0,
  });

  LevelProgress copyWith({
    int? stars,
    int? bestScore,
    int? bestMoves,
    int? bestTime,
    int? timesPlayed,
    int? timesCompleted,
  }) {
    return LevelProgress(
      level: level,
      stars: stars ?? this.stars,
      bestScore: bestScore ?? this.bestScore,
      bestMoves: bestMoves ?? this.bestMoves,
      bestTime: bestTime ?? this.bestTime,
      timesPlayed: timesPlayed ?? this.timesPlayed,
      timesCompleted: timesCompleted ?? this.timesCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'level': level,
        'stars': stars,
        'bestScore': bestScore,
        'bestMoves': bestMoves,
        'bestTime': bestTime,
        'timesPlayed': timesPlayed,
        'timesCompleted': timesCompleted,
      };

  factory LevelProgress.fromJson(Map<String, dynamic> json) => LevelProgress(
        level: json['level'] as int,
        stars: json['stars'] as int? ?? 0,
        bestScore: json['bestScore'] as int? ?? 0,
        bestMoves: json['bestMoves'] as int? ?? 0,
        bestTime: json['bestTime'] as int? ?? 0,
        timesPlayed: json['timesPlayed'] as int? ?? 0,
        timesCompleted: json['timesCompleted'] as int? ?? 0,
      );
}

/// Overall game progress state
class GameProgress {
  final Map<int, LevelProgress> levels;
  final int totalStars;
  final int highestUnlockedLevel;

  const GameProgress({
    this.levels = const {},
    this.totalStars = 0,
    this.highestUnlockedLevel = 1,
  });

  GameProgress copyWith({
    Map<int, LevelProgress>? levels,
    int? totalStars,
    int? highestUnlockedLevel,
  }) {
    return GameProgress(
      levels: levels ?? this.levels,
      totalStars: totalStars ?? this.totalStars,
      highestUnlockedLevel: highestUnlockedLevel ?? this.highestUnlockedLevel,
    );
  }

  LevelProgress? getLevelProgress(int level) => levels[level];

  /// The level Classic and Timed mode start from the home screen. Until the
  /// last level is won it is the highest unlocked level. After that it is
  /// the first level without three stars, so the button keeps giving a goal
  /// instead of opening the 10x10 board every time; with every level at
  /// three stars it stays on the last level.
  int get nextGoalLevel {
    const last = GameConfig.totalLevels;
    final campaignDone = (levels[last]?.stars ?? 0) >= 1;
    if (!campaignDone) return highestUnlockedLevel.clamp(1, last).toInt();
    for (var level = 1; level <= last; level++) {
      if ((levels[level]?.stars ?? 0) < 3) return level;
    }
    return last;
  }

  bool isLevelUnlocked(int level) {
    if (level == 1) return true;
    // Up to the highest unlocked level everything is open. Before 2.3.0,
    // Classic and Timed mode on the home screen started on level 5, which
    // unlocked level 6 but left levels 2-4 locked.
    if (level <= highestUnlockedLevel) return true;
    // A level already completed stays open.
    if ((levels[level]?.stars ?? 0) >= 1) return true;
    // A level is unlocked if the previous level has at least 1 star
    final previousLevel = levels[level - 1];
    return previousLevel != null && previousLevel.stars >= 1;
  }
}

/// Progress notifier for managing game progress
class ProgressNotifier extends StateNotifier<GameProgress> {
  static const _progressKey = 'game_progress';

  ProgressNotifier() : super(const GameProgress()) {
    _ready = _loadProgress();
  }

  /// Completes when the saved progress is loaded. Quick play from the home
  /// screen creates this notifier only when the game ends; writing before
  /// the load finished would save the empty state over the saved levels.
  late final Future<void> _ready;

  /// Completes when the saved progress is loaded.
  Future<void> get ready => _ready;

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final progressJson = prefs.getString(_progressKey);

    if (progressJson != null) {
      try {
        final Map<String, dynamic> data = jsonDecode(progressJson);
        final levelsMap = <int, LevelProgress>{};

        if (data['levels'] != null) {
          final levelsData = data['levels'] as Map<String, dynamic>;
          for (final entry in levelsData.entries) {
            final level = int.parse(entry.key);
            levelsMap[level] = LevelProgress.fromJson(entry.value);
          }
        }

        state = GameProgress(
          levels: levelsMap,
          totalStars: data['totalStars'] as int? ?? 0,
          highestUnlockedLevel: data['highestUnlockedLevel'] as int? ?? 1,
        );
      } catch (e) {
        // If parsing fails, start fresh
        state = const GameProgress();
      }
    }
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();

    final levelsJson = <String, dynamic>{};
    for (final entry in state.levels.entries) {
      levelsJson[entry.key.toString()] = entry.value.toJson();
    }

    final data = {
      'levels': levelsJson,
      'totalStars': state.totalStars,
      'highestUnlockedLevel': state.highestUnlockedLevel,
    };

    await prefs.setString(_progressKey, jsonEncode(data));
  }

  /// The most moves that still give three stars on a board of [pairs]
  /// pairs: 1.4 moves per pair, rounded down. The game-over screen shows it.
  static int threeStarMaxMoves(int pairs) => (pairs * 7) ~/ 5;

  /// Calculate stars based on score, moves, and perfect game status
  int calculateStars({
    required int level,
    required int score,
    required int moves,
    required int pairs,
    required bool isPerfectGame,
  }) {
    // Perfect game = 3 stars
    if (isPerfectGame) return 3;

    // Calculate efficiency (fewer moves = better)
    final minMoves = pairs; // Minimum possible moves = number of pairs
    final maxMoves = pairs * 3; // Maximum reasonable moves
    final moveEfficiency = (maxMoves - moves) / (maxMoves - minMoves);

    // 80%+ efficiency = 3 stars, the same line as threeStarMaxMoves.
    if (moves <= threeStarMaxMoves(pairs)) return 3;
    if (moveEfficiency >= 0.5) return 2; // 50%+ efficiency = 2 stars
    return 1; // Completed = at least 1 star
  }

  /// Update progress after completing a level
  Future<void> completeLevelProgress({
    required int level,
    required int score,
    required int moves,
    required int pairs,
    required int timeSpent,
    required bool isPerfectGame,
  }) async {
    await _ready;
    final currentProgress = state.levels[level] ?? LevelProgress(level: level);
    final newStars = calculateStars(
      level: level,
      score: score,
      moves: moves,
      pairs: pairs,
      isPerfectGame: isPerfectGame,
    );

    // Update level progress (keep best values)
    final updatedProgress = currentProgress.copyWith(
      stars: newStars > currentProgress.stars ? newStars : currentProgress.stars,
      bestScore: score > currentProgress.bestScore ? score : currentProgress.bestScore,
      bestMoves: currentProgress.bestMoves == 0 || moves < currentProgress.bestMoves
          ? moves
          : currentProgress.bestMoves,
      bestTime: currentProgress.bestTime == 0 || timeSpent < currentProgress.bestTime
          ? timeSpent
          : currentProgress.bestTime,
      timesPlayed: currentProgress.timesPlayed + 1,
      timesCompleted: currentProgress.timesCompleted + 1,
    );

    final newLevels = Map<int, LevelProgress>.from(state.levels);
    newLevels[level] = updatedProgress;

    // Calculate total stars
    int totalStars = 0;
    for (final progress in newLevels.values) {
      totalStars += progress.stars;
    }

    // Update highest unlocked level
    int highestUnlocked = state.highestUnlockedLevel;
    if (newStars >= 1 && level >= highestUnlocked && level < 20) {
      highestUnlocked = level + 1;
    }

    state = state.copyWith(
      levels: newLevels,
      totalStars: totalStars,
      highestUnlockedLevel: highestUnlocked,
    );

    await _saveProgress();
  }

  /// Record that a level was played (even if not completed)
  Future<void> recordLevelPlayed(int level) async {
    await _ready;
    final currentProgress = state.levels[level] ?? LevelProgress(level: level);
    final updatedProgress = currentProgress.copyWith(
      timesPlayed: currentProgress.timesPlayed + 1,
    );

    final newLevels = Map<int, LevelProgress>.from(state.levels);
    newLevels[level] = updatedProgress;

    state = state.copyWith(levels: newLevels);
    await _saveProgress();
  }

  /// Reset all progress
  Future<void> resetProgress() async {
    await _ready;
    state = const GameProgress();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_progressKey);
  }
}

/// Progress provider
final progressProvider =
    StateNotifierProvider<ProgressNotifier, GameProgress>((ref) {
  return ProgressNotifier();
});
