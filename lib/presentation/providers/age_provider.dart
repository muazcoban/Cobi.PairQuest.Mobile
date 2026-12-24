import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/age_answer_store.dart';
import '../../core/services/age_gate.dart';
import '../../core/services/age_signals_service.dart';

/// The player's answer on the age screen; null until this install has an
/// answer. This is the only age data the app stores, and only as a group.
///
/// [earlier] is where an older version of the app may have left an answer.
/// That answer does not skip the age screen, but a child stays a child: an
/// earlier "child" wins over a new answer.
class AgeGroupNotifier extends StateNotifier<AgeGroup?> {
  AgeGroupNotifier({required AgeAnswerStore current, AgeAnswerStore? earlier})
      : _current = current,
        _earlier = earlier,
        super(null) {
    _ready = _load();
  }

  final AgeAnswerStore _current;
  final AgeAnswerStore? _earlier;
  AgeGroup? _earlierAnswer;

  late final Future<void> _ready;

  /// Completes once the stored answer, if any, is loaded.
  Future<void> get ready => _ready;

  Future<void> _load() async {
    _earlierAnswer = await _earlier?.read();
    final answer = await _current.read();
    if (mounted && answer != null) state = _withEarlier(answer);
  }

  AgeGroup _withEarlier(AgeGroup answer) => _earlierAnswer == AgeGroup.child ? AgeGroup.child : answer;

  /// Stores the answer. It is asked once per install: there is no way to
  /// change it in the app, so a child cannot go back and pick another year.
  Future<void> answer(AgeGroup group) async {
    await _ready;
    await _current.write(group);
    if (mounted) state = _withEarlier(group);
  }
}

/// Where this install keeps the age answer, and where older versions kept
/// it. Android asks once per install: Google Play rejected version code 12
/// for a missing age screen, and the likely cause was Auto Backup restoring
/// an earlier answer on the reviewer's device. Tests override it.
final ageAnswerStoresProvider = Provider<({AgeAnswerStore current, AgeAnswerStore? earlier})>((ref) {
  if (defaultTargetPlatform == TargetPlatform.android) {
    return (current: const NoBackupAgeAnswerStore(), earlier: const PrefsAgeAnswerStore());
  }
  return (current: const PrefsAgeAnswerStore(), earlier: null);
});

final ageGroupProvider = StateNotifierProvider<AgeGroupNotifier, AgeGroup?>((ref) {
  final stores = ref.watch(ageAnswerStoresProvider);
  return AgeGroupNotifier(current: stores.current, earlier: stores.earlier);
});

/// The app store's age signal for this session (Google Play Age Signals),
/// read at start. Kept in memory only: Texas SB 2420 and Google Play allow
/// it for age restrictions alone and ask for its deletion after use.
final storeAgeSignalProvider = StateProvider<StoreAgeSignal?>((ref) => null);

/// The app store's age signal source; tests override it.
final ageSignalsSourceProvider = Provider<AgeSignalsSource>(
  (ref) => const PlatformAgeSignals(),
);

/// The age group the app acts on: the player's answer and the store's
/// signal combined, the stricter one winning. Null means unknown, which
/// every screen treats like a child.
final effectiveAgeGroupProvider = Provider<AgeGroup?>((ref) {
  final signal = ref.watch(storeAgeSignalProvider);
  final store = signal == null
      ? null
      : AgeGate.groupForStoreRange(
          ageLower: signal.ageLower,
          ageUpper: signal.ageUpper,
          verificationRequired: signal.verificationRequired,
        );
  return AgeGate.combine(stored: ref.watch(ageGroupProvider), store: store);
});

/// Whether the age screen still has to show: this install has no answer.
/// The store's signal does not count here. Google Play's
/// Families policy asks for a neutral age screen, and Play rejected
/// version code 10, where an adult store signal skipped it.
final ageScreenNeededProvider = Provider<bool>(
  (ref) => ref.watch(ageGroupProvider) == null,
);

/// True when account and online features are open: 13 or older.
final onlineAllowedProvider = Provider<bool>(
  (ref) => ref.watch(effectiveAgeGroupProvider) == AgeGroup.teenOrAdult,
);

/// A parent has not approved the app's latest significant change (Texas
/// SB 2420): the features it added, ads and purchases, stay off.
final parentApprovalPendingProvider = Provider<bool>(
  (ref) => ref.watch(storeAgeSignalProvider)?.awaitsParentApproval ?? false,
);
