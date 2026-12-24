import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/features/voice/domain/script.dart';
import 'package:shop_galla/features/voice/domain/voice_bill_parser.dart';

/// Products as they stand after sentence 1 was saved, with Lux sabun at
/// Rs 120 (brief §14, Voice bill).
const catalog = [
  CatalogItem(id: 1, name: 'Daal', unit: 'kg', unitPrice: 30000),
  CatalogItem(id: 2, name: 'Lux sabun', unitPrice: 12000),
];

(String, int, String, int?, LineIssue) line(VoiceLine l) =>
    (l.name, l.qty, l.unit, l.price, l.issue);

List<(String, int, String, int?, LineIssue)> say(
  String heard, {
  List<CatalogItem> products = const [],
}) => parseVoiceBill(heard, catalog: products).map(line).toList();

const ok = LineIssue.none;

void main() {
  group('§14 voice bill sentences', () {
    test('1 Daal aadha kilo 150', () {
      expect(say('Daal aadha kilo 150'), [('Daal', 500, 'kg', 15000, ok)]);
    });
    test('2 Cheeni ek kilo 160', () {
      expect(say('Cheeni ek kilo 160'), [('Cheeni', 1000, 'kg', 16000, ok)]);
    });
    test('3 Doodh do litre chaar sau', () {
      expect(say('Doodh do litre chaar sau'), [
        ('Doodh', 2000, 'litre', 40000, ok),
      ]);
    });
    test('4 Anday ek darjan 360', () {
      expect(say('Anday ek darjan 360'), [
        ('Anday', 12000, 'piece', 36000, ok),
      ]);
    });
    test('5 Chawal dhai kilo 900', () {
      expect(say('Chawal dhai kilo 900'), [('Chawal', 2500, 'kg', 90000, ok)]);
    });
    test('6 Ghee ek paav 250', () {
      expect(say('Ghee ek paav 250'), [('Ghee', 250000, 'g', 25000, ok)]);
    });
    test('7 Lux sabun do 240', () {
      expect(say('Lux sabun do 240'), [
        ('Lux sabun', 2000, 'piece', 24000, ok),
      ]);
    });
    test('8 Atta paanch kilo saadhe saat sau', () {
      expect(say('Atta paanch kilo saadhe saat sau'), [
        ('Atta', 5000, 'kg', 75000, ok),
      ]);
    });
    test('9 two items with aur', () {
      expect(say('Daal aadha kilo 150 aur cheeni ek kilo 160'), [
        ('Daal', 500, 'kg', 15000, ok),
        ('Cheeni', 1000, 'kg', 16000, ok),
      ]);
    });
    test('10 Lux sabun ek: known product, no price → use Rs 120', () {
      final l = parseVoiceBill('Lux sabun ek', catalog: catalog).single;
      expect(line(l), ('Lux sabun', 1000, 'piece', null, LineIssue.noPrice));
      expect(l.product?.id, 2);
      expect(l.lastPrice, 12000);
    });
    test('11 Daal aadha kilo pandra sau → price check, last Rs 150', () {
      final l = parseVoiceBill(
        'Daal aadha kilo pandra sau',
        catalog: catalog,
      ).single;
      expect(line(l), ('Daal', 500, 'kg', 150000, LineIssue.priceCheck));
      expect(l.lastPrice, 15000);
    });
    test('12 Bread one packet 150', () {
      expect(say('Bread one packet 150'), [('Bread', 1000, 'pack', 15000, ok)]);
    });
    test('13 Urdu script: the same Daal', () {
      final l = parseVoiceBill('دال آدھا کلو 150', catalog: catalog).single;
      expect(line(l), ('Daal', 500, 'kg', 15000, ok));
      expect(l.product?.id, 1);
    });
    test('14 Chai patti sau gram 120', () {
      expect(say('Chai patti sau gram 120'), [
        ('Chai patti', 100000, 'g', 12000, ok),
      ]);
    });
    test('15 Daal 100 gram 10 rupay', () {
      expect(say('Daal 100 gram 10 rupay'), [('Daal', 100000, 'g', 1000, ok)]);
    });
  });

  group('numbers and splitting', () {
    test('hundreds, thousands, sawa / paune / dedh', () {
      for (final (said, paisa) in [
        ('Chawal ek kilo dhai sau', 25000),
        ('Ghee ek kilo sawa sau', 12500),
        ('Atta das kilo ek hazaar do sau', 120000),
        ('Tel ek litre paune paanch sau', 47500),
        ('Daal ek kilo 1,200', 120000),
        ('Cheeni ek kilo twenty five', 2500),
      ]) {
        expect(parseVoiceBill(said).single.price, paisa, reason: said);
      }
      expect(parseVoiceBill('Dahi dedh kilo 300').single.qty, 1500);
      expect(parseVoiceBill('Dahi sawa kilo 250').single.qty, 1250);
    });

    test('items without aur, after a price or a quantity', () {
      expect(
        parseVoiceBill(
          'daal aadha kilo 150 cheeni ek kilo 160, chai patti 120',
        ).map((l) => (l.name, l.price)),
        [('Daal', 15000), ('Cheeni', 16000), ('Chai patti', 12000)],
      );
    });

    test('Hindi script and Rs before the price', () {
      final l = parseVoiceBill('चीनी एक किलो Rs. 160').single;
      expect((l.qty, l.unit, l.price), (1000, 'kg', 16000));
      expect(l.name, 'चीनी', reason: 'a new name stays as said');
    });

    test('a name like two products asks which', () {
      final l = parseVoiceBill(
        'Daal ek kilo 300',
        catalog: const [
          CatalogItem(id: 1, name: 'Daal chana', unit: 'kg'),
          CatalogItem(id: 2, name: 'Daal mash', unit: 'kg'),
        ],
      ).single;
      expect(l.issue, LineIssue.whichItem);
      expect(l.choices.map((c) => c.id), containsAll([1, 2]));
    });

    test('sounds alike in Roman is not the same product', () {
      final l = parseVoiceBill(
        'Cheeni ek kilo 160',
        catalog: const [CatalogItem(id: 1, name: 'Chana', unit: 'kg')],
      ).single;
      expect(l.product, isNull);
      expect(l.name, 'Cheeni');
    });

    test('no price is amber, never a guess', () {
      expect(parseVoiceBill('Anday ek darjan').single.issue, LineIssue.noPrice);
    });
  });

  test('sound keys meet across spellings', () {
    expect(soundKey('cheeni'), soundKey('chini'));
    expect(soundKey('pandrah'), soundKey('pandra'));
    expect(soundKey('chaar'), soundKey('char'));
    expect(soundKey('saath'), isNot(soundKey('saat')));
    expect(romanWord('दाल'), 'daal');
    expect(similarity('دال', 'Daal'), greaterThanOrEqualTo(0.85));
  });
}
