import 'script.dart';

/// What a spoken word means to the bill parser (brief §9.3 #3, #4).
sealed class Meaning {
  const Meaning();
}

/// A number word: 1–99, aadha (½), dedh (1½), dhai (2½), pauna (¾).
class Base extends Meaning {
  const Base(this.value, {this.english = false});
  final double value;

  /// English tens take a unit after them ("twenty five").
  final bool english;
}

/// sau (100), hazaar (1000), lakh.
class Mult extends Meaning {
  const Mult(this.value);
  final double value;
}

/// saadhe (+½), sawa (+¼), paune (−¼): change the next number.
class Mod extends Meaning {
  const Mod(this.delta);
  final double delta;
}

/// kilo, gram, paav (250 g), darjan (12 pieces)…: the line's unit and how
/// many of it one says.
class Unit extends Meaning {
  const Unit(this.unit, [this.factor = 1]);
  final String unit;
  final double factor;
}

/// rupay, rs: the number with it is the price.
class Price extends Meaning {
  const Price();
}

/// aur, phir, comma: a new item starts.
class Sep extends Meaning {
  const Sep();
}

/// ka, ki, wala…: says nothing about the item.
class Filler extends Meaning {
  const Filler();
}

const _ones = [
  'ek',
  'do',
  'teen',
  'chaar',
  'paanch',
  'chhe',
  'saat',
  'aath',
  'nau',
  'das', //
  'gyaarah', 'baarah', 'terah', 'chaudah', 'pandrah', 'solah', 'satrah',
  'athaarah', 'unnees', 'bees', 'ikkees', 'baais', 'teis', 'chaubees',
  'pachchees', 'chhabbees', 'sattaais', 'atthaais', 'untees', 'tees',
  'ikattees', 'battees', 'taintees', 'chauntees', 'paintees', 'chhattees',
  'saintees', 'adtees', 'untaalees', 'chaalees', 'iktaalees', 'bayaalees',
  'taintaalees', 'chavaalees', 'paintaalees', 'chhiyaalees', 'saintaalees',
  'adtaalees', 'unchaas', 'pachaas', 'ikyaavan', 'baavan', 'tirpan', 'chauvan',
  'pachpan', 'chhappan', 'sattaavan', 'atthaavan', 'unsath', 'saath', 'iksath',
  'baasath', 'tirsath', 'chausath', 'painsath', 'chhiyaasath', 'sarsath',
  'adsath', 'unhattar', 'sattar', 'ikhattar', 'bahattar', 'tihattar',
  'chauhattar', 'pachhattar', 'chhihattar', 'satattar', 'athattar', 'unaasi',
  'assi', 'ikyaasi', 'bayaasi', 'tiraasi', 'chauraasi', 'pachaasi',
  'chhiyaasi', 'sattaasi', 'atthaasi', 'navaasi', 'nabbe', 'ikyaanave',
  'baanave', 'tiraanave', 'chauraanave', 'pachaanave', 'chhiyaanave',
  'sattaanave', 'atthaanave', 'ninyaanave',
];

const _english = [
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
];

const _englishTens = {
  'twenty': 20.0,
  'thirty': 30.0,
  'forty': 40.0,
  'fifty': 50.0,
  'sixty': 60.0,
  'seventy': 70.0,
  'eighty': 80.0,
  'ninety': 90.0,
};

