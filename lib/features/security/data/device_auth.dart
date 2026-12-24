import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/lifecycle/system_screens.dart';

/// What the phone can unlock with.
enum BiometricKind { face, fingerprint, any }

/// The phone's own authentication: fingerprint / face, and its screen
/// lock (PIN, pattern) as a fallback.
abstract interface class DeviceAuth {
  /// The biometrics set up on this phone; null when none.
  Future<BiometricKind?> biometrics();

  /// Fingerprint / face only ([biometricOnly]) or the phone's screen lock
  /// too. False when cancelled or failed.
  Future<bool> authenticate(String reason, {required bool biometricOnly});
}

class LocalDeviceAuth implements DeviceAuth {
  final _auth = LocalAuthentication();

  @override
  Future<BiometricKind?> biometrics() async {
    try {
      if (!await _auth.canCheckBiometrics) return null;
      final types = await _auth.getAvailableBiometrics();
      if (types.isEmpty) return null;
      if (types.contains(BiometricType.fingerprint)) {
        return BiometricKind.fingerprint;
      }
      if (types.contains(BiometricType.face)) return BiometricKind.face;
      return BiometricKind.any;
    } on Object {
      return null;
    }
  }

  @override
  Future<bool> authenticate(
    String reason, {
    required bool biometricOnly,
  }) async {
    try {
      // The system prompt backgrounds the app on Android; not a real exit.
      return await SystemScreens.show(
        () => _auth.authenticate(
          localizedReason: reason,
          biometricOnly: biometricOnly,
          persistAcrossBackgrounding: true,
        ),
      );
    } on Object {
      return false;
    }
  }
}

final deviceAuthProvider = Provider<DeviceAuth>((ref) => LocalDeviceAuth());
