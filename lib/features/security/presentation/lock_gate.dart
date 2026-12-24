import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/prefs.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../backup/application/backup_controller.dart';
import '../application/app_lock.dart';
import 'pin_pad.dart';

/// Over the whole app: the lock screen on a cold start and after time
/// away, and a cover in the app switcher so balances don't show there.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> {
  late final AppLifecycleListener _lifecycle;
  bool _covered = false;

  AppLock get _lock => ref.read(appLockProvider.notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: () => _cover(true),
      onHide: () => _lock.backgrounded(),
      onShow: () => _lock.foregrounded(),
      onResume: () => _cover(false),
    );
  }

  void _cover(bool on) {
    final want = on && ref.read(appLockProvider).enabled;
    if (want != _covered) setState(() => _covered = want);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(appLockProvider.select((s) => s.locked));
    return Stack(
      children: [
        // Kept alive underneath, so unlocking lands where the user was.
        ExcludeFocus(excluding: locked, child: widget.child),
        if (locked) const LockScreen(key: Key('lockScreen')),
        if (_covered && !locked)
          const Positioned.fill(
            child: ColoredBox(
              key: Key('privacyCover'),
              color: AppColors.indigo,
            ),
          ),
      ],
    );
  }
}

/// Canvas AppLock: shop name, four dots, number pad with fingerprint,
/// "Forgot PIN?".
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  String? _message;
  Timer? _tick;
  bool _offered = false;

  AppLock get _lock => ref.read(appLockProvider.notifier);

  @override
  void initState() {
    super.initState();
    _startTicking();
    // Offer the fingerprint straight away, once; on a cold start the
    // phone's answer may come a moment later.
    WidgetsBinding.instance.addPostFrameCallback((_) => _offer());
    ref.listenManual(
      appLockProvider.select((s) => s.biometric),
      (_, on) => on ? _offer() : null,
    );
  }

  void _offer() {
    if (_offered || !mounted || !ref.read(appLockProvider).biometric) return;
    _offered = true;
    _biometrics();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  bool get _paused {
    final until = ref.read(appLockProvider).pausedUntil;
    return until != null && DateTime.now().isBefore(until);
  }

  void _startTicking() {
    _tick?.cancel();
    if (!_paused) return;
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() {});
      if (!_paused) t.cancel();
    });
  }

  Future<void> _biometrics() async {
    if (!mounted || !ref.read(appLockProvider).biometric) return;
    await _lock.unlockWithBiometrics(context.l10n.unlockReason);
  }

  Future<bool> _pin(String pin) async {
    final l10n = context.l10n;
    final result = await _lock.enterPin(pin);
    if (!mounted) return true;
    switch (result) {
      case PinResult.unlocked:
        return true;
      case PinResult.wrong:
        setState(() => _message = l10n.wrongPin);
        return false;
      case PinResult.pausedForNow:
        setState(() => _message = null);
        _startTicking();
        return false;
    }
  }

  /// Brief §7.8 #24: reset with the Google account used for backup;
  /// without one, the phone's own screen lock proves it's the owner.
  Future<void> _forgot() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    void say(String text) =>
        messenger?.showSnackBar(SnackBar(content: Text(text)));
    final account = _googleAccount;
    if (account == null) {
      if (await _lock.resetWithPhoneLock(l10n.resetPinReason)) {
        say(l10n.lockTurnedOff);
      }
      return;
    }
    try {
      final email = await ref.read(cloudBackupStoreProvider).connect();
      if (email.toLowerCase() == account.toLowerCase()) {
        await _lock.disable();
        say(l10n.lockTurnedOff);
      } else {
        say(l10n.wrongGoogleAccount);
      }
    } on Object {
      say(l10n.connectFailed);
    }
  }

  String? get _googleAccount {
    if (!ref.read(cloudBackupStoreProvider).available) return null;
    return ref.read(backupStatusProvider).account;
  }

  String _remaining() {
    final left = ref
        .read(appLockProvider)
        .pausedUntil!
        .difference(DateTime.now());
    final s = left.inSeconds + 1;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lock = ref.watch(appLockProvider);
    final shop = ref.watch(currentBusinessProvider).value?.name;
    ref.watch(backupStatusProvider.select((s) => s.account));
    final paused = _paused;
    final message = paused ? l10n.pinPaused(_remaining()) : _message;
    return Positioned.fill(
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Material(
          color: AppColors.indigo,
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 48, 28, 16),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.lock_outline_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          shop == null || shop.isEmpty ? l10n.appName : shop,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: AppFonts.display,
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.enterYourPin,
                          style: const TextStyle(
                            color: Color(0xFFC3C9E6),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Expanded(
                          child: PinPad(
                            dark: true,
                            spread: true,
                            enabled: !paused,
                            onDone: _pin,
                            onBiometric: lock.biometric ? _biometrics : null,
                          ),
                        ),
                        SizedBox(
                          height: 22,
                          child: message == null
                              ? null
                              : Text(
                                  message,
                                  key: const Key('lockMessage'),
                                  style: const TextStyle(
                                    color: Color(0xFFFFB4A8),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                        TextButton(
                          key: const Key('lockForgot'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFC3C9E6),
                          ),
                          onPressed: _forgot,
                          child: Text(
                            _googleAccount == null
                                ? l10n.forgotPinPhone
                                : l10n.forgotPinGoogle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
