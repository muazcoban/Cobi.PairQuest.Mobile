import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/player.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../providers/game_provider.dart';
import 'local_turn_widgets.dart';

/// Header widget showing all players' scores in multiplayer mode
class MultiplayerHeader extends ConsumerWidget {
  const MultiplayerHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    final game = gameState.currentGame;

    if (game == null || !game.isMultiplayer || game.players == null) {
      return const SizedBox.shrink();
    }

    final players = game.players!;
    final currentPlayerIndex = game.currentPlayerIndex;

    // The header sits under the status bar, so it sets the icon color.
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor(context),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Player score cards
            Row(
              children: players.asMap().entries.map((entry) {
                final index = entry.key;
                final player = entry.value;
                final isCurrentTurn = index == currentPlayerIndex;

                return Expanded(
                  child: _PlayerScoreCard(
                    player: player,
                    isCurrentTurn: isCurrentTurn,
                    playerIndex: index,
                    hasExtraTurn: isCurrentTurn && game.extraTurnAwarded,
                  ),
                );
              }).toList(),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

class _PlayerScoreCard extends StatelessWidget {
  final Player player;
  final bool isCurrentTurn;
  final int playerIndex;
  final bool hasExtraTurn;

  const _PlayerScoreCard({
    required this.player,
    required this.isCurrentTurn,
    required this.playerIndex,
    this.hasExtraTurn = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = player.color;

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrentTurn
            ? color.withOpacity(0.15)
            : AppColors.cardBackground(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrentTurn ? color : Colors.transparent,
          width: isCurrentTurn ? 2 : 1,
        ),
        boxShadow: isCurrentTurn
            ? [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Player name with color dot
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  player.name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isCurrentTurn ? color : AppColors.textPrimary(context),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isCurrentTurn) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.play_arrow,
                  color: color,
                  size: 14,
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          // Score
          Text(
            '${player.score}',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isCurrentTurn ? color : AppColors.textPrimary(context),
            ),
          ),
          const SizedBox(height: 4),
          // Matches
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.star,
                size: 14,
                color: isCurrentTurn ? color : AppColors.textSecondary(context),
              ),
              const SizedBox(width: 4),
              Text(
                '${player.matches}',
                style: TextStyle(
                  fontSize: 12,
                  color: isCurrentTurn ? color : AppColors.textSecondary(context),
                ),
              ),
            ],
          ),
          // Combo indicator
          if (player.combo > 1) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${player.combo}x',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    // The "+1 turn" chip floats over the card's top edge, so it never
    // changes the header height and the board below does not move.
    return Semantics(
      container: true,
      label: playerScoreLabel(
        AppLocalizations.of(context)!,
        player,
        isCurrentTurn: isCurrentTurn,
        hasExtraTurn: hasExtraTurn,
      ),
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          card,
          if (hasExtraTurn)
            Positioned(
              top: -6,
              right: 0,
              child: ExtraTurnChip(color: color),
            ),
        ],
      ),
    );
  }
}

/// What VoiceOver reads for a player's score card. Face to face the card
/// may be drawn upside down, so the label carries everything it shows.
String playerScoreLabel(
  AppLocalizations l10n,
  Player player, {
  required bool isCurrentTurn,
  required bool hasExtraTurn,
}) {
  return [
    l10n.tabletopScoreLabel(player.name, player.score, player.matches),
    if (isCurrentTurn) l10n.tabletopTurnState,
    if (hasExtraTurn) l10n.tabletopExtraTurnLabel,
  ].join(', ');
}

/// Face to face: one player's score along their own edge of the screen.
/// Player 2's bar sits at the top and is drawn upside down, so each player
/// reads their own score upright. The safe area is applied outside the
/// rotation; inside it, the padding would land on the wrong edge.
class TabletopScoreBar extends StatelessWidget {
  const TabletopScoreBar({
    super.key,
    required this.player,
    required this.isCurrentTurn,
    required this.hasExtraTurn,
    required this.atTop,
  });

  final Player player;
  final bool isCurrentTurn;
  final bool hasExtraTurn;

  /// Player 2's edge: the top of the screen, under the status bar.
  final bool atTop;

  @override
  Widget build(BuildContext context) {
    final card = Semantics(
      container: true,
      label: playerScoreLabel(
        AppLocalizations.of(context)!,
        player,
        isCurrentTurn: isCurrentTurn,
        hasExtraTurn: hasExtraTurn,
      ),
      excludeSemantics: true,
      child: _TabletopScoreCard(
        player: player,
        isCurrentTurn: isCurrentTurn,
        hasExtraTurn: hasExtraTurn,
      ),
    );

    final bar = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor(context),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            // The shadow falls toward the board.
            offset: Offset(0, atTop ? 2 : -2),
          ),
        ],
      ),
      child: SafeArea(
        top: atTop,
        bottom: !atTop,
        child: atTop ? RotatedBox(quarterTurns: 2, child: card) : card,
      ),
    );
    if (!atTop) return bar;

    // The top bar sits under the status bar, so it sets the icon color.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: bar,
    );
  }
}

/// A full-width bar has room for one row, which keeps it short (more room
/// for the cards) and keeps its height fixed when the chips come and go, so
/// the board never moves.
class _TabletopScoreCard extends StatelessWidget {
  const _TabletopScoreCard({
    required this.player,
    required this.isCurrentTurn,
    required this.hasExtraTurn,
  });

  final Player player;
  final bool isCurrentTurn;
  final bool hasExtraTurn;

  @override
  Widget build(BuildContext context) {
    final color = player.color;
    final emphasis = isCurrentTurn ? color : AppColors.textPrimary(context);
    final secondary = isCurrentTurn ? color : AppColors.textSecondary(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isCurrentTurn
            ? color.withValues(alpha: 0.15)
            : AppColors.cardBackground(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrentTurn ? color : Colors.transparent,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    player.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: emphasis,
                    ),
                  ),
                ),
                if (isCurrentTurn) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.play_arrow, color: color, size: 18),
                ],
              ],
            ),
          ),
          if (hasExtraTurn) ...[
            const SizedBox(width: 8),
            ExtraTurnChip(color: color),
          ],
          if (player.combo > 1) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accentStrong,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${player.combo}x',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
          const SizedBox(width: 12),
          Icon(Icons.star, size: 16, color: secondary),
          const SizedBox(width: 4),
          Text(
            '${player.matches}',
            style: TextStyle(fontSize: 14, color: secondary),
          ),
          const SizedBox(width: 16),
          Text(
            '${player.score}',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: emphasis,
            ),
          ),
        ],
      ),
    );
  }
}
