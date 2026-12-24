/// Turning what the recognizer heard into plain Roman words (brief §9.3 #5):
/// digits of every script to 0–9, Urdu and Hindi script to Roman letters,
/// and a sound key so spellings of one word meet ("chaar" / "char",
/// "pandrah" / "pandra", "cheeni" / "chini").
library;

/// Arabic-Indic, Persian, Devanagari and Bengali digits to 0–9.
String asciiDigits(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r >= 0x0660 && r <= 0x0669) {
      b.writeCharCode(0x30 + r - 0x0660);
    } else if (r >= 0x06F0 && r <= 0x06F9) {
      b.writeCharCode(0x30 + r - 0x06F0);
    } else if (r >= 0x0966 && r <= 0x096F) {
      b.writeCharCode(0x30 + r - 0x0966);
    } else if (r >= 0x09E6 && r <= 0x09EF) {
      b.writeCharCode(0x30 + r - 0x09E6);
    } else {
      b.writeCharCode(r);
    }
  }
  return b.toString();
}

bool isLatin(String w) => !RegExp(r'[^\x00-\x7F½¼¾]').hasMatch(w);

const _urdu = {
  'ا': 'a',
  'آ': 'aa',
  'أ': 'a',
  'ب': 'b',
  'پ': 'p',
  'ت': 't',
  'ٹ': 't',
  'ث': 's',
  'ج': 'j',
  'چ': 'ch',
  'ح': 'h',
  'خ': 'kh',
  'د': 'd',
  'ڈ': 'd',
  'ذ': 'z',
  'ر': 'r',
  'ڑ': 'r',
  'ز': 'z',
  'ژ': 'zh',
  'س': 's',
  'ش': 'sh',
  'ص': 's',
  'ض': 'z',
  'ط': 't',
  'ظ': 'z',
  'ع': 'a',
  'غ': 'gh',
  'ف': 'f',
  'ق': 'q',
  'ک': 'k',
  'ك': 'k',
  'گ': 'g',
  'ل': 'l',
  'م': 'm',
  'ن': 'n',
  'ں': 'n',
  'و': 'o',
  'ؤ': 'o',
  'ہ': 'h',
  'ه': 'h',
  'ۂ': 'h',
  'ھ': 'h',
  'ء': '',
  'ی': 'i',
  'ي': 'i',
  'ى': 'i',
  'ے': 'e',
  'ۓ': 'e',
  'ئ': 'i',
  'ۃ': 'a',
  'ة': 'a',
  '\u064E': 'a',
  '\u0650': 'i',
  '\u064F': 'u',
};

String _urduWord(String w) {
  final chars = w.split('');
  final b = StringBuffer();
  for (var i = 0; i < chars.length; i++) {
    final c = chars[i];
    final last = i == chars.length - 1;
    if (c == 'و' && i == 0) {
      b.write('v');
    } else if ((c == 'ہ' || c == 'ه') && last && i > 0) {
      b.write('a');
    } else {
      b.write(_urdu[c] ?? '');
    }
  }
  return b.toString();
}

const _consonants = {
  'क': 'k',
  'ख': 'kh',
  'ग': 'g',
  'घ': 'gh',
  'ङ': 'n',
  'च': 'ch',
  'छ': 'chh',
  'ज': 'j',
  'झ': 'jh',
  'ञ': 'n',
  'ट': 't',
  'ठ': 'th',
  'ड': 'd',
  'ढ': 'dh',
  'ण': 'n',
  'त': 't',
  'थ': 'th',
  'द': 'd',
  'ध': 'dh',
  'न': 'n',
  'प': 'p',
  'फ': 'ph',
  'ब': 'b',
  'भ': 'bh',
  'म': 'm',
  'य': 'y',
  'र': 'r',
  'ल': 'l',
  'व': 'v',
  'श': 'sh',
  'ष': 'sh',
  'स': 's',
  'ह': 'h',
  'क़': 'q',
  'ख़': 'kh',
  'ग़': 'g',
  'ज़': 'z',
  'ड़': 'r',
  'ढ़': 'rh',
  'फ़': 'f',
};

const _nuktaBase = {
  'क': 'क़',
  'ख': 'ख़',
  'ग': 'ग़',
  'ज': 'ज़',
  'ड': 'ड़',
  'ढ': 'ढ़',
  'फ': 'फ़',
};

