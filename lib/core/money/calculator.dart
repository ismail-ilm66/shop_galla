import 'package:meta/meta.dart';

import 'fixed_point.dart';
import 'money.dart';

/// Keypad input buffer with + − × (brief §7.1 Add entry).
///
/// Works only on integers (paisa). `×` multiplies by a plain decimal factor
/// (e.g. 250 × 1.5), rounding half away from zero to the paisa.
@immutable
class CalcBuffer {
  const CalcBuffer([this.text = '']);

  final String text;

  static const _ops = {'+', '−', '×'};
  static const int maxDigits = 11;

  bool get isEmpty => text.isEmpty;
  bool get hasOperator =>
      text.runes.any((r) => _ops.contains(String.fromCharCode(r)));

  CalcBuffer press(String key) {
    switch (key) {
      case 'C':
        return const CalcBuffer();
      case '⌫':
        if (text.isEmpty) return this;
        final runes = text.runes.toList()..removeLast();
        return CalcBuffer(String.fromCharCodes(runes));
      case '=':
        final v = evaluate();
        return CalcBuffer(v == null || v <= 0 ? '' : _plain(v));
      case '+' || '−' || '×':
        if (text.isEmpty) return this;
        final last = text[text.length - 1];
        if (_ops.contains(last) || last == '.') {
          return CalcBuffer(text.substring(0, text.length - 1) + key);
        }
        return CalcBuffer(text + key);
      case '.':
        final cur = _currentNumber();
        if (cur.contains('.')) return this;
        return CalcBuffer(text + (cur.isEmpty ? '0.' : '.'));
      default:
        if (!RegExp(r'^\d+$').hasMatch(key)) return this;
        final cur = _currentNumber();
        final dot = cur.indexOf('.');
        if (dot >= 0 && cur.length - dot - 1 + key.length > Paisa.scale) {
          return this;
        }
        if (dot < 0 && cur.length + key.length > maxDigits) return this;
        if (cur == '0' && dot < 0) {
          // Replace a leading zero ("0" then "5" → "5"); "00" on empty does nothing.
          if (RegExp(r'^0+$').hasMatch(key)) return this;
          return CalcBuffer(text.substring(0, text.length - 1) + key);
        }
        if (cur.isEmpty && RegExp(r'^0+$').hasMatch(key)) {
          return CalcBuffer('${text}0');
        }
        return CalcBuffer(text + key);
    }
  }

  String _currentNumber() {
    var i = text.length;
    while (i > 0 && !_ops.contains(text[i - 1])) {
      i--;
    }
    return text.substring(i);
  }

  /// The value in paisa, or null if the expression is empty or invalid.
  /// A trailing operator is ignored ("1200+" = 1200).
  int? evaluate() {
    var s = text;
    while (s.isNotEmpty && _ops.contains(s[s.length - 1])) {
      s = s.substring(0, s.length - 1);
    }
    if (s.isEmpty) return null;
    // Split into terms by + and −, each term a product of factors.
    final terms = <(int sign, String expr)>[];
    var sign = 1;
    var start = 0;
    for (var i = 0; i < s.length; i++) {
      final c = s[i];
      if (c == '+' || c == '−') {
        terms.add((sign, s.substring(start, i)));
        sign = c == '+' ? 1 : -1;
        start = i + 1;
      }
    }
    terms.add((sign, s.substring(start)));
    var total = 0;
    for (final (sg, expr) in terms) {
      final factors = expr.split('×');
      final first = FixedPoint.parse(factors.first, Paisa.scale);
      if (first == null) return null;
      var value = first;
      for (final f in factors.skip(1)) {
        // factor with up to 3 decimals, as an integer scaled by 1000
        final m = FixedPoint.parse(f, 3, round: true);
        if (m == null) return null;
        value = _mulRound(value, m, 1000);
      }
      total += sg * value;
    }
    return total;
  }

  static int _mulRound(int a, int b, int div) {
    final p = a * b;
    final q = p ~/ div;
    final r = (p.remainder(div) * 2).abs();
    if (r < div) return q;
    return p < 0 ? q - 1 : q + 1;
  }

  static String _plain(int minor) {
    final whole = minor ~/ Paisa.perUnit;
    final frac = minor % Paisa.perUnit;
    if (frac == 0) return '$whole';
    final f = frac.toString().padLeft(2, '0').replaceFirst(RegExp(r'0$'), '');
    return '$whole.$f';
  }

  /// Starts a buffer showing [minor] (for editing an existing amount).
  factory CalcBuffer.fromMinor(int minor) =>
      minor <= 0 ? const CalcBuffer() : CalcBuffer(_plain(minor));

  @override
  bool operator ==(Object other) => other is CalcBuffer && other.text == text;

  @override
  int get hashCode => text.hashCode;
}
