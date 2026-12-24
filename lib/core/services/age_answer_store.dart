import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'age_gate.dart';

/// Where the answer from the age screen is kept. Only the group is stored,
/// never the birth year.
abstract class AgeAnswerStore {
  /// The stored answer, or null when there is none.
  Future<AgeGroup?> read();

  Future<void> write(AgeGroup group);
}

AgeGroup? _parse(String? name) => AgeGroup.values.where((g) => g.name == name).firstOrNull;

/// SharedPreferences, key `age_group`. iOS keeps the answer here. On Android
/// versions up to 2.4.3 (version code 12) kept it here too, and Android Auto
/// Backup copies this file, so a reinstall restored the answer and the age
/// screen did not show again.
class PrefsAgeAnswerStore implements AgeAnswerStore {
  const PrefsAgeAnswerStore();

  static const key = 'age_group';

  @override
  Future<AgeGroup?> read() async => _parse((await SharedPreferences.getInstance()).getString(key));

  @override
  Future<void> write(AgeGroup group) async {
    await (await SharedPreferences.getInstance()).setString(key, group.name);
  }
}

/// Android: a file in the app's no-backup folder (Context.getNoBackupFilesDir).
/// Auto Backup never copies that folder, so every install asks the age
/// question once; an update keeps the answer. MainActivity serves the channel.
class NoBackupAgeAnswerStore implements AgeAnswerStore {
  const NoBackupAgeAnswerStore();

  static const channel = MethodChannel('memoko/install_age');

  @override
  Future<AgeGroup?> read() async {
    try {
      return _parse(await channel.invokeMethod<String>('read'));
    } on PlatformException catch (e) {
      debugPrint('Age answer not read: ${e.code}');
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// A failed write keeps the answer for this session only; the age screen
  /// shows again at the next start.
  @override
  Future<void> write(AgeGroup group) async {
    try {
      await channel.invokeMethod<void>('write', group.name);
    } on PlatformException catch (e) {
      debugPrint('Age answer not stored: ${e.code}');
    } on MissingPluginException {
      // No native side (tests): nothing to store.
    }
  }
}
