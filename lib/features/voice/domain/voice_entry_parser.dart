import 'voice_bill_parser.dart';

/// Money went to the party (diya, udhaar, paid) or came from them (mila,
/// wapas, jama). The screen turns it into gave / got for a customer and
/// paid / bought for a supplier (brief §7.2 #8).
enum VoiceVerb { give, take }

/// "Imran ko 1200 ka saman diya" → Imran · give · Rs 1,200 · "saman".
class VoiceEntry {
  const VoiceEntry({
    required this.heard,
    this.name,
    this.amount,
    this.verb,
    this.note,
  });

  final String heard;
  final String? name;

  /// Paisa.
  final int? amount;
  final VoiceVerb? verb;
  final String? note;
}

const _give = {
  'diya', 'diye', 'di', 'dia', 'de', 'udhaar', 'udhar', 'gave', 'given',
  'give', 'paid', 'pay', 'bheja', 'bheje', //
  'دیا', 'دیے', 'دی', 'ادھار', 'بھیجا',
  'दिया', 'दिए', 'दी', 'दिये', 'उधार', 'भेजा',
};

const _take = {
  'mila', 'mile', 'mili', 'liya', 'liye', 'li', 'wapas', 'vapas', 'jama',
  'received', 'got', 'aaya', 'aaye', 'aya', 'returned', //
  'ملا', 'ملے', 'ملی', 'لیا', 'لیے', 'لی', 'واپس', 'جمع', 'آیا',
  'मिला', 'मिले', 'मिली', 'लिया', 'लिए', 'ली', 'वापस', 'जमा', 'आया',
};

/// Words that say "money came back" even next to "diye".
const _back = {'wapas', 'vapas', 'jama', 'واپس', 'جمع', 'वापस', 'जमा'};

const _postpositions = {
  'ko',
  'se',
  'ne',
  'کو',
  'سے',
  'نے',
  'को',
  'से',
  'ने',
  'to',
  'from',
};

/// Reads a spoken entry: who, how much, which way and a note.
VoiceEntry parseVoiceEntry(String heard) {
  final toks = speechTokens(heard);
  final words = [for (final t in toks) t.raw.toLowerCase()];
  VoiceVerb? verb;
  if (words.any(_back.contains)) {
    verb = VoiceVerb.take;
  } else if (words.any(_take.contains)) {
    verb = VoiceVerb.take;
  } else if (words.any(_give.contains)) {
    verb = VoiceVerb.give;
  }

  // "Sana ne 5000 diye": the party did it, so the money came to us.
  final byThem = words.any(const {'ne', 'نے', 'ने'}.contains);
  if (byThem && !words.any(_back.contains) && verb != null) {
    verb = verb == VoiceVerb.give ? VoiceVerb.take : VoiceVerb.give;
  }

  final amountAt = toks.indexWhere((t) => t is SpeechNum);
  final amount = amountAt < 0
      ? null
      : ((toks[amountAt] as SpeechNum).value * 100).round();

  bool plain(SpeechTok t) {
    final w = t.raw.toLowerCase();
    return t is SpeechWord &&
        !_give.contains(w) &&
        !_take.contains(w) &&
        !_postpositions.contains(w);
  }

  // The name: words before "ko / se / ne", else before the amount, else
  // after the verb ("paid Usman 500").
  final postAt = toks.indexWhere(
    (t) => _postpositions.contains(t.raw.toLowerCase()),
  );
  final end = postAt >= 0
      ? postAt
      : amountAt >= 0
      ? amountAt
      : toks.length;
  var nameWords = [
    for (final t in toks.take(end))
      if (plain(t)) t.raw,
  ];
  var noteFrom = amountAt >= 0 ? amountAt + 1 : end + 1;
  if (nameWords.isEmpty && amountAt > 0) {
    nameWords = [
      for (final t in toks.take(amountAt))
        if (plain(t)) t.raw,
    ];
  }
  if (nameWords.isEmpty && amountAt >= 0) {
    // "paid 500 Usman": the words after the amount are the name.
    nameWords = [
      for (final t in toks.skip(amountAt + 1))
        if (plain(t)) t.raw,
    ];
    noteFrom = toks.length;
  }

  final noteWords = [
    for (final t in toks.skip(noteFrom))
      if (plain(t) && !nameWords.contains(t.raw)) t.raw,
  ];

  return VoiceEntry(
    heard: heard,
    name: nameWords.isEmpty ? null : nameWords.join(' '),
    amount: amount == null || amount <= 0 ? null : amount,
    verb: verb,
    note: noteWords.isEmpty ? null : noteWords.join(' '),
  );
}

/// The party a spoken name is: (sure id, up to 3 close ones). A first
/// name alone ("Imran" for "Imran Butt") is sure when only one party has
/// it.
(int?, List<int>) matchPartyName(String spoken, List<(int, String)> parties) {
  final scored = <(int, double)>[];
  for (final (id, name) in parties) {
    final s = nameScore(spoken, name);
    if (s >= 0.5) scored.add((id, s));
  }
  scored.sort((a, b) => b.$2.compareTo(a.$2));
  if (scored.isEmpty) return (null, const []);
  final top = scored.first;
  final second = scored.length > 1 ? scored[1].$2 : 0.0;
  final sure =
      top.$2 >= 0.85 && top.$2 - second >= 0.1 || top.$2 >= 0.8 && second < 0.5;
  if (sure) return (top.$1, const []);
  return (null, [for (final s in scored.take(3)) s.$1]);
}
