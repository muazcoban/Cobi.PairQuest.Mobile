import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/power_up.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/power_up_l10n.dart';
import '../../providers/power_up_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/common/wallet_display.dart';

/// Shop screen for purchasing power-ups
class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.shop),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 16), child: WalletDisplay()),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Wallet display large
            const Padding(
              padding: EdgeInsets.all(16),
              child: WalletDisplayLarge(),
            ),

            // Power-ups grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: PowerUps.all.length,
                itemBuilder: (context, index) {
                  final powerUp = PowerUps.all[index];
                  return _PowerUpCard(powerUp: powerUp);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PowerUpCard extends ConsumerWidget {
  final PowerUp powerUp;

  const _PowerUpCard({required this.powerUp});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final inventory = ref.watch(powerUpInventoryProvider);
    final wallet = ref.watch(walletProvider);
    final ownedCount = inventory.getQuantity(powerUp.type);
    final canAfford =
        wallet.canAffordCoins(powerUp.coinCost) ||
        (powerUp.gemCost > 0 && wallet.canAffordGems(powerUp.gemCost));

    // A tap opens the purchase sheet; nothing is bought from the grid. One
    // tap used to buy at once, with no confirmation and no way back.
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () => showPurchaseSheet(context, powerUp),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceColor(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder(context), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Icon & Name
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _getPowerUpColor(powerUp.type).withValues(alpha: 0.1),
                        _getPowerUpColor(powerUp.type).withValues(alpha: 0.05),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(powerUp.icon, style: const TextStyle(fontSize: 32)),
                      const SizedBox(height: 4),
                      Text(
                        l10n.powerUpName(powerUp.type),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary(context),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (ownedCount > 0)
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            l10n.owned(ownedCount),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.success,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Description
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Text(
                    _powerUpDescription(l10n, powerUp.type),
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary(context),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),

              // Price and the button that opens the purchase sheet
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Column(
                  children: [
                    _PriceRow(powerUp: powerUp),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => showPurchaseSheet(context, powerUp),
                        style: FilledButton.styleFrom(
                          backgroundColor: canAfford
                              ? AppColors.primary
                              : Colors.grey.shade400,
                          foregroundColor: Colors.white,
                          // HIG: at least 44 pt; Material: 48 dp.
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          l10n.shopBuy,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPowerUpColor(PowerUpType type) {
    switch (type) {
      case PowerUpType.peek:
        return Colors.blue;
      case PowerUpType.freeze:
        return Colors.cyan;
      case PowerUpType.hint:
        return Colors.orange;
      case PowerUpType.shuffle:
        return Colors.green;
      case PowerUpType.timeBonus:
        return Colors.purple;
      case PowerUpType.magnet:
        return Colors.red;
    }
  }
}

String _powerUpDescription(AppLocalizations l10n, PowerUpType type) {
  switch (type) {
    case PowerUpType.peek:
      return l10n.powerUpPeekDesc;
    case PowerUpType.freeze:
      return l10n.powerUpFreezeDesc;
    case PowerUpType.hint:
      return l10n.powerUpHintDesc;
    case PowerUpType.shuffle:
      return l10n.powerUpShuffleDesc;
    case PowerUpType.timeBonus:
      return l10n.powerUpTimeBonusDesc;
    case PowerUpType.magnet:
      return l10n.powerUpMagnetDesc;
  }
}

/// Coin price, and the gem price where there is one.
class _PriceRow extends StatelessWidget {
  final PowerUp powerUp;

  const _PriceRow({required this.powerUp});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary(context),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.monetization_on_rounded,
          color: Colors.amber,
          size: 16,
        ),
        const SizedBox(width: 3),
        Text('${powerUp.coinCost}', style: style),
        if (powerUp.gemCost > 0) ...[
          const SizedBox(width: 10),
          const Icon(Icons.diamond_rounded, color: Colors.purple, size: 15),
          const SizedBox(width: 3),
          Text('${powerUp.gemCost}', style: style),
        ],
      ],
    );
  }
}

enum _Currency { coins, gems }

/// Opens the purchase sheet for [powerUp]. The sheet is the confirmation
/// step: the player sees what the item does, picks how many and how to pay,
/// and only the sheet's button spends anything.
Future<void> showPurchaseSheet(BuildContext context, PowerUp powerUp) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _PurchaseSheet(powerUp: powerUp),
  );
}

