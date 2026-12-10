import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/l10n/error_l10n.dart';
import 'package:pair_quest/l10n/generated/app_localizations.dart';

void main() {
  final tr = lookupAppLocalizations(const Locale('tr'));
  final en = lookupAppLocalizations(const Locale('en'));

  FirebaseException firestore(String code) => FirebaseException(
        plugin: 'cloud_firestore',
        code: code,
        message: 'The caller does not have permission on /games/abc123',
      );

  test('a lost connection is told as one the player can fix', () {
    for (final error in <Object>[
      const SocketException('Failed host lookup'),
      TimeoutException('no answer'),
      firestore('unavailable'),
      firestore('deadline-exceeded'),
      FirebaseException(plugin: 'firebase_auth', code: 'network-request-failed'),
    ]) {
      expect(classifyError(error), ErrorKind.network, reason: '$error');
      expect(tr.errorMessage(error), 'Bağlantı kurulamadı. İnternetini kontrol edip tekrar dene.');
    }
  });

  test('anything else gets the general sentence', () {
    for (final error in <Object?>[
      firestore('permission-denied'),
      StateError('Bad state: No element'),
      'Exception: Queue entry missing',
      null,
    ]) {
      expect(classifyError(error), ErrorKind.other, reason: '$error');
      expect(en.errorMessage(error), 'Something went wrong. Please try again in a moment.');
    }
  });

  test('the exception text never reaches the player', () {
    final error = firestore('permission-denied');
    for (final l10n in [tr, en]) {
      final shown = l10n.errorMessage(error);
      expect(shown, isNot(contains('permission')));
      expect(shown, isNot(contains('/games/')));
      expect(shown, isNot(contains('cloud_firestore')));
    }
  });
}
