import 'dart:async';

import '../l10n/current_l10n.dart';
import 'app_failure.dart';

/// Convierte cualquier excepción en un [AppFailure] legible, en el idioma
/// activo de la app.
abstract final class ErrorMapper {
  static String _authMessage(String code) {
    final l = currentL10n;
    return switch (code) {
      'invalid-email' => l.errInvalidEmail,
      'user-disabled' => l.errUserDisabled,
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => l.errWrongCredentials,
      'too-many-requests' => l.errTooManyRequests,
      'network-request-failed' => l.errNetwork,
      'email-already-in-use' => l.errEmailInUse,
      'permission-denied' => l.errPermissionDenied,
      'unavailable' => l.errUnavailable,
      'quota-exceeded' => l.errQuotaExceeded,
      'internal-error' => l.errInternal,
      'unauthorized-continue-uri' => l.errUnauthorizedDomain,
      _ => l.errUnexpected,
    };
  }

  static AppFailure map(Object error) {
    if (error is AppFailure) return error;
    if (error is TimeoutException) {
      return AppFailure(currentL10n.errTimeout, code: 'timeout');
    }
    // FirebaseException y FirebaseAuthException exponen `code`; se lee por
    // duck-typing para no acoplar el núcleo a Firebase.
    final dynamic dynamicError = error;
    try {
      final code = dynamicError.code;
      if (code is String) return AppFailure(_authMessage(code), code: code);
    } on NoSuchMethodError {
      // No es una excepción con código.
    }
    return AppFailure(currentL10n.errUnexpected);
  }
}
