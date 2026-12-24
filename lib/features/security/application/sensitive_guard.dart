import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../presentation/pin_flows.dart';
import 'app_lock.dart';

/// Asks for the PIN / fingerprint before a sensitive action (delete) when
/// App lock is on (brief §7.8 #36).
abstract interface class SensitiveGuard {
  /// True when the PIN will be asked.
  bool get lockOn;

  /// True when the action may go ahead.
  Future<bool> confirm(BuildContext context);
}

class _LockGuard implements SensitiveGuard {
  const _LockGuard(this.ref);

  final Ref ref;

  @override
  bool get lockOn => ref.read(appLockProvider).enabled;

  @override
  Future<bool> confirm(BuildContext context) => confirmPin(context);
}

final sensitiveGuardProvider = Provider<SensitiveGuard>(_LockGuard.new);
