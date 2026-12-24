/// Quantities are stored in thousandths (2.5 kg = 2500).
const qtyScale = 1000;

/// 48000 → "48", 2500 → "2.5", 1250 → "1.25", 333 → "0.333".
String qtyText(int thousandths) {
  final whole = thousandths ~/ qtyScale;
  final frac = (thousandths % qtyScale).abs();
  if (frac == 0) return '$whole';
  final f = frac.toString().padLeft(3, '0').replaceFirst(RegExp(r'0+$'), '');
  return '$whole.$f';
}
