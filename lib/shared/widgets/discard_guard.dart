import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';

/// Back on a form with unsaved input asks "Discard this entry?" (brief §5.3).
class DiscardGuard extends StatelessWidget {
  const DiscardGuard({
    super.key,
    required this.dirty,
    required this.child,
    this.entry = true,
  });

  /// True when something was typed that would be lost.
  final bool dirty;
  final Widget child;

  /// "Discard this entry?" (amount forms) vs "Discard changes?".
  final bool entry;

  static Future<bool> confirm(BuildContext context, {bool entry = true}) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(entry ? l10n.discardEntryTitle : l10n.discardChangesTitle),
        content: Text(entry ? l10n.discardEntryBody : l10n.discardChangesBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.keepEditing),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirm(context, entry: entry) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: child,
    );
  }
}
