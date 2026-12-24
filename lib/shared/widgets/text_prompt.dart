import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';

/// A one-field dialog; returns the trimmed text, or null when cancelled
/// (or empty, unless [allowEmpty]: then "" means "cleared"). The dialog
/// owns its controller, so nothing is disposed while it is still animating
/// out.
Future<String?> showTextPrompt(
  BuildContext context, {
  required String title,
  String? hint,
  String? initial,
  String? saveLabel,
  int maxLength = 40,
  bool allowEmpty = false,
  TextCapitalization capitalization = TextCapitalization.words,
  Key? fieldKey,
  Key? saveKey,
}) async {
  final v = await showDialog<String>(
    context: context,
    builder: (context) => _TextPrompt(
      title: title,
      hint: hint,
      initial: initial,
      saveLabel: saveLabel,
      maxLength: maxLength,
      capitalization: capitalization,
      fieldKey: fieldKey,
      saveKey: saveKey,
    ),
  );
  final t = v?.trim();
  if (t == null) return null;
  return t.isEmpty && !allowEmpty ? null : t;
}

class _TextPrompt extends StatefulWidget {
  const _TextPrompt({
    required this.title,
    required this.hint,
    required this.initial,
    required this.saveLabel,
    required this.capitalization,
    required this.maxLength,
    required this.fieldKey,
    required this.saveKey,
  });

  final String title;
  final String? hint;
  final String? initial;
  final String? saveLabel;
  final TextCapitalization capitalization;
  final int maxLength;
  final Key? fieldKey;
  final Key? saveKey;

  @override
  State<_TextPrompt> createState() => _TextPromptState();
}

class _TextPromptState extends State<_TextPrompt> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: widget.fieldKey,
        controller: _c,
        autofocus: true,
        maxLength: widget.maxLength,
        textCapitalization: widget.capitalization,
        decoration: InputDecoration(hintText: widget.hint, counterText: ''),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: widget.saveKey,
          onPressed: () => Navigator.pop(context, _c.text),
          child: Text(widget.saveLabel ?? l10n.save),
        ),
      ],
    );
  }
}
