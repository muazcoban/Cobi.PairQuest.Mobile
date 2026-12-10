import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/core/services/audio_service.dart';
import 'package:pair_quest/core/services/wallet_sync_service.dart';
import 'package:pair_quest/domain/entities/game.dart';
import 'package:pair_quest/domain/entities/power_up.dart';
import 'package:pair_quest/l10n/generated/app_localizations.dart';
import 'package:pair_quest/presentation/providers/game_provider.dart';
import 'package:pair_quest/presentation/providers/power_up_provider.dart';
import 'package:pair_quest/presentation/providers/settings_provider.dart';
import 'package:pair_quest/presentation/providers/wallet_provider.dart';
import 'package:pair_quest/presentation/screens/game/game_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SilentAudioService implements AudioService {
  @override
  void setSoundEnabled(bool enabled) {}
  @override
  void setMusicEnabled(bool enabled) {}
  @override
  Future<void> playSound(SoundEffect effect) async {}
  @override
  Future<void> playBackgroundMusic() async {}
  @override
  Future<void> stopBackgroundMusic() async {}
  @override
  Future<void> pauseBackgroundMusic() async {}
  @override
  Future<void> resumeBackgroundMusic() async {}
  @override
  bool get isMusicPlaying => false;
  @override
  void dispose() {}
}

class _GuestWalletSync extends WalletSyncService {
  _GuestWalletSync() : super(firestore: FakeFirebaseFirestore(), signedInUserId: () => null);

  @override
  Stream<User?> get authStateChanges => const Stream.empty();
}

void main() {
  late ProviderContainer container;

  GameState? stateOf() => container.read(gameProvider).currentGame?.state;
  int hints() => container.read(powerUpInventoryProvider).getQuantity(PowerUpType.hint);

  /// Level 1 after the preview, with two hints in the bag.
  Future<void> openGame(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    container = ProviderContainer(overrides: [
      audioServiceProvider.overrideWithValue(_SilentAudioService()),
      walletSyncServiceProvider.overrideWithValue(_GuestWalletSync()),
    ]);
    addTearDown(container.dispose);
    container.read(settingsProvider);
    await tester.pump();

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const GameScreen(level: 1),
      ),
    ));
    for (var i = 0; i < 100 && stateOf() != GameState.inProgress; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(stateOf(), GameState.inProgress);

    final inventory = container.read(powerUpInventoryProvider.notifier);
    await inventory.addPowerUp(PowerUpType.hint, 2 - hints());
    await tester.pump();
    expect(hints(), 2);
  }

  Future<void> tapHint(WidgetTester tester) async {
    await tester.tap(find.text(PowerUps.all.firstWhere((p) => p.type == PowerUpType.hint).icon));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> close(WidgetTester tester) async {
    // The hint's highlight runs on a timer in the game notifier.
    container.read(gameProvider.notifier).endGame();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('a tap explains the power-up and spends nothing yet', (tester) async {
    await openGame(tester);

    await tapHint(tester);

    expect(find.text('Highlight a matching pair'), findsOneWidget);
    expect(find.text('You have 2, and this uses one.'), findsOneWidget);
    expect(hints(), 2);
    // The clock waits while the player reads.
    expect(stateOf(), GameState.paused);
    await close(tester);
  });

  testWidgets('Cancel keeps the power-up and goes back to the game', (tester) async {
    await openGame(tester);
    await tapHint(tester);

    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Highlight a matching pair'), findsNothing);
    expect(hints(), 2);
    expect(stateOf(), GameState.inProgress);
    await close(tester);
  });

  testWidgets('Use spends one and the game goes on', (tester) async {
    await openGame(tester);
    await tapHint(tester);

    await tester.tap(find.text('Use'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(hints(), 1);
    expect(stateOf(), GameState.inProgress);
    await close(tester);
  });
}
