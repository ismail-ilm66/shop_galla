import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Asks for the PIN / fingerprint before a sensitive action (delete) when
/// App lock is on (brief §7.8 #36). App lock itself lands later; until then
/// nothing is locked.
abstract interface class SensitiveGuard {
  /// True when the PIN will be asked.
  bool get lockOn;

  /// True when the action may go ahead.
  Future<bool> confirm(BuildContext context);
}

class _NoLock implements SensitiveGuard {
  const _NoLock();

  @override
  bool get lockOn => false;

  @override
  Future<bool> confirm(BuildContext context) async => true;
}

final sensitiveGuardProvider = Provider<SensitiveGuard>(
  (ref) => const _NoLock(),
);
