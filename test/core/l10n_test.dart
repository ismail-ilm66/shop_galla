import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/l10n/l10n.dart';
import 'package:shop_galla/core/region/country.dart';

Future<AppLocalizations> _load(Locale locale) =>
    AppLocalizations.delegate.load(locale);

void main() {
  test('English variant follows the country', () async {
    final pk = await _load(AppLanguage.en.localeFor(Country.of('PK')));
    final gb = await _load(AppLanguage.en.localeFor(Country.of('GB')));
    expect(pk.credit, 'Udhaar');
    expect(pk.ledgerTab, 'Khata');
    expect(pk.addToLedger('Imran'), "Add to Imran's khata");
    expect(gb.credit, 'Credit');
    expect(gb.ledgerTab, 'Ledger');
    expect(gb.splashTagline, 'Shop ledger & credit book');
    // Non-overridden keys still come from English.
    expect(pk.cashBookTab, 'Cash book');
  });

  test('Urdu is RTL; others LTR', () {
    expect(AppLanguage.ur.isRtl, isTrue);
    expect(AppLanguage.bn.isRtl, isFalse);
    expect(AppLanguage.fromCode('xx'), AppLanguage.en);
  });

  test('every language has every key', () {
    final dir = Directory('lib/core/l10n/arb');
    Map<String, dynamic> read(String n) =>
        jsonDecode(File('${dir.path}/app_$n.arb').readAsStringSync())
            as Map<String, dynamic>;
    final en = read('en').keys.where((k) => !k.startsWith('@')).toSet();
    for (final lang in ['ur', 'hi', 'bn']) {
      final keys = read(lang).keys.where((k) => !k.startsWith('@')).toSet();
      expect(en.difference(keys), isEmpty, reason: 'missing in $lang');
    }
  });

  testWidgets('Urdu lays out right-to-left', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ur'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(builder: (context) => Text(context.l10n.ledgerTab)),
      ),
    );
    await tester.pumpAndSettle();
    final ctx = tester.element(find.text('کھاتہ'));
    expect(Directionality.of(ctx), TextDirection.rtl);
  });
}
