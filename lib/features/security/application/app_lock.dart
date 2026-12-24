import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../core/lifecycle/system_screens.dart';
import '../data/device_auth.dart';
import '../data/pin_hasher.dart';

export '../data/device_auth.dart' show BiometricKind;

/// What happened to a PIN attempt.
enum PinResult { unlocked, wrong, pausedForNow }

@immutable
class AppLockState {
  const AppLockState({
    this.enabled = false,
    this.locked = false,
    this.biometric = false,
    this.biometricKind,
    this.lockAfter = const Duration(seconds: 30),
    this.failures = 0,
    this.pausedUntil,
  });

  final bool enabled;

  /// The lock screen is up.
  final bool locked;

  /// Fingerprint unlock is on (and possible on this phone).
  final bool biometric;

  /// What this phone offers; null when it has no biometrics set up.
  final BiometricKind? biometricKind;
  bool get biometricAvailable => biometricKind != null;

  final Duration lockAfter;

  /// Wrong PINs in a row.
  final int failures;

  /// No PIN entry until then (after repeated misses).
  final DateTime? pausedUntil;

  AppLockState copyWith({
    bool? enabled,
    bool? locked,
    bool? biometric,
    BiometricKind? Function()? biometricKind,
    Duration? lockAfter,
    int? failures,
    DateTime? Function()? pausedUntil,
  }) => AppLockState(
    enabled: enabled ?? this.enabled,
    locked: locked ?? this.locked,
    biometric: biometric ?? this.biometric,
    biometricKind: biometricKind == null ? this.biometricKind : biometricKind(),
    lockAfter: lockAfter ?? this.lockAfter,
    failures: failures ?? this.failures,
    pausedUntil: pausedUntil == null ? this.pausedUntil : pausedUntil(),
  );
}

/// App lock (brief §7.8 #24): a 4-digit PIN plus fingerprint. Locks on a
/// cold start and when the shopkeeper comes back after [lockAfter] away,
/// but not from system screens Galla opened itself (share sheet, gallery).
class AppLock extends Notifier<AppLockState> {
  DateTime? _leftAt;

  static const pinLength = 4;

  /// Wrong PINs allowed before entry pauses (30 s, doubling to 15 min).
  static const freeTries = 5;
  static const maxPause = Duration(minutes: 15);

