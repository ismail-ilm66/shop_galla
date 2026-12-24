import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/toast.dart';
import '../application/app_lock.dart';
import 'pin_pad.dart';

/// Set (or change) the PIN: enter it, then once more. True when saved.
Future<bool> setUpPin(BuildContext context, WidgetRef ref) async {
  final pin = await Navigator.of(context, rootNavigator: true).push<String>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const _PinSetupScreen(),
    ),
  );
  if (pin == null) return false;
  await ref.read(appLockProvider.notifier).setPin(pin);
  if (context.mounted) showToast(context, context.l10n.appLockOnToast);
  return true;
}

class _PinSetupScreen extends StatefulWidget {
  const _PinSetupScreen();

  @override
  State<_PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<_PinSetupScreen> {
  String? _first;
  String? _message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appLock)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Text(
                _first == null ? l10n.setPinTitle : l10n.confirmPinTitle,
                key: const Key('pinSetupTitle'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                _message ?? l10n.setPinSub,
                style: TextStyle(
                  color: _message == null ? AppColors.muted : AppColors.red,
                ),
              ),
              const SizedBox(height: 32),
              PinPad(
                key: ValueKey(_first == null),
                onDone: (pin) async {
                  if (_first == null) {
                    setState(() {
                      _first = pin;
                      _message = null;
                    });
                    return true;
                  }
                  if (pin == _first) {
                    Navigator.pop(context, pin);
                    return true;
                  }
                  setState(() {
                    _first = null;
                    _message = l10n.pinsDontMatch;
                  });
                  return false;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for the PIN (or fingerprint) before a sensitive action. True when
/// the right one was given.
Future<bool> confirmPin(BuildContext context, {String? title}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final lock = container.read(appLockProvider);
  if (!lock.enabled) return true;
  final l10n = context.l10n;
  if (lock.biometric &&
      await container
          .read(appLockProvider.notifier)
          .confirmWithBiometrics(l10n.fingerprintReason)) {
    return true;
  }
  if (!context.mounted) return false;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PinCheckSheet(title: title ?? l10n.enterPinToContinue),
  );
  return ok ?? false;
}

class _PinCheckSheet extends ConsumerStatefulWidget {
  const _PinCheckSheet({required this.title});

  final String title;

  @override
  ConsumerState<_PinCheckSheet> createState() => _PinCheckSheetState();
}

class _PinCheckSheetState extends ConsumerState<_PinCheckSheet> {
  String? _message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lock = ref.watch(appLockProvider);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            SizedBox(
              height: 20,
              child: _message == null
                  ? null
                  : Text(
                      _message!,
                      key: const Key('pinCheckMessage'),
                      style: const TextStyle(color: AppColors.red),
                    ),
            ),
            const SizedBox(height: 16),
            PinPad(
              onDone: (pin) async {
                final ok = await ref
                    .read(appLockProvider.notifier)
                    .checkPin(pin);
                if (!context.mounted) return ok;
                if (ok) {
                  Navigator.pop(context, true);
                } else {
                  setState(() => _message = l10n.wrongPin);
                }
                return ok;
              },
              onBiometric: lock.biometric
                  ? () async {
                      final ok = await ref
                          .read(appLockProvider.notifier)
                          .confirmWithBiometrics(l10n.fingerprintReason);
                      if (ok && context.mounted) Navigator.pop(context, true);
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// The App lock switch (More, onboarding, settings): on sets a PIN, off
/// asks for the current one first.
Future<void> toggleAppLock(
  BuildContext context,
  WidgetRef ref, {
  required bool on,
}) async {
  if (on) {
    await setUpPin(context, ref);
    return;
  }
  if (!await confirmPin(context)) return;
  await ref.read(appLockProvider.notifier).disable();
}
