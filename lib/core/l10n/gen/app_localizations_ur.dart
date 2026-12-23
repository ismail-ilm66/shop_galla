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

  @override
  String get welcomeHeadline => 'آپ کی دکان کا کھاتہ،\nآپ کی جیب میں محفوظ';

  @override
  String get welcomeFeature1 => '3 ٹیپ میں ادھار درج کریں';

  @override
  String get welcomeFeature1Sub => 'یا بس بول دیں';

  @override
  String get welcomeFeature2 => 'واٹس ایپ پر یاد دہانی اور پرچیاں';

  @override
  String get welcomeFeature2Sub => 'جلدی پیسے وصول کریں';

  @override
  String get welcomeFeature3 => 'انٹرنیٹ کے بغیر چلتا ہے';

  @override
  String get welcomeFeature3Sub => 'نہ سائن اپ، نہ او ٹی پی';

  @override
  String get getStarted => 'شروع کریں';

  @override
  String get haveBackupRestore => 'میرے پاس بیک اپ ہے · واپس لائیں';

  @override
  String get chooseLanguage => 'اپنی زبان چنیں';

  @override
  String get changeLaterInSettings => 'آپ اسے بعد میں سیٹنگز میں بدل سکتے ہیں';

  @override
  String get countryFoundFromPhone => 'ملک · آپ کے فون سے معلوم کیا گیا';

  @override
  String get country => 'ملک';

  @override
  String get currency => 'کرنسی';

  @override
  String get currencyFromCountry => 'آپ کے ملک کے مطابق · بدل سکتے ہیں';

  @override
  String get more => 'مزید';

  @override
  String get searchCountry => 'ملک تلاش کریں';

  @override
  String get aboutYourShop => 'آپ کی دکان';

  @override
  String get printedOnSlips => 'آپ کی پرچیوں اور PDF پر چھپے گا';

  @override
  String get shopName => 'دکان کا نام';

  @override
  String get shopPhoneOptional => 'دکان کا فون (اختیاری)';

  @override
  String get whatDoYouSell => 'آپ کیا بیچتے ہیں؟';

  @override
  String get shopTypeHint => 'ہم آپ کی دکان کے لیے تیار کیٹیگریز شامل کریں گے';

  @override
  String get shopTypeGeneral => 'کریانہ';

  @override
  String get shopTypeWholesale => 'ہول سیل';

  @override
  String get shopTypeMedical => 'میڈیکل';

  @override
  String get shopTypeMobile => 'موبائل شاپ';

  @override
  String get shopTypeBakery => 'بیکری';

  @override
  String get shopTypeClothes => 'کپڑے';

  @override
  String get shopTypeHardware => 'ہارڈ ویئر';

  @override
  String get shopTypeOther => 'دیگر';

  @override
  String get defaultShopName => 'میری دکان';

  @override
  String get keepLedgerSafe => 'اپنا کھاتہ محفوظ رکھیں';

  @override
  String get bothOptional => 'دونوں اختیاری ہیں۔ بعد میں بھی آن کر سکتے ہیں۔';

  @override
  String get appLock => 'ایپ لاک';

  @override
  String get appLockSub => 'گلہ کھولنے کے لیے پن یا فنگر پرنٹ';

  @override
  String get pinSet => 'پن لگ گیا';

  @override
  String get driveBackup => 'گوگل ڈرائیو بیک اپ';

  @override
  String get driveBackupSub => 'فون گم ہو جائے تو بھی کھاتہ محفوظ';

  @override
  String get connectGoogle => 'گوگل اکاؤنٹ جوڑیں';

  @override
  String get backupOwnDrive =>
      'بیک اپ آپ کی اپنی ڈرائیو میں جاتا ہے۔ گلہ اسے نہیں دیکھتا۔';

  @override
  String get connected => 'جڑ گیا';

  @override
  String get addFirstCustomer => 'اپنا پہلا گاہک شامل کریں';

  @override
  String get addFirstCustomerSub => 'وہ شخص جو آپ سے سب سے زیادہ ادھار لیتا ہے';

  @override
  String get pickFromContacts => 'فون کے رابطوں سے چنیں';

  @override
  String get fastestWay => 'شروع کرنے کا تیز ترین طریقہ';

  @override
  String get typeAName => 'نام لکھیں';

  @override
  String get nameAndNumber => 'نام اور نمبر';

  @override
  String get importFromExcel => 'ایکسل یا کسی اور کھاتہ ایپ سے لائیں';

  @override
  String get bringOldRecord => 'اپنا پرانا ریکارڈ لائیں';

  @override
  String get scanPaperPage => 'اپنے کاغذی کھاتے کا صفحہ اسکین کریں';

  @override
  String get suppliersToo => 'سپلائرز بھی؟ ہوم پر سپلائرز ٹیب سے شامل کریں۔';

  @override
  String get doItLater => 'بعد میں کروں گا';

  @override
  String get name => 'نام';

  @override
  String get mobileNumber => 'موبائل نمبر';

  @override
  String get optional => 'اختیاری';

  @override
  String get add => 'شامل کریں';
}
