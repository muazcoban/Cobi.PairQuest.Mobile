import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/core/services/age_gate.dart';
import 'package:pair_quest/core/services/age_signals_service.dart';
import 'package:pair_quest/presentation/providers/age_provider.dart';

import '../helpers/memory_age_answer_store.dart';

void main() {
  late MemoryAgeAnswerStore current;

  /// [answer] is this install's answer; [earlier] one an older version left.
  Future<ProviderContainer> container({String? answer, String? earlier, StoreAgeSignal? signal}) async {
    AgeGroup? parse(String? name) => AgeGroup.values.where((g) => g.name == name).firstOrNull;
    current = MemoryAgeAnswerStore(parse(answer));
    final c = ProviderContainer(overrides: [
      ageAnswerStoresProvider.overrideWithValue(
        (current: current, earlier: MemoryAgeAnswerStore(parse(earlier))),
      ),
    ]);
    addTearDown(c.dispose);
    await c.read(ageGroupProvider.notifier).ready;
    c.read(storeAgeSignalProvider.notifier).state = signal;
    return c;
  }

  test('a store range sets the group, but the age screen still shows', () async {
    final c = await container(signal: const StoreAgeSignal(ageLower: 18));
    expect(c.read(effectiveAgeGroupProvider), AgeGroup.teenOrAdult);
    expect(c.read(onlineAllowedProvider), isTrue);
    // Google Play Families: every player answers the neutral age screen;
    // an adult store signal skipping it got version code 10 rejected.
    expect(c.read(ageScreenNeededProvider), isTrue);
  });

  test('the age screen shows once: not after an answer', () async {
    expect((await container()).read(ageScreenNeededProvider), isTrue);
    expect((await container(answer: 'child')).read(ageScreenNeededProvider), isFalse);
    expect((await container(answer: 'teenOrAdult')).read(ageScreenNeededProvider), isFalse);
  });

  test('an answer an older version left does not skip the age screen', () async {
    // Version code 12 kept the answer where Android Auto Backup copies it; a
    // reinstall restored it and Play's review saw no age screen.
    for (final earlier in ['child', 'teenOrAdult']) {
      final c = await container(earlier: earlier);
      expect(c.read(ageScreenNeededProvider), isTrue, reason: earlier);
    }
  });

  test('an earlier child stays a child after answering again', () async {
    final c = await container(earlier: 'child');
    await c.read(ageGroupProvider.notifier).answer(AgeGroup.teenOrAdult);
    expect(c.read(ageScreenNeededProvider), isFalse);
    expect(c.read(onlineAllowedProvider), isFalse);

    final restarted = await container(answer: 'teenOrAdult', earlier: 'child');
    expect(restarted.read(ageGroupProvider), AgeGroup.child);
  });

  test('an earlier adult answer lets a new answer decide', () async {
    final c = await container(earlier: 'teenOrAdult');
    await c.read(ageGroupProvider.notifier).answer(AgeGroup.child);
    expect(c.read(ageGroupProvider), AgeGroup.child);
    expect(current.value, AgeGroup.child);
  });

  test('a store range under 13 turns an adult answer into child mode', () async {
    final c = await container(answer: 'teenOrAdult', signal: const StoreAgeSignal(ageLower: 0, ageUpper: 12));
    expect(c.read(onlineAllowedProvider), isFalse);
  });

  test('an unverified user in a state with a law gets child mode for the session', () async {
    final c = await container(answer: 'teenOrAdult', signal: const StoreAgeSignal(verificationRequired: true));
    expect(c.read(onlineAllowedProvider), isFalse);

    // Nothing from the store is written to disk: the answer is unchanged.
    expect(current.value, AgeGroup.teenOrAdult);
  });

  test('a parent who has not approved the update keeps ads and purchases off', () async {
    for (final change in [SignificantChange.pending, SignificantChange.declined]) {
      final c = await container(
        answer: 'teenOrAdult',
        signal: StoreAgeSignal(ageLower: 13, ageUpper: 15, significantChange: change),
      );
      expect(c.read(parentApprovalPendingProvider), isTrue, reason: '$change');
    }
    final approved = await container(
      signal: const StoreAgeSignal(ageLower: 13, ageUpper: 15, significantChange: SignificantChange.approved),
    );
    expect(approved.read(parentApprovalPendingProvider), isFalse);
  });

  test('without a store signal only the answer counts', () async {
    final c = await container(answer: 'child');
    expect(c.read(effectiveAgeGroupProvider), AgeGroup.child);
    expect(c.read(parentApprovalPendingProvider), isFalse);
  });

  test('iOS: where parental consent is required, a minor gets no ads or purchase', () async {
    final minor = await container(
      signal: const StoreAgeSignal(ageLower: 13, ageUpper: 15, parentalConsentRequired: true),
    );
    expect(minor.read(parentApprovalPendingProvider), isTrue);

    final adult = await container(
      signal: const StoreAgeSignal(ageLower: 18, parentalConsentRequired: true),
    );
    expect(adult.read(parentApprovalPendingProvider), isFalse);
  });
}