  static const lockAfterChoices = [
    Duration.zero,
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 5),
  ];

  /// PBKDF2 rounds for new PINs (tests use fewer).
  @visibleForTesting
  static int rounds = PinHasher.iterations;

  @override
  AppLockState build() {
    final prefs = ref.read(appPrefsProvider);
    final enabled = (prefs[PrefKeys.lockPin] ?? '').isNotEmpty;
    final until = int.tryParse(prefs[PrefKeys.lockUntil] ?? '') ?? 0;
    // A wiped or restored phone: follow the stored PIN.
    ref.listen(appPrefsProvider.select((p) => p[PrefKeys.lockPin] ?? ''), (
      _,
      pin,
    ) {
      if (pin.isEmpty && state.enabled) {
        state = state.copyWith(enabled: false, locked: false, biometric: false);
      }
    });
    unawaited(_loadBiometrics(prefs.flag(PrefKeys.lockBiometric)));
    return AppLockState(
      enabled: enabled,
      locked: enabled,
      lockAfter: Duration(
        seconds: int.tryParse(prefs[PrefKeys.lockAfter] ?? '') ?? 30,
      ),
      failures: int.tryParse(prefs[PrefKeys.lockFailures] ?? '') ?? 0,
      pausedUntil: until == 0
          ? null
          : DateTime.fromMillisecondsSinceEpoch(until),
    );
  }

  DeviceAuth get _device => ref.read(deviceAuthProvider);
  AppPrefsNotifier get _prefs => ref.read(appPrefsProvider.notifier);

  Future<void> _loadBiometrics(bool on) async {
    final kind = await _device.biometrics();
    if (!ref.mounted) return;
    state = state.copyWith(
      biometricKind: () => kind,
      biometric: kind != null && on,
    );
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────

  void backgrounded([DateTime? now]) {
    if (!state.enabled || state.locked) return;
    if (SystemScreens.isOwnTrip(now)) return;
    _leftAt = now ?? DateTime.now();
  }

  void foregrounded([DateTime? now]) {
    final left = _leftAt;
    _leftAt = null;
    if (!state.enabled || state.locked || left == null) return;
    if (SystemScreens.isOwnTrip(now)) return;
    if ((now ?? DateTime.now()).difference(left) >= state.lockAfter) {
      state = state.copyWith(locked: true);
    }
  }

  // ── Unlocking ─────────────────────────────────────────────────────────

  Future<PinResult> enterPin(String pin, [DateTime? now]) async {
    final at = now ?? DateTime.now();
    final paused = state.pausedUntil;
    if (paused != null && at.isBefore(paused)) return PinResult.pausedForNow;
    if (await checkPin(pin)) {
      await _setFailures(0, null);
      state = state.copyWith(locked: false);
      return PinResult.unlocked;
    }
    final failures = state.failures + 1;
    DateTime? until;
    if (failures >= freeTries) {
      final pause = Duration(
        seconds: 30 * pow(2, failures - freeTries).toInt(),
      );
      until = at.add(pause > maxPause ? maxPause : pause);
    }
    await _setFailures(failures, until);
    return until == null ? PinResult.wrong : PinResult.pausedForNow;
  }

  Future<bool> unlockWithBiometrics(String reason) async {
    if (!state.biometric) return false;
    final ok = await _device.authenticate(reason, biometricOnly: true);
    if (ok) {
      await _setFailures(0, null);
      state = state.copyWith(locked: false);
    }
    return ok;
  }

  /// Forgot PIN: the phone's own screen lock (or fingerprint) proves it is
  /// the owner; the app lock goes off and a new PIN can be set.
  Future<bool> resetWithPhoneLock(String reason) async {
    final ok = await _device.authenticate(reason, biometricOnly: false);
    if (ok) await disable();
    return ok;
  }

  /// Checks a PIN without changing the lock (before delete, turning off).
  Future<bool> checkPin(String pin) async {
    final stored = ref.read(appPrefsProvider)[PrefKeys.lockPin] ?? '';
    return stored.isNotEmpty && await PinHasher.verify(pin, stored);
  }

  /// Fingerprint check that doesn't touch the lock (before delete).
  Future<bool> confirmWithBiometrics(String reason) async =>
      state.biometric &&
      await _device.authenticate(reason, biometricOnly: true);

  Future<void> _setFailures(int failures, DateTime? until) async {
    await _prefs.set(PrefKeys.lockFailures, '$failures');
    await _prefs.set(
      PrefKeys.lockUntil,
      '${until?.millisecondsSinceEpoch ?? 0}',
    );
    state = state.copyWith(failures: failures, pausedUntil: () => until);
  }

  // ── Settings ──────────────────────────────────────────────────────────

  /// Turns the lock on (or changes the PIN). Doesn't lock right away.
  Future<void> setPin(String pin) async {
    assert(pin.length == pinLength);
    await _prefs.set(
      PrefKeys.lockPin,
      await PinHasher.hash(pin, rounds: rounds),
    );
    await _setFailures(0, null);
    state = state.copyWith(enabled: true, locked: false);
  }

  Future<void> disable() async {
    await _prefs.set(PrefKeys.lockPin, null);
    await _prefs.set(PrefKeys.lockBiometric, null);
    await _setFailures(0, null);
    state = state.copyWith(enabled: false, locked: false, biometric: false);
  }

  /// Turning fingerprint on takes one good scan, so it's never on without
  /// a finger that works. Returns whether it ended up on.
  Future<bool> setBiometric(bool on, {required String reason}) async {
    if (on) {
      if (!state.biometricAvailable) return false;
      if (!await _device.authenticate(reason, biometricOnly: true)) {
        return false;
      }
    }
    await _prefs.setFlag(PrefKeys.lockBiometric, on);
    state = state.copyWith(biometric: on);
    return on;
  }

  Future<void> setLockAfter(Duration after) async {
    await _prefs.set(PrefKeys.lockAfter, '${after.inSeconds}');
    state = state.copyWith(lockAfter: after);
  }
}

final appLockProvider = NotifierProvider<AppLock, AppLockState>(AppLock.new);