/// Spellings as recognizers write them, in Roman, Urdu and Hindi script.
final Map<String, Meaning> _words = {
  for (final (i, w) in _ones.indexed) w: Base(i + 1.0),
  for (final (i, w) in _english.indexed) w: Base(i + 1.0),
  for (final e in _englishTens.entries) e.key: Base(e.value, english: true),
  // Other spellings of 1–20.
  'char': const Base(4), 'panch': const Base(5), 'chay': const Base(6),
  'che': const Base(6), 'chheh': const Base(6), 'chah': const Base(6),
  'chha': const Base(6), 'sath': const Base(7), 'aat': const Base(8),
  'no': const Base(9), 'gyara': const Base(11), 'bara': const Base(12),
  'tera': const Base(13), 'chauda': const Base(14), 'pandra': const Base(15),
  'sola': const Base(16), 'satra': const Base(17), 'athara': const Base(18),
  'unnis': const Base(19), 'bis': const Base(20), 'pachees': const Base(25),
  'pachis': const Base(25), 'tis': const Base(30), 'chalis': const Base(40),
  'pachas': const Base(50), 'sattar': const Base(70), 'nabe': const Base(90),
  'ایک': const Base(1), 'دو': const Base(2), 'تین': const Base(3),
  'چار': const Base(4), 'پانچ': const Base(5), 'چھ': const Base(6),
  'سات': const Base(7), 'آٹھ': const Base(8), 'نو': const Base(9),
  'دس': const Base(10), 'گیارہ': const Base(11), 'بارہ': const Base(12),
  'تیرہ': const Base(13), 'چودہ': const Base(14), 'پندرہ': const Base(15),
  'سولہ': const Base(16), 'سترہ': const Base(17), 'اٹھارہ': const Base(18),
  'انیس': const Base(19), 'بیس': const Base(20), 'پچیس': const Base(25),
  'تیس': const Base(30), 'چالیس': const Base(40), 'پچاس': const Base(50),
  'ساٹھ': const Base(60), 'ستر': const Base(70), 'اسی': const Base(80),
  'نوے': const Base(90),
  'एक': const Base(1), 'दो': const Base(2), 'तीन': const Base(3),
  'चार': const Base(4), 'पांच': const Base(5), 'पाँच': const Base(5),
  'छह': const Base(6), 'छः': const Base(6), 'छे': const Base(6),
  'सात': const Base(7), 'आठ': const Base(8), 'नौ': const Base(9),
  'दस': const Base(10), 'ग्यारह': const Base(11), 'बारह': const Base(12),
  'तेरह': const Base(13), 'चौदह': const Base(14), 'पंद्रह': const Base(15),
  'पन्द्रह': const Base(15), 'सोलह': const Base(16), 'सत्रह': const Base(17),
  'अठारह': const Base(18), 'उन्नीस': const Base(19), 'बीस': const Base(20),
  'पच्चीस': const Base(25), 'तीस': const Base(30), 'चालीस': const Base(40),
  'पचास': const Base(50), 'साठ': const Base(60), 'सत्तर': const Base(70),
  'अस्सी': const Base(80), 'नब्बे': const Base(90),

  // Fractions.
  'aadha': const Base(0.5), 'adha': const Base(0.5), 'aadhi': const Base(0.5),
  'adhi': const Base(0.5), 'aadhe': const Base(0.5), 'half': const Base(0.5),
  'آدھا': const Base(0.5), 'آدھی': const Base(0.5), 'آدھے': const Base(0.5),
  'आधा': const Base(0.5), 'आधी': const Base(0.5), 'आधे': const Base(0.5),
  'dedh': const Base(1.5), 'derh': const Base(1.5), 'dendh': const Base(1.5),
  'ڈیڑھ': const Base(1.5), 'डेढ़': const Base(1.5), 'डेढ': const Base(1.5),
  'dhai': const Base(2.5), 'adhai': const Base(2.5), 'dhaai': const Base(2.5),
  'ڈھائی': const Base(2.5), 'अढ़ाई': const Base(2.5), 'ढाई': const Base(2.5),
  'pauna': const Base(0.75), 'pona': const Base(0.75),
  'پونا': const Base(0.75), 'पौना': const Base(0.75),
  'saadhe': const Mod(0.5), 'sadhe': const Mod(0.5), 'sade': const Mod(0.5),
  'saade': const Mod(0.5), 'ساڑھے': const Mod(0.5), 'साढ़े': const Mod(0.5),
  'साढे': const Mod(0.5),
  'sawa': const Mod(0.25), 'sava': const Mod(0.25), 'سوا': const Mod(0.25),
  'सवा': const Mod(0.25),
  'paune': const Mod(-0.25), 'pone': const Mod(-0.25),
  'پونے': const Mod(-0.25), 'पौने': const Mod(-0.25),

  // Hundreds and more.
  'sau': const Mult(100), 'so': const Mult(100), 'hundred': const Mult(100),
  'سو': const Mult(100), 'सौ': const Mult(100),
  'hazaar': const Mult(1000), 'hazar': const Mult(1000),
  'hajar': const Mult(1000), 'thousand': const Mult(1000),
  'ہزار': const Mult(1000), 'हज़ार': const Mult(1000), 'हजार': const Mult(1000),
  'lakh': const Mult(100000), 'lac': const Mult(100000),
  'لاکھ': const Mult(100000), 'लाख': const Mult(100000),

  // Units.
  'kilo': const Unit('kg'), 'kg': const Unit('kg'), 'kgs': const Unit('kg'),
  'kilogram': const Unit('kg'), 'kilu': const Unit('kg'),
  'کلو': const Unit('kg'), 'किलो': const Unit('kg'),
  'gram': const Unit('g'), 'grams': const Unit('g'), 'gm': const Unit('g'),
  'gms': const Unit('g'), 'g': const Unit('g'), 'garam': const Unit('g'),
  'گرام': const Unit('g'), 'ग्राम': const Unit('g'),
  'paav': const Unit('g', 250), 'pav': const Unit('g', 250),
  'pao': const Unit('g', 250), 'pau': const Unit('g', 250),
  'paw': const Unit('g', 250), 'پاؤ': const Unit('g', 250),
  'پاو': const Unit('g', 250), 'पाव': const Unit('g', 250),
  'litre': const Unit('litre'), 'liter': const Unit('litre'),
  'litres': const Unit('litre'), 'liters': const Unit('litre'),
  'ltr': const Unit('litre'), 'litar': const Unit('litre'),
  'لیٹر': const Unit('litre'), 'लीटर': const Unit('litre'),
  'ml': const Unit('ml'), 'millilitre': const Unit('ml'),
  'darjan': const Unit('piece', 12), 'darzan': const Unit('piece', 12),
  'dozen': const Unit('piece', 12), 'darjen': const Unit('piece', 12),
  'درجن': const Unit('piece', 12), 'दर्जन': const Unit('piece', 12),
  'piece': const Unit('piece'), 'pieces': const Unit('piece'),
  'pc': const Unit('piece'), 'pcs': const Unit('piece'),
  'adad': const Unit('piece'), 'dana': const Unit('piece'),
  'daana': const Unit('piece'), 'daane': const Unit('piece'),
  'nag': const Unit('piece'), 'عدد': const Unit('piece'),
  'دانہ': const Unit('piece'), 'नग': const Unit('piece'),
  'packet': const Unit('pack'), 'packets': const Unit('pack'),
  'pack': const Unit('pack'), 'paket': const Unit('pack'),
  'pakit': const Unit('pack'), 'پیکٹ': const Unit('pack'),
  'पैकेट': const Unit('pack'),
  'bottle': const Unit('bottle'), 'bottles': const Unit('bottle'),
  'botal': const Unit('bottle'), 'botel': const Unit('bottle'),
  'بوتل': const Unit('bottle'), 'बोतल': const Unit('bottle'),
  'bori': const Unit('bag'),
  'bag': const Unit('bag'),
  'bags': const Unit('bag'),
  'بوری': const Unit('bag'), 'बोरी': const Unit('bag'),
  'tin': const Unit('tin'), 'dabba': const Unit('tin'),
  'dibba': const Unit('tin'), 'dabbe': const Unit('tin'),
  'ڈبہ': const Unit('tin'), 'डब्बा': const Unit('tin'),
  'bundle': const Unit('bundle'), 'gaddi': const Unit('bundle'),
  'گڈی': const Unit('bundle'), 'गड्डी': const Unit('bundle'),

  // Price words.
  'rupay': const Price(), 'rupaye': const Price(), 'rupee': const Price(),
  'rupees': const Price(), 'rupaiye': const Price(), 'rupiya': const Price(),
  'rupe': const Price(), 'rs': const Price(), 'pkr': const Price(),
  'روپے': const Price(), 'روپیہ': const Price(), 'روپئے': const Price(),
  'रुपये': const Price(), 'रुपए': const Price(), 'रुपया': const Price(),
  'रू': const Price(),

  // Item breaks.
  'aur': const Sep(), 'or': const Sep(), 'and': const Sep(),
  'phir': const Sep(), 'fir': const Sep(), 'then': const Sep(),
  'اور': const Sep(), 'پھر': const Sep(), 'और': const Sep(), 'फिर': const Sep(),

  // Says nothing.
  'ka': const Filler(), 'ki': const Filler(), 'ke': const Filler(),
  'wala': const Filler(), 'wali': const Filler(), 'wale': const Filler(),
  'ji': const Filler(), 'bhai': const Filler(), 'sirf': const Filler(),
  'only': const Filler(), 'of': const Filler(),
  'کا': const Filler(), 'کی': const Filler(), 'کے': const Filler(),
  'का': const Filler(), 'की': const Filler(), 'के': const Filler(),
};

/// The same meanings by sound key, without keys two meanings share.
final Map<String, Meaning> _bySound = () {
  final out = <String, Meaning>{};
  final clash = <String>{};
  for (final e in _words.entries) {
    final k = soundKey(e.key);
    if (k.isEmpty) continue;
    final had = out[k];
    if (had != null && !_same(had, e.value)) clash.add(k);
    out[k] = e.value;
  }
  clash.forEach(out.remove);
  return out;
}();

bool _same(Meaning a, Meaning b) => switch ((a, b)) {
  (Base(value: final x), Base(value: final y)) => x == y,
  (Mult(value: final x), Mult(value: final y)) => x == y,
  (Mod(delta: final x), Mod(delta: final y)) => x == y,
  (
    Unit(unit: final u, factor: final f),
    Unit(unit: final v, factor: final g),
  ) =>
    u == v && f == g,
  (Price(), Price()) || (Sep(), Sep()) || (Filler(), Filler()) => true,
  _ => false,
};

/// What [word] means; null for a name word.
Meaning? meaningOf(String word) {
  final w = word.toLowerCase();
  return _words[w] ?? _bySound[soundKey(w)];
}
