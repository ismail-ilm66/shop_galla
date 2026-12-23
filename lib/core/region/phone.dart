/// Phone numbers are stored in E.164 ("+923014455812", brief §10.3).
abstract final class Phone {
  /// Normalises user / contact input to E.164 using [dialCode] ("92") for
  /// local numbers. Returns null when there are too few digits.
  static String? toE164(String input, String dialCode) {
    var s = _asciiDigits(input).replaceAll(RegExp(r'[^\d+]'), '');
    if (s.isEmpty) return null;
    if (s.startsWith('00')) s = '+${s.substring(2)}';
    if (!s.startsWith('+')) {
      if (s.startsWith(dialCode) && s.length > dialCode.length + 8) {
        s = '+$s';
      } else {
        s = '+$dialCode${s.replaceFirst(RegExp(r'^0+'), '')}';
      }
    }
    final digits = s.substring(1).replaceAll('+', '');
    if (digits.length < 8 || digits.length > 15) return null;
    return '+$digits';
  }

  /// Digits only, without '+': the WhatsApp jid / wa.me form.
  static String waDigits(String e164) => e164.replaceAll(RegExp(r'\D'), '');

  /// Local display: "+923014455812" with dial code 92 → "0301 4455812".
  static String display(String e164, String dialCode) {
    final prefix = '+$dialCode';
    if (!e164.startsWith(prefix)) return e164;
    final local = '0${e164.substring(prefix.length)}';
    if (local.length == 11) {
      return '${local.substring(0, 4)} ${local.substring(4)}';
    }
    return local;
  }

  static String _asciiDigits(String s) {
    final out = StringBuffer();
    for (final r in s.runes) {
      if (r >= 0x06F0 && r <= 0x06F9) {
        out.writeCharCode(0x30 + r - 0x06F0);
      } else if (r >= 0x0660 && r <= 0x0669) {
        out.writeCharCode(0x30 + r - 0x0660);
      } else if (r >= 0x0966 && r <= 0x096F) {
        out.writeCharCode(0x30 + r - 0x0966);
      } else if (r >= 0x09E6 && r <= 0x09EF) {
        out.writeCharCode(0x30 + r - 0x09E6);
      } else {
        out.writeCharCode(r);
      }
    }
    return out.toString();
  }
}
