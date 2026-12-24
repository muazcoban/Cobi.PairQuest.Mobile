import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/core/services/age_answer_store.dart';
import 'package:pair_quest/core/services/age_gate.dart';
import 'package:pair_quest/presentation/providers/age_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  group('NoBackupAgeAnswerStore', () {
    String? file;
    final calls = <MethodCall>[];

    setUp(() {
      file = null;
      calls.clear();
      messenger.setMockMethodCallHandler(NoBackupAgeAnswerStore.channel, (call) async {
        calls.add(call);
        if (call.method == 'write') file = call.arguments as String;
        return call.method == 'read' ? file : null;
      });
    });
    tearDown(() => messenger.setMockMethodCallHandler(NoBackupAgeAnswerStore.channel, null));

    test('writes only the group name and reads it back', () async {
      const store = NoBackupAgeAnswerStore();
      expect(await store.read(), isNull);

      await store.write(AgeGroup.teenOrAdult);
      expect(calls.last.arguments, 'teenOrAdult');
      expect(await store.read(), AgeGroup.teenOrAdult);
    });

    test('an unknown value reads as no answer', () async {
      file = 'adult';
      expect(await const NoBackupAgeAnswerStore().read(), isNull);
    });

    test('a native error reads as no answer, so the age screen shows', () async {
      messenger.setMockMethodCallHandler(NoBackupAgeAnswerStore.channel, (call) async {
        throw PlatformException(code: 'io');
      });
      const store = NoBackupAgeAnswerStore();
      expect(await store.read(), isNull);
      await store.write(AgeGroup.child); // does not throw
    });
  });

  test('PrefsAgeAnswerStore keeps the group under age_group', () async {
    SharedPreferences.setMockInitialValues({});
    const store = PrefsAgeAnswerStore();
    await store.write(AgeGroup.child);
    expect((await SharedPreferences.getInstance()).getString('age_group'), 'child');
    expect(await store.read(), AgeGroup.child);
  });

  test('Android keeps the answer out of Auto Backup; iOS keeps it in prefs', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final android = c.read(ageAnswerStoresProvider);
    expect(android.current, isA<NoBackupAgeAnswerStore>());
    expect(android.earlier, isA<PrefsAgeAnswerStore>());

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final ios = ProviderContainer();
    addTearDown(ios.dispose);
    expect(ios.read(ageAnswerStoresProvider).current, isA<PrefsAgeAnswerStore>());
    expect(ios.read(ageAnswerStoresProvider).earlier, isNull);
    debugDefaultTargetPlatformOverride = null;
  });
}
