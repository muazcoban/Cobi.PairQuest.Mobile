import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'generated/app_localizations.dart';

/// What kind of failure the player is told about.
enum ErrorKind { network, other }

/// Firebase codes that mean the device could not reach the server.
const _networkCodes = {'unavailable', 'deadline-exceeded', 'network-request-failed'};

/// Sorts an error into what the player can act on: a connection problem
/// they can fix, or anything else.
ErrorKind classifyError(Object? error) {
  if (error is SocketException || error is TimeoutException || error is HttpException) {
    return ErrorKind.network;
  }
  if (error is FirebaseException && _networkCodes.contains(error.code)) {
    return ErrorKind.network;
  }
  return ErrorKind.other;
}

/// The exception text is for developers: English, technical, and it may
/// name internal paths. The player reads a plain sentence instead, and the
/// raw text goes to the debug log.
extension ErrorL10n on AppLocalizations {
  String errorMessage(Object? error) {
    if (kDebugMode) debugPrint('Error shown to the player: $error');
    switch (classifyError(error)) {
      case ErrorKind.network:
        return errorNetwork;
      case ErrorKind.other:
        return errorGeneric;
    }
  }
}
