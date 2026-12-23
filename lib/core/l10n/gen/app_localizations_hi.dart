// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'गल्ला';

  @override
  String get splashTagline => 'दुकान खाता और उधार बही';

  @override
  String get ledgerTab => 'खाता';

  @override
  String get cashBookTab => 'कैश बुक';

  @override
  String get reportsTab => 'रिपोर्ट';

  @override
  String get moreTab => 'और';

  @override
  String get credit => 'उधार';

  @override
  String get creditSaved => 'उधार सेव हो गया';

  @override
  String get creditLimit => 'उधार सीमा';

  @override
  String get overCreditLimit => 'उधार सीमा से ज़्यादा';

  @override
  String get onCreditButton => 'उधार';

  @override
  String addToLedger(String name) {
    return '$name के खाते में जोड़ें';
  }

  @override
  String ledgerClear(String name) {
    return '$name का खाता साफ़ हो गया!';
  }

  @override
  String get pressBackAgainToExit => 'बाहर निकलने के लिए फिर से बैक दबाएँ';

  @override
  String get discardEntryTitle => 'यह एंट्री छोड़ दें?';

  @override
  String get discardEntryBody => 'लिखी गई रकम हट जाएगी।';

  @override
  String get discard => 'छोड़ें';

  @override
  String get keepEditing => 'लिखना जारी रखें';

  @override
  String get save => 'सेव करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get done => 'हो गया';

  @override
  String get undo => 'वापस लें';

  @override
  String get delete => 'हटाएँ';

  @override
  String get edit => 'बदलें';

  @override
  String get skip => 'छोड़ें';

  @override
  String get next => 'आगे';

  @override
  String get back => 'पीछे';

  @override
  String get close => 'बंद करें';

  @override
  String get change => 'बदलें';

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'कल';

  @override
  String get customer => 'ग्राहक';

  @override
  String get supplier => 'सप्लायर';

  @override
  String get customers => 'ग्राहक';

  @override
  String get suppliers => 'सप्लायर';

  @override
  String get customerLabel => 'ग्राहक';

  @override
  String get supplierLabel => 'सप्लायर';

  @override
  String get youGave => 'आपने दिया';

  @override
  String get youGot => 'आपको मिला';

  @override
  String get boughtGoods => 'माल खरीदा';

  @override
  String get paid => 'चुकाया';

  @override
  String get madeWithGalla => 'गल्ला से बनाया गया';

  @override
  String get comingSoon => 'जल्द आ रहा है';
}
