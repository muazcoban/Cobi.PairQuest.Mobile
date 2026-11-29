import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/game_config.dart';
import '../../../domain/entities/local_seating.dart';
import '../../../domain/entities/player.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../providers/game_provider.dart';
import '../../providers/settings_provider.dart';
import '../game/game_screen.dart';

/// Multiplayer lobby screen for setting up local multiplayer games
class MultiplayerLobbyScreen extends ConsumerStatefulWidget {
  const MultiplayerLobbyScreen({super.key});

  @override
  ConsumerState<MultiplayerLobbyScreen> createState() =>
      _MultiplayerLobbyScreenState();
}

class _MultiplayerLobbyScreenState
    extends ConsumerState<MultiplayerLobbyScreen> {
  int _playerCount = 2;
  int _selectedLevel = 5;

  /// Two players sit face to face unless they choose to pass the phone.
  LocalSeating _seating = LocalSeating.tabletop;
  final List<TextEditingController> _nameControllers = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The default names need the app language, which initState cannot read.
    if (_nameControllers.isEmpty) {
      for (int i = 0; i < 4; i++) {
        _nameControllers.add(TextEditingController(text: _defaultName(i)));
      }
    }
  }

  /// "Oyuncu 1" in Turkish, "Player 1" in English.
  String _defaultName(int index) =>
      '${AppLocalizations.of(context)!.player} ${index + 1}';

  @override
  void dispose() {
    for (final controller in _nameControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _startGame() {
    final playerNames = [
      for (int i = 0; i < _playerCount; i++)
        _nameControllers[i].text.trim().isEmpty
            ? _defaultName(i)
            : _nameControllers[i].text.trim(),
    ];

    final cardTheme = ref.read(settingsProvider).cardTheme;

    ref.read(gameProvider.notifier).startMultiplayerGame(
          level: _selectedLevel,
          playerNames: playerNames,
          theme: cardTheme,
          seating: _playerCount == 2 ? _seating : LocalSeating.passAndPlay,
        );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => GameScreen(
          level: _selectedLevel,
          mode: 'multiplayer',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(
        title: Text(l10n.localMultiplayer),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Player count selector
            _buildSectionTitle(l10n.playerCount),
            const SizedBox(height: 12),
            _buildPlayerCountSelector(),
            const SizedBox(height: 32),

            // Seating: face to face or pass the phone
            _buildSectionTitle(l10n.tabletopSeatingTitle),
            const SizedBox(height: 12),
            _buildSeatingSelector(l10n),
            const SizedBox(height: 32),

            // Player names
            _buildSectionTitle(l10n.players),
            const SizedBox(height: 12),
            _buildPlayerNameFields(),
            const SizedBox(height: 32),

            // Level selector
            _buildSectionTitle(l10n.selectLevel),
            const SizedBox(height: 12),
            _buildLevelSelector(),
            const SizedBox(height: 48),

            // Start button
            _buildStartButton(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary(context),
      ),
    );
  }

  Widget _buildPlayerCountSelector() {
    return Row(
      children: [2, 3, 4].map((count) {
        final isSelected = _playerCount == count;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => setState(() => _playerCount = count),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.cardBackground(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.cardBorder(context),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.people,
                      color: isSelected ? Colors.white : AppColors.textSecondary(context),
                      size: 28,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : AppColors.textPrimary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Two players choose how to sit. 3 and 4 players always pass the phone:
  /// a phone has only two edges to sit at.
  Widget _buildSeatingSelector(AppLocalizations l10n) {
    if (_playerCount != 2) {
      return Text(
        l10n.tabletopSeatingGroupNote,
        style: TextStyle(fontSize: 14, color: AppColors.textSecondary(context)),
      );
    }

    return Column(
      children: [
        _buildSeatingOption(
          seating: LocalSeating.tabletop,
          icon: Icons.table_restaurant_rounded,
          title: l10n.tabletopSeatingFaceToFace,
          hint: l10n.tabletopSeatingFaceToFaceHint,
        ),
        const SizedBox(height: 12),
        _buildSeatingOption(
          seating: LocalSeating.passAndPlay,
          icon: Icons.swap_horiz_rounded,
          title: l10n.tabletopSeatingPass,
          hint: l10n.tabletopSeatingPassHint,
        ),
      ],
    );
  }

  Widget _buildSeatingOption({
    required LocalSeating seating,
    required IconData icon,
    required String title,
    required String hint,
  }) {
    final isSelected = _seating == seating;

    // One VoiceOver element per option: both texts, "selected" and "button".
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: GestureDetector(
          onTap: () => setState(() => _seating = seating),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : AppColors.cardBackground(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.cardBorder(context),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 28,
                  color: isSelected
                      ? AppColors.primaryText(context)
                      : AppColors.textSecondary(context),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hint,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 8),
                  Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.primaryText(context),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerNameFields() {
    return Column(
      children: List.generate(_playerCount, (index) {
        final color = Player.colors[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              // Player color indicator
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Name input
              Expanded(
                child: TextField(
                  controller: _nameControllers[index],
                  decoration: InputDecoration(
                    hintText: _defaultName(index),
                    filled: true,
                    fillColor: AppColors.cardBackground(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: color.withOpacity(0.5),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: color.withOpacity(0.3),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: color,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildLevelSelector() {
    // Show levels 3-7 (reasonable for multiplayer)
    final availableLevels = GameConfig.levels.where((l) => l.level >= 3 && l.level <= 7).toList();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: availableLevels.map((level) {
        final isSelected = _selectedLevel == level.level;
        return GestureDetector(
          onTap: () => setState(() => _selectedLevel = level.level),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.cardBackground(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.cardBorder(context),
              ),
            ),
            child: Column(
              children: [
                Text(
                  '${level.rows}x${level.cols}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : AppColors.textPrimary(context),
                  ),
                ),
                Text(
                  AppLocalizations.of(context)!.pairsCount(level.rows * level.cols ~/ 2),
                  style: TextStyle(
                    fontSize: 12,
                    color: isSelected
                        ? Colors.white.withOpacity(0.8)
                        : AppColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStartButton(AppLocalizations l10n) {
    return ElevatedButton(
      onPressed: _startGame,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 4,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.play_arrow, size: 28),
          const SizedBox(width: 12),
          Text(
            l10n.startGame,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
