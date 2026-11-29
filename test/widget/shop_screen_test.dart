import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/core/services/wallet_sync_service.dart';
import 'package:pair_quest/domain/entities/power_up.dart';
import 'package:pair_quest/l10n/generated/app_localizations.dart';
import 'package:pair_quest/presentation/providers/power_up_provider.dart';
import 'package:pair_quest/presentation/providers/wallet_provider.dart';
import 'package:pair_quest/presentation/screens/shop/shop_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A guest: nothing syncs and no sign-in ever happens.
class _GuestSync extends WalletSyncService {
  _GuestSync() : super(firestore: FakeFirebaseFirestore(), signedInUserId: () => null);

  @override
  Stream<User?> get authStateChanges => const Stream.empty();
}

void main() {
  late ProviderContainer container;

  Future<void> pumpShop(WidgetTester tester, {int coins = 0, int gems = 0}) async {
    SharedPreferences.setMockInitialValues({
      'player_wallet': jsonEncode({'coins': coins, 'gems': gems}),
    });
    tester.view.physicalSize = const Size(1080, 3400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    container = ProviderContainer(overrides: [
      walletSyncServiceProvider.overrideWithValue(_GuestSync()),
    ]);
    addTearDown(container.dispose);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const ShopScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  int coins() => container.read(walletProvider).coins;
  int gems() => container.read(walletProvider).gems;
  int owned(PowerUpType type) => container.read(powerUpInventoryProvider).getQuantity(type);

  testWidgets('a tap on the card opens the sheet and spends nothing', (tester) async {
    await pumpShop(tester, coins: 200);

    await tester.tap(find.widgetWithText(FilledButton, 'Satın al').first);
    await tester.pumpAndSettle();

    expect(find.text('Tek oyunculu oyunlarda kullanılır.'), findsOneWidget);
    expect(coins(), 200);
    expect(owned(PowerUpType.peek), 0);
  });

  testWidgets('the sheet buys the chosen quantity', (tester) async {
    await pumpShop(tester, coins: 200);

    await tester.tap(find.widgetWithText(FilledButton, 'Satın al').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Satın al · 150 altın'));
    await tester.pumpAndSettle();

    expect(coins(), 50);
    expect(owned(PowerUpType.peek), 3);
    expect(find.text('Tek oyunculu oyunlarda kullanılır.'), findsNothing);
  });

  testWidgets('the buy button is off when the player cannot afford it', (tester) async {
    await pumpShop(tester, coins: 20);

    await tester.tap(find.widgetWithText(FilledButton, 'Satın al').first);
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Yeterli altın yok'));
    expect(button.onPressed, isNull);
  });

  testWidgets('spending gems asks once more', (tester) async {
    await pumpShop(tester, gems: 2);

    final magnet = PowerUps.all.indexOf(PowerUps.magnet);
    await tester.tap(find.widgetWithText(FilledButton, 'Satın al').at(magnet));
    await tester.pumpAndSettle();
    // The wallet behind the sheet also says "Elmas"; the sheet is on top.
    await tester.tap(find.text('Elmas').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Satın al · 1 elmas'));
    await tester.pumpAndSettle();
    expect(find.text('Elmasla satın alınsın mı?'), findsOneWidget);

    await tester.tap(find.text('İptal'));
    await tester.pumpAndSettle();
    expect(gems(), 2);
    expect(owned(PowerUpType.magnet), 0);

    await tester.tap(find.text('Satın al · 1 elmas'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Satın al')));
    await tester.pumpAndSettle();
    expect(gems(), 1);
    expect(owned(PowerUpType.magnet), 1);
  });

  testWidgets('a purchase can be undone from the snackbar', (tester) async {
    await pumpShop(tester, coins: 200);

    await tester.tap(find.widgetWithText(FilledButton, 'Satın al').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Satın al · 50 altın'));
    await tester.pumpAndSettle();
    expect(coins(), 150);

    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(coins(), 200);
    expect(owned(PowerUpType.peek), 0);
    expect(find.text('Satın alma geri alındı'), findsOneWidget);
  });

  testWidgets('the undo snackbar goes away on its own', (tester) async {
    await pumpShop(tester, coins: 200);

    await tester.tap(find.widgetWithText(FilledButton, 'Satın al').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Satın al · 50 altın'));
    await tester.pumpAndSettle();
    expect(find.text('Geri al'), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Geri al'), findsNothing);
  });
}
