import 'package:flutter/material.dart';

/// Short floating message; replaces any message already showing.
void showToast(
  BuildContext context,
  String message, {
  Duration duration = const Duration(seconds: 2),
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        // Flutter keeps a snackbar with an action up until tapped unless
        // told otherwise; Undo here lasts only its window.
        persist: false,
        content: Text(message),
        duration: duration,
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
}