const _vowels = {
  'अ': 'a',
  'आ': 'aa',
  'इ': 'i',
  'ई': 'ee',
  'उ': 'u',
  'ऊ': 'oo',
  'ए': 'e',
  'ऐ': 'ai',
  'ओ': 'o',
  'औ': 'au',
  'ऋ': 'ri',
};

const _matras = {
  'ा': 'aa',
  'ि': 'i',
  'ी': 'ee',
  'ु': 'u',
  'ू': 'oo',
  'े': 'e',
  'ै': 'ai',
  'ो': 'o',
  'ौ': 'au',
  'ृ': 'ri',
};

String _hindiWord(String w) {
  final chars = w.split('');
  final b = StringBuffer();
  for (var i = 0; i < chars.length; i++) {
    var c = chars[i];
    if (i + 1 < chars.length && chars[i + 1] == '़' && _nuktaBase[c] != null) {
      c = _nuktaBase[c]!;
      i++;
    }
    final cons = _consonants[c];
    if (cons != null) {
      b.write(cons);
      final next = i + 1 < chars.length ? chars[i + 1] : null;
      final atEnd =
          next == null || (next == 'ं' || next == 'ँ') && i + 2 >= chars.length;
      if (next != null && _matras.containsKey(next)) continue;
      if (next == '्') {
        i++;
        continue;
      }
      // The sounded "a" after a consonant, dropped at the word's end.
      if (!atEnd) b.write('a');
      continue;
    }
    if (_vowels[c] != null) {
      b.write(_vowels[c]);
    } else if (_matras[c] != null) {
      b.write(_matras[c]);
    } else if (c == 'ं' || c == 'ँ') {
      b.write('n');
    } else if (c == 'ः') {
      b.write('h');
    }
  }
  return b.toString();
}

/// One word in Roman letters (Urdu and Hindi script spelled out).
String romanWord(String w) {
  if (isLatin(w)) return w.toLowerCase();
  if (RegExp(r'[\u0900-\u097F]').hasMatch(w)) return _hindiWord(w);
  if (RegExp(r'[\u0600-\u06FF]').hasMatch(w)) return _urduWord(w);
  return w.toLowerCase();
}

/// A sound key: spellings of one word come out the same.
String soundKey(String word) {
  var s = romanWord(word).replaceAll(RegExp('[^a-z]'), '');
  s = s
      .replaceAll('ee', 'i')
      .replaceAll('oo', 'u')
      .replaceAll('w', 'v')
      .replaceAll('q', 'k')
      .replaceAllMapped(RegExp(r'(.)\1+'), (m) => m[1]!);
  if (s.length > 3 && s.endsWith('h') && 'aeiou'.contains(s[s.length - 2])) {
    s = s.substring(0, s.length - 1);
  }
  return s;
}

/// The consonants only (Urdu script leaves most vowels out, and an
/// opening ع / ا can be any vowel): "imran" and "amran" → "_mrn".
String skeleton(String key) {
  if (key.isEmpty) return key;
  final rest = key.replaceAll(RegExp('[aeiouy]'), '');
  return 'aeiou'.contains(key[0]) ? '_$rest' : rest;
}

/// 0–1: how alike two words or names sound.
double similarity(String a, String b) {
  final x = a.split(' ').map(soundKey).join();
  final y = b.split(' ').map(soundKey).join();
  if (x.isEmpty || y.isEmpty) return 0;
  if (x == y) return 1;
  final full = 1 - _lev(x, y) / (x.length > y.length ? x.length : y.length);
  // Consonants alone only for Urdu / Hindi script, which leaves vowels
  // out; Roman "cheeni" and "chana" must stay apart.
  if (isLatin(a) && isLatin(b)) return full;
  final sx = skeleton(x);
  final sy = skeleton(y);
  final bones = sx.isEmpty || sy.isEmpty
      ? 0.0
      : (1 - _lev(sx, sy) / (sx.length > sy.length ? sx.length : sy.length)) *
            0.95;
  return full > bones ? full : bones;
}

int _lev(String a, String b) {
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      final del = prev[j] + 1;
      final ins = cur[j - 1] + 1;
      final sub = prev[j - 1] + cost;
      cur[j] = del < ins ? (del < sub ? del : sub) : (ins < sub ? ins : sub);
    }
    prev = cur;
  }
  return prev[b.length];
}