class _PurchaseSheet extends ConsumerStatefulWidget {
  final PowerUp powerUp;

  const _PurchaseSheet({required this.powerUp});

  @override
  ConsumerState<_PurchaseSheet> createState() => _PurchaseSheetState();
}

class _PurchaseSheetState extends ConsumerState<_PurchaseSheet> {
  static const _quantities = [1, 3, 5];

  int _quantity = 1;
  _Currency _currency = _Currency.coins;
  bool _buying = false;

  PowerUp get _powerUp => widget.powerUp;

  int get _total => _currency == _Currency.coins
      ? _powerUp.coinCost * _quantity
      : _powerUp.gemCost * _quantity;

  Future<void> _buy() async {
    final l10n = AppLocalizations.of(context)!;
    final name = l10n.powerUpName(_powerUp.type);

    // Gems are rare (the daily reward is their only source): spending them
    // always asks once more.
    if (_currency == _Currency.gems) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.shopGemConfirmTitle),
          content: Text(l10n.shopGemConfirmBody(_total, _quantity, name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.shopBuy),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    setState(() => _buying = true);
    final inventory = ref.read(powerUpInventoryProvider.notifier);
    final success = _currency == _Currency.coins
        ? await inventory.purchaseWithCoins(_powerUp.type, quantity: _quantity)
        : await inventory.purchaseWithGems(_powerUp.type, quantity: _quantity);
    if (!mounted) return;
    setState(() => _buying = false);

    final messenger = ScaffoldMessenger.of(context);
    if (!success) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _currency == _Currency.coins ? l10n.notEnoughCoins : l10n.notEnoughGems,
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    // A few seconds to take it back, in case the wrong item or amount was
    // picked. The sheet is closed, so the values are captured here.
    final type = _powerUp.type;
    final quantity = _quantity;
    final spentCoins = _currency == _Currency.coins ? _total : 0;
    final spentGems = _currency == _Currency.gems ? _total : 0;
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.shopPurchased(quantity, name)),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 5),
        // A snackbar with an action stays until dismissed by default; this
        // one would then cover the shop for good.
        persist: false,
        action: SnackBarAction(
          label: l10n.shopUndo,
          textColor: Colors.white,
          onPressed: () async {
            final undone = await inventory.undoPurchase(
              type,
              quantity: quantity,
              coins: spentCoins,
              gems: spentGems,
            );
            messenger.showSnackBar(
              SnackBar(
                content: Text(undone ? l10n.shopUndone : l10n.shopUndoFailed),
                duration: const Duration(seconds: 2),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wallet = ref.watch(walletProvider);
    final owned = ref
        .watch(powerUpInventoryProvider)
        .getQuantity(_powerUp.type);
    final canAfford = _currency == _Currency.coins
        ? wallet.canAffordCoins(_total)
        : wallet.canAffordGems(_total);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: Text(
                  _powerUp.icon,
                  style: const TextStyle(fontSize: 40),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.powerUpName(_powerUp.type),
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(l10n.owned(owned), style: textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _powerUpDescription(l10n, _powerUp.type),
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.shopUsedInSolo,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary(context),
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.shopQuantity, style: textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: [
              for (final q in _quantities)
                ButtonSegment(value: q, label: Text('$q')),
            ],
            selected: {_quantity},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _quantity = s.first),
          ),
          if (_powerUp.gemCost > 0) ...[
            const SizedBox(height: 16),
            Text(l10n.shopPayWith, style: textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<_Currency>(
              segments: [
                ButtonSegment(
                  value: _Currency.coins,
                  icon: const Icon(
                    Icons.monetization_on_rounded,
                    color: Colors.amber,
                  ),
                  label: Text(l10n.coins),
                ),
                ButtonSegment(
                  value: _Currency.gems,
                  icon: const Icon(Icons.diamond_rounded, color: Colors.purple),
                  label: Text(l10n.gems),
                ),
              ],
              selected: {_currency},
              onSelectionChanged: (s) => setState(() => _currency = s.first),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: canAfford && !_buying ? _buy : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              canAfford
                  ? (_currency == _Currency.coins
                        ? l10n.shopBuyForCoins(_total)
                        : l10n.shopBuyForGems(_total))
                  : (_currency == _Currency.coins
                        ? l10n.notEnoughCoins
                        : l10n.notEnoughGems),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
