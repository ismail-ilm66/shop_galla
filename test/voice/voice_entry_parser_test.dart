import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/features/voice/domain/voice_entry_parser.dart';

(String?, int?, VoiceVerb?, String?) say(String s) {
  final e = parseVoiceEntry(s);
  return (e.name, e.amount, e.verb, e.note);
}

void main() {
  test('brief §7.2 #8: Imran ko 1200 ka saman diya', () {
    expect(say('Imran ko 1200 ka saman diya'), (
      'Imran',
      120000,
      VoiceVerb.give,
      'saman',
    ));
  });

  test('the design examples: ne flips who gave', () {
    expect(say('Sana ne 5000 diye'), ('Sana', 500000, VoiceVerb.take, null));
    expect(say('Hamza 650 udhaar'), ('Hamza', 65000, VoiceVerb.give, null));
    expect(
      say('Imran ne 1200 ka saman liya').$3,
      VoiceVerb.give,
      reason: 'Imran took goods on credit',
    );
  });

  test('got, number words, udhaar, wapas', () {
    expect(say('Ali se 500 mile'), ('Ali', 50000, VoiceVerb.take, null));
    expect(say('Imran Butt ko dhai hazaar udhaar'), (
      'Imran Butt',
      250000,
      VoiceVerb.give,
      null,
    ));
    expect(
      say('Bilal ne paanch sau wapas diye').$3,
      VoiceVerb.take,
      reason: 'money came back',
    );
    expect(say('paid Usman Traders 5000'), (
      'Usman Traders',
      500000,
      VoiceVerb.give,
      null,
    ));
  });

  test('Urdu and Hindi script', () {
    final u = parseVoiceEntry('عمران کو 1200 کا سامان دیا');
    expect((u.name, u.amount, u.verb), ('عمران', 120000, VoiceVerb.give));
    final h = parseVoiceEntry('इमरान से पाँच सौ मिले');
    expect((h.name, h.amount, h.verb), ('इमरान', 50000, VoiceVerb.take));
  });

  test('party: first name is enough when only one has it', () {
    const parties = [(1, 'Imran Butt'), (2, 'Ali Raza'), (3, 'Ali Hassan')];
    expect(matchPartyName('Imran', parties).$1, 1);
    expect(matchPartyName('Imran', parties).$2, isEmpty);
    expect(matchPartyName('عمران', parties).$1, 1);
    final (sure, choices) = matchPartyName('Ali', parties);
    expect(sure, isNull, reason: 'two Alis');
    expect(choices, containsAll([2, 3]));
    expect(matchPartyName('Zubair', parties).$1, isNull);
    expect(matchPartyName('Zubair', parties).$2, isEmpty);
  });
}
