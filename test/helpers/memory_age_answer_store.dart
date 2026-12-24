import 'package:pair_quest/core/services/age_answer_store.dart';
import 'package:pair_quest/core/services/age_gate.dart';

/// An age answer store in memory, for tests.
class MemoryAgeAnswerStore implements AgeAnswerStore {
  MemoryAgeAnswerStore([this.value]);

  AgeGroup? value;

  @override
  Future<AgeGroup?> read() async => value;

  @override
  Future<void> write(AgeGroup group) async => value = group;
}
