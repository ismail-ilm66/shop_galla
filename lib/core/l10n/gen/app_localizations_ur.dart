// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'گلہ';

  @override
  String get splashTagline => 'دکان کا کھاتہ اور ادھار بک';

  @override
  String get ledgerTab => 'کھاتہ';

  @override
  String get cashBookTab => 'کیش بک';

  @override
  String get reportsTab => 'رپورٹس';

  @override
  String get moreTab => 'مزید';

  @override
  String get credit => 'ادھار';

  @override
  String get creditSaved => 'ادھار محفوظ ہو گیا';

  @override
  String get creditLimit => 'ادھار کی حد';

  @override
  String get overCreditLimit => 'ادھار کی حد سے زیادہ';

  @override
  String get onCreditButton => 'ادھار';

  @override
  String addToLedger(String name) {
    return '$name کے کھاتے میں ڈالیں';
  }

  @override
  String ledgerClear(String name) {
    return '$name کا کھاتہ صاف ہو گیا!';
  }

  @override
  String get pressBackAgainToExit => 'باہر جانے کے لیے دوبارہ بیک دبائیں';

  @override
  String get discardEntryTitle => 'یہ اندراج ختم کر دیں؟';

  @override
  String get discardEntryBody => 'لکھی ہوئی رقم ختم ہو جائے گی۔';

  @override
  String get discard => 'ختم کریں';

  @override
  String get keepEditing => 'لکھتے رہیں';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get cancel => 'منسوخ';

  @override
  String get done => 'ہو گیا';

  @override
  String get undo => 'واپس';

  @override
  String get delete => 'حذف کریں';

  @override
  String get edit => 'تبدیل کریں';

  @override
  String get skip => 'چھوڑیں';

  @override
  String get next => 'آگے';

  @override
  String get back => 'پیچھے';

  @override
  String get close => 'بند کریں';

  @override
  String get change => 'تبدیل';

  @override
  String get today => 'آج';

  @override
  String get yesterday => 'کل';

  @override
  String get customer => 'گاہک';

  @override
  String get supplier => 'سپلائر';

  @override
  String get customers => 'گاہک';

  @override
  String get suppliers => 'سپلائرز';

  @override
  String get customerLabel => 'گاہک';

  @override
  String get supplierLabel => 'سپلائر';

  @override
  String get youGave => 'آپ نے دیا';

  @override
  String get youGot => 'آپ کو ملا';

  @override
  String get boughtGoods => 'مال خریدا';

  @override
  String get paid => 'ادا کیا';

  @override
  String get madeWithGalla => 'گلہ سے بنایا گیا';

  @override
  String get comingSoon => 'جلد آ رہا ہے';
}
