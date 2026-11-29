import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/presentation/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the card animation choice is kept across restarts', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ProviderContainer();
    first.read(settingsProvider);
    await Future<void>.delayed(Duration.zero);
    expect(first.read(settingsProvider).cardMotion, CardMotion.system);

    await first.read(settingsProvider.notifier).setCardMotion(CardMotion.flip);
    first.dispose();

    final second = ProviderContainer();
    addTearDown(second.dispose);
    second.read(settingsProvider);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(second.read(settingsProvider).cardMotion, CardMotion.flip);
  });
}
