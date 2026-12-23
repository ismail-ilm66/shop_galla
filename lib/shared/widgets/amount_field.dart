import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/money/fixed_point.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';

/// Text field for a money amount; reports integer paisa (null when empty).
class AmountField extends StatefulWidget {
  const AmountField({
    super.key,
    required this.onChanged,
    this.initial,
    this.symbol,
    this.hint,
    this.autofocus = false,
  });

  final ValueChanged<int?> onChanged;
  final int? initial;
  final String? symbol;
  final String? hint;
  final bool autofocus;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  late final _c = TextEditingController(
    text: widget.initial == null || widget.initial == 0
        ? ''
        : MoneyFormat.plain(widget.initial!),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _c,
      autofocus: widget.autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,٠-٩۰-۹]')),
        LengthLimitingTextInputFormatter(14),
      ],
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        hintText: widget.hint ?? '0',
        prefixText: widget.symbol == null ? null : '${widget.symbol} ',
      ),
      onChanged: (v) => widget.onChanged(
        v.trim().isEmpty ? null : FixedPoint.parse(v, Paisa.scale, round: true),
      ),
    );
  }
}
