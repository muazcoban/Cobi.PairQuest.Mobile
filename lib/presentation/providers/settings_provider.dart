import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/moderation/name_filter.dart';

/// How cards turn over. Android sends "less motion" whenever its animation
/// scale is off, even when the player only turned it off to speed up the
/// phone, so the player can choose here.
enum CardMotion {
  /// Follow the device: flip, or fade when it asks for less motion.
  system,

  /// Always flip.
  flip,

  /// Always fade.
  fade,
}

/// Settings state
class SettingsState {
  final Locale locale;
  final ThemeMode themeMode;
  final bool soundEnabled;
  final bool musicEnabled;
  final bool vibrationEnabled;
  final String cardTheme;
  final String playerName;
  final CardMotion cardMotion;

  const SettingsState({
    this.locale = const Locale('tr'),
    this.themeMode = ThemeMode.system,
    this.soundEnabled = true,
    this.musicEnabled = true,
    this.vibrationEnabled = true,
    this.cardTheme = 'random',
    this.playerName = 'Player',
    this.cardMotion = CardMotion.system,
  });

  SettingsState copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    bool? soundEnabled,
    bool? musicEnabled,
    bool? vibrationEnabled,
    String? cardTheme,
    String? playerName,
    CardMotion? cardMotion,
  }) {
    return SettingsState(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      cardTheme: cardTheme ?? this.cardTheme,
      playerName: playerName ?? this.playerName,
      cardMotion: cardMotion ?? this.cardMotion,
    );
  }
}

/// Settings notifier
class SettingsNotifier extends StateNotifier<SettingsState> {
  static const _localeKey = 'locale';
  static const _themeModeKey = 'themeMode';
  static const _soundKey = 'sound';
  static const _musicKey = 'music';
  static const _vibrationKey = 'vibration';
  static const _cardThemeKey = 'cardTheme';
  static const _playerNameKey = 'playerName';
  static const _lastRandomThemeKey = 'lastRandomTheme';
  static const _cardMotionKey = 'cardMotion';

  SettingsNotifier() : super(const SettingsState()) {
    _loadSettings();
  }

  /// Name for a player who has not chosen one, such as "Oyuncu 4821". It is
  /// shown on the global leaderboard; everyone sharing the plain "Player"
  /// made different people look like one player listed many times.
  static String defaultPlayerName(String languageCode) {
    final word = languageCode == 'tr' ? 'Oyuncu' : 'Player';
    final random = Random();
    // The name filter reads digits as letters (7175 -> "tits"), so a number
    // the filter rejects is drawn again.
    while (true) {
      final name = '$word ${1000 + random.nextInt(9000)}';
      if (NameFilter.isAllowed(name)) return name;
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final localeCode = prefs.getString(_localeKey) ?? 'tr';
    final themeModeIndex = prefs.getInt(_themeModeKey) ?? 0;
    final soundEnabled = prefs.getBool(_soundKey) ?? true;
    final musicEnabled = prefs.getBool(_musicKey) ?? true;
    final vibrationEnabled = prefs.getBool(_vibrationKey) ?? true;
    final cardTheme = prefs.getString(_cardThemeKey) ?? 'random';
    final storedMotion = prefs.getString(_cardMotionKey);
    final cardMotion = CardMotion.values
            .where((m) => m.name == storedMotion)
            .firstOrNull ??
        CardMotion.system;
    var playerName = prefs.getString(_playerNameKey);
    // 'Player' was the shared default before defaultPlayerName.
    if (playerName == null || playerName == 'Player') {
      playerName = defaultPlayerName(localeCode);
      await prefs.setString(_playerNameKey, playerName);
    }

    state = SettingsState(
      locale: Locale(localeCode),
      themeMode: ThemeMode.values[themeModeIndex],
      soundEnabled: soundEnabled,
      musicEnabled: musicEnabled,
      vibrationEnabled: vibrationEnabled,
      cardTheme: cardTheme,
      playerName: playerName,
      cardMotion: cardMotion,
    );
  }

  Future<void> setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
    state = state.copyWith(locale: locale);
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, themeMode.index);
    state = state.copyWith(themeMode: themeMode);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, enabled);
    state = state.copyWith(soundEnabled: enabled);
  }

  Future<void> setMusicEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_musicKey, enabled);
    state = state.copyWith(musicEnabled: enabled);
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_vibrationKey, enabled);
    state = state.copyWith(vibrationEnabled: enabled);
  }

  Future<void> setCardMotion(CardMotion motion) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cardMotionKey, motion.name);
    state = state.copyWith(cardMotion: motion);
  }

  Future<void> setCardTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cardThemeKey, theme);
    state = state.copyWith(cardTheme: theme);
  }

  void toggleLanguage() {
    final newLocale = state.locale.languageCode == 'tr'
        ? const Locale('en')
        : const Locale('tr');
    setLocale(newLocale);
  }

  void toggleSound() {
    setSoundEnabled(!state.soundEnabled);
  }

  void toggleMusic() {
    setMusicEnabled(!state.musicEnabled);
  }

  void toggleVibration() {
    setVibrationEnabled(!state.vibrationEnabled);
  }

  Future<void> setPlayerName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmedName = name.trim();
    final finalName = trimmedName.isEmpty
        ? defaultPlayerName(state.locale.languageCode)
        : trimmedName;
    await prefs.setString(_playerNameKey, finalName);
    state = state.copyWith(playerName: finalName);
  }

  /// Get the last random theme used (for avoiding consecutive same themes)
  Future<String?> getLastRandomTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastRandomThemeKey);
  }

  /// Set the last random theme used
  Future<void> setLastRandomTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastRandomThemeKey, theme);
  }
}

/// Settings provider
final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});

/// Locale provider
final localeProvider = Provider<Locale>((ref) {
  return ref.watch(settingsProvider).locale;
});

/// Theme mode provider
final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(settingsProvider).themeMode;
});
