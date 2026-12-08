import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/player.dart';
import '../../../l10n/generated/app_localizations.dart';

/// The player's color darkened, so small white text on it keeps at least
/// 4.5:1 contrast (WCAG AA) with every player color. Plain orange and green
/// stay below 3:1 with white.
Color strongPlayerColor(Color color) =>
    Color.alphaBlend(Colors.black.withValues(alpha: 0.35), color);

/// "+1 turn": the player found a pair and keeps playing.
class ExtraTurnChip extends StatelessWidget {
  const ExtraTurnChip({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: strongPlayerColor(color),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        AppLocalizations.of(context)!.tabletopExtraTurn,
        maxLines: 1,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Face to face: "your turn" on the edge of the player whose turn starts,
/// written toward them. The board is locked while it shows.
class TurnBanner extends StatelessWidget {
  const TurnBanner({super.key, required this.player, this.upsideDown = false});

  final Player player;

  /// Player 2 reads from the top edge, so the banner is drawn upside down.
  final bool upsideDown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // One label with the name: VoiceOver reads it whichever way the banner
    // is drawn. The game screen also announces the turn change.
    final banner = Semantics(
      container: true,
      label: l10n.tabletopTurnFor(player.name),
      excludeSemantics: true,
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: strongPlayerColor(player.color),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: player.color.withValues(alpha: 0.4),
              blurRadius: 16,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.touch_app_rounded, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    l10n.tabletopTurnBanner,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return upsideDown ? RotatedBox(quarterTurns: 2, child: banner) : banner;
  }
}

/// Pass the phone: covers the board until the next player has the phone
/// and taps "ready", so nobody sees or opens a card during the hand-off.
class HandoffScreen extends StatelessWidget {
  const HandoffScreen({super.key, required this.player, required this.onReady});

  final Player player;
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(color: player.color, shape: BoxShape.circle),
          child: const Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.tabletopHandoffPass,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary(context),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            l10n.tabletopTurnFor(player.name),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary(context),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.tabletopHandoffBody,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: AppColors.textSecondary(context)),
        ),
        const SizedBox(height: 28),
        ElevatedButton(
          onPressed: onReady,
          style: ElevatedButton.styleFrom(
            backgroundColor: strongPlayerColor(player.color),
            foregroundColor: Colors.white,
            // Well above the 44 pt minimum: it is the only control here.
            minimumSize: const Size(200, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Text(
            l10n.tabletopHandoffReady,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );

    // BlockSemantics keeps VoiceOver away from the hidden cards beneath. A
    // fade replaces any movement, so Reduce Motion needs no special case.
    return BlockSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 200),
        builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
        child: ColoredBox(
          color: AppColors.background(context),
          child: SafeArea(
            top: false,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
