// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'شاپ گلہ';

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

  @override
  String get myBusiness => 'میرا کاروبار';

  @override
  String get addBusiness => 'ایک اور کاروبار شامل کریں';

  @override
  String remindersToday(int count) {
    return 'یاد دہانیاں، آج $count';
  }

  @override
  String get youWillGet => 'آپ کو ملیں گے';

  @override
  String get youWillGive => 'آپ دیں گے';

  @override
  String fromCustomers(int count) {
    return '$count گاہکوں سے';
  }

  @override
  String toSuppliers(int count) {
    return '$count سپلائرز کو';
  }

  @override
  String overdue30(String amount) {
    return '$amount تیس دن سے زیادہ سے باقی';
  }

  @override
  String customersCount(int count) {
    return 'گاہک · $count';
  }

  @override
  String suppliersCount(int count) {
    return 'سپلائرز · $count';
  }

  @override
  String get searchCustomer => 'گاہک یا فون تلاش کریں';

  @override
  String get searchSupplier => 'سپلائر یا فون تلاش کریں';

  @override
  String get filterAndSort => 'فلٹر اور ترتیب';

  @override
  String get sortRecent => 'سب سے تازہ';

  @override
  String get sortHighest => 'سب سے زیادہ رقم';

  @override
  String get sortName => 'نام ا–ی';

  @override
  String get sortOldestDue => 'سب سے پرانی تاریخ';

  @override
  String get filterAll => 'سب';

  @override
  String get filterAdvance => 'ایڈوانس';

  @override
  String get filterSettled => 'صاف';

  @override
  String get sortBy => 'ترتیب';

  @override
  String get show => 'دکھائیں';

  @override
  String get due => 'باقی';

  @override
  String get toPay => 'دینا ہے';

  @override
  String get advance => 'ایڈوانس';

  @override
  String get settled => 'صاف';

  @override
  String lastGave(String amount) {
    return 'دیا $amount';
  }

  @override
  String lastGot(String amount) {
    return 'ملا $amount';
  }

  @override
  String lastBought(String amount) {
    return 'خریدا $amount';
  }

  @override
  String lastPaid(String amount) {
    return 'ادا کیا $amount';
  }

  @override
  String get openingBalance => 'پرانا بیلنس';

  @override
  String get noEntriesYet => 'ابھی کوئی اندراج نہیں';

  @override
  String daysAgo(int count) {
    return '$count دن پہلے';
  }

  @override
  String get quickEntry => 'فوری اندراج';

  @override
  String get speakAnEntry => 'بول کر لکھیں';

  @override
  String get addCustomer => 'گاہک شامل کریں';

  @override
  String get addSupplier => 'سپلائر شامل کریں';

  @override
  String get noCustomersYet => 'ابھی کوئی گاہک نہیں';

  @override
  String get noSuppliersYet => 'ابھی کوئی سپلائر نہیں';

  @override
  String get noMatches => 'تلاش سے کچھ نہیں ملا';

  @override
  String get addFirstPartyHint =>
      'شامل کرنے کے لیے + دبائیں، یا فوری اندراج استعمال کریں۔';

  @override
  String partyAdded(String name) {
    return '$name شامل ہو گئے';
  }

  @override
  String get homeTipBody => 'اب پہلا ادھار لکھیں۔ صرف 3 ٹیپ۔';

  @override
  String get homeTipSteps =>
      'فوری اندراج دبائیں ← رقم لکھیں ← نام دبائیں ← آپ نے دیا دبائیں';

  @override
  String get homeTipNoParty => 'آپ کا کھاتہ تیار ہے';

  @override
  String get gotIt => 'سمجھ گیا';

  @override
  String get editCustomer => 'گاہک تبدیل کریں';

  @override
  String get editSupplier => 'سپلائر تبدیل کریں';

  @override
  String get nameFillsItself => 'نام اور نمبر خود بھر جائیں گے';

  @override
  String get oldBalanceOptional => 'پرانا بیلنس (اختیاری)';

  @override
  String get theyOweYou => 'انہوں نے دینا ہے';

  @override
  String get youOweThem => 'آپ نے دینا ہے';

  @override
  String get none => 'کوئی نہیں';

  @override
  String get other => 'دیگر';

  @override
  String get limitWarnHint =>
      'اس سے زیادہ دینے سے پہلے گلہ آپ کو خبردار کرے گا';

  @override
  String get tag => 'ٹیگ';

  @override
  String get tagRegular => 'مستقل';

  @override
  String get tagGoodPayer => 'وقت پر دینے والا';

  @override
  String get tagLatePayer => 'دیر سے دینے والا';

  @override
  String get saveCustomer => 'گاہک محفوظ کریں';

  @override
  String get saveSupplier => 'سپلائر محفوظ کریں';

  @override
  String get enterName => 'نام لکھیں';

  @override
  String get amount => 'رقم';

  @override
  String get contactNoNumber => 'اس رابطے کا کوئی فون نمبر نہیں';

  @override
  String nameAlreadyExists(String name) {
    return '$name پہلے سے فہرست میں ہے';
  }

  @override
  String get addAnyway => 'پھر بھی شامل کریں';

  @override
  String get discardChangesTitle => 'تبدیلیاں ختم کر دیں؟';

  @override
  String get discardChangesBody => 'جو آپ نے لکھا وہ ختم ہو جائے گا۔';

  @override
  String partyWillGiveYou(String name) {
    return '$name آپ کو دیں گے';
  }

  @override
  String youWillGiveParty(String name) {
    return 'آپ $name کو دیں گے';
  }

  @override
  String advanceFromParty(String name) {
    return '$name کا ایڈوانس';
  }

  @override
  String advancePaidToParty(String name) {
    return '$name کو دیا گیا ایڈوانس';
  }

  @override
  String collectBy(String date) {
    return '$date تک وصول کریں';
  }

  @override
  String payBy(String date) {
    return '$date تک ادا کریں';
  }

  @override
  String get setCollectDate => 'وصولی کی تاریخ لگائیں';

  @override
  String get setPayDate => 'ادائیگی کی تاریخ لگائیں';

  @override
  String get remind => 'یاد دلائیں';

  @override
  String get statement => 'اسٹیٹمنٹ';

  @override
  String get whatsapp => 'واٹس ایپ';

  @override
  String get call => 'کال';

  @override
  String get payLater => 'بعد میں ادا';

  @override
  String get scanBill => 'بل اسکین کریں';

  @override
  String get entriesCol => 'اندراجات';

  @override
  String get youGaveCol => 'آپ نے دیا';

  @override
  String get youGotCol => 'آپ کو ملا';

  @override
  String get boughtCol => 'خریدا';

  @override
  String get paidCol => 'ادا کیا';

  @override
  String balanceShort(String amount) {
    return 'بیلنس $amount';
  }

  @override
  String paymentVia(String account) {
    return 'ادائیگی · $account';
  }

  @override
  String paidVia(String account) {
    return 'ادا کیا · $account';
  }

  @override
  String get payment => 'ادائیگی';

  @override
  String get billTag => 'بل';

  @override
  String get detailsPending => 'تفصیل باقی';

  @override
  String get moreOptions => 'مزید';

  @override
  String deletePartyTitle(String name) {
    return '$name کو حذف کریں؟';
  }

  @override
  String get deletePartyBody =>
      'یہ فہرست سے ہٹ جائیں گے۔ ان کے اندراجات رپورٹس اور ہسٹری میں رہیں گے۔';

  @override
  String get noPhoneNumber => 'کوئی فون نمبر محفوظ نہیں';

  @override
  String get addPhone => 'نمبر شامل کریں';

  @override
  String get noEntriesHint =>
      'پہلا اندراج لکھنے کے لیے نیچے آپ نے دیا یا آپ کو ملا دبائیں۔';

  @override
  String get removeDate => 'تاریخ ہٹائیں';

  @override
  String get whatsappNotInstalled => 'واٹس ایپ انسٹال نہیں';

  @override
  String get boughtMaal => 'مال خریدا';

  @override
  String get boughtThisMonth => 'اس مہینے خریدا';

  @override
  String get gaveThisMonth => 'اس مہینے دیا';

  @override
  String get showOlder => 'پرانے اندراجات دکھائیں';

  @override
  String youGaveTo(String name) {
    return 'آپ نے $name کو دیا';
  }

  @override
  String youGotFrom(String name) {
    return 'آپ کو $name سے ملا';
  }

  @override
  String boughtFrom(String name) {
    return '$name سے خریدا';
  }

  @override
  String paidTo(String name) {
    return '$name کو ادا کیا';
  }

  @override
  String get addsToTheirDue => 'ان کے ذمے رقم بڑھے گی';

  @override
  String get lowersTheirDue => 'ان کے ذمے رقم کم ہو گی';

  @override
  String get addsToYourDue => 'آپ کے ذمے رقم بڑھے گی';

  @override
  String get lowersYourDue => 'آپ کے ذمے رقم کم ہو گی';

  @override
  String newBalanceDue(String amount) {
    return 'نیا بیلنس: $amount باقی';
  }

  @override
  String newBalanceToPay(String amount) {
    return 'نیا بیلنس: $amount ادا کرنا ہے';
  }

  @override
  String newBalanceAdvance(String amount) {
    return 'نیا بیلنس: $amount ایڈوانس';
  }

  @override
  String get newBalanceSettled => 'نیا بیلنس: حساب برابر';

  @override
  String get itemsOrNote => 'سامان یا نوٹ';

  @override
  String todayWithDate(String date) {
    return 'آج، $date';
  }

  @override
  String dueOn(String date) {
    return 'واجب $date';
  }

  @override
  String get dueDate => 'آخری تاریخ';

  @override
  String viaAccount(String account) {
    return 'بذریعہ $account';
  }

  @override
  String get paidViaTitle => 'ادائیگی کا ذریعہ';

  @override
  String get saveEntry => 'اندراج محفوظ کریں';

  @override
  String get entrySaved => 'اندراج محفوظ ہو گیا';

  @override
  String get enterAmount => 'رقم لکھیں';

  @override
  String get alreadyDue => 'پہلے سے باقی';

  @override
  String get thisEntry => 'یہ اندراج';

  @override
  String get newBalance => 'نیا بیلنس';

  @override
  String get theirLimit => 'ان کی حد';

  @override
  String get giveAnyway => 'پھر بھی دیں';

  @override
  String get askToPayFirst => 'پہلے ادائیگی کا کہیں';

  @override
  String giveOnlyUpTo(String amount) {
    return 'صرف $amount دیں (حد تک)';
  }

  @override
  String lastPaymentDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'آخری ادائیگی $days دن پہلے۔',
      one: 'آخری ادائیگی کل۔',
      zero: 'آخری ادائیگی آج۔',
    );
    return '$_temp0';
  }

  @override
  String get noPaymentYet => 'ابھی تک کوئی ادائیگی نہیں۔';

  @override
  String reminderMessage(String name, String shop, String amount) {
    return 'السلام علیکم $name، $shop پر آپ کا بقایا $amount ہے۔ مہربانی کر کے جلد ادا کر دیں۔ شکریہ۔';
  }

  @override
  String get quickEntryHint => 'رقم ← کون ← دیا یا ملا';

  @override
  String toName(String name) {
    return '$name کو';
  }

  @override
  String get recentCustomers => 'حالیہ گاہک';

  @override
  String get recentSuppliers => 'حالیہ سپلائر';

  @override
  String get newParty => 'نیا';

  @override
  String get findOrAdd => 'تلاش یا شامل';

  @override
  String get note => 'نوٹ';

  @override
  String get pickAName => 'پہلے نام چنیں';

  @override
  String addNamed(String name) {
    return '\"$name\" شامل کریں';
  }

  @override
  String amountUdhaar(String amount) {
    return '$amount · ادھار';
  }

  @override
  String amountPayment(String amount) {
    return '$amount · ادائیگی';
  }

  @override
  String amountPurchase(String amount) {
    return '$amount · خریداری';
  }

  @override
  String get purchaseSaved => 'خریداری محفوظ';

  @override
  String get paymentReceived => 'ادائیگی مل گئی!';

  @override
  String get paymentSaved => 'ادائیگی محفوظ';

  @override
  String writtenInLedger(String amount, String name) {
    return '$amount $name کے کھاتے میں لکھ دیا';
  }

  @override
  String partyPaidAmount(String name, String amount) {
    return '$name نے $amount ادا کیے';
  }

  @override
  String youPaidAmount(String name, String amount) {
    return 'آپ نے $name کو $amount ادا کیے';
  }

  @override
  String get balanceLeft => 'باقی بیلنس';

  @override
  String get pleasePayBy => 'ادائیگی کی تاریخ';

  @override
  String get addedTo => 'جمع ہوا';

  @override
  String get takenFrom => 'یہاں سے ادا';

  @override
  String sendSlipTo(String name) {
    return '$name کو واٹس ایپ پر پرچی بھیجیں';
  }

  @override
  String get sendThankYouSlip => 'شکریہ کی پرچی بھیجیں';

  @override
  String get addAnother => 'ایک اور';

  @override
  String get closesByItself =>
      '3 سیکنڈ میں خود بند ہو گا · آگے بڑھنے کے لیے کہیں بھی دبائیں';

  @override
  String amountSaved(String amount) {
    return '✓ $amount محفوظ';
  }

  @override
  String get entryRemoved => 'اندراج ہٹا دیا';

  @override
  String slipText(String shop, String what, String amount, String balance) {
    return '$shop: $what $amount۔ بیلنس: $balance۔';
  }

  @override
  String get creditCaps => 'ادھار';

  @override
  String get paymentCaps => 'ادائیگی';

  @override
  String get openingCaps => 'ابتدائی بیلنس';

  @override
  String get items => 'سامان';

  @override
  String get date => 'تاریخ';

  @override
  String get dueBy => 'آخری تاریخ';

  @override
  String get billPhoto => 'بل کی تصویر';

  @override
  String get photoAttached => '1 تصویر لگی ہے';

  @override
  String get account => 'اکاؤنٹ';

  @override
  String editedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بار تبدیل',
      one: 'ایک بار تبدیل',
    );
    return '$_temp0';
  }

  @override
  String amountWas(String amount) {
    return 'رقم $amount تھی';
  }

  @override
  String get history => 'ہسٹری';

  @override
  String get shareSlip => 'پرچی بھیجیں';

  @override
  String get move => 'منتقل';

  @override
  String movedTo(String name) {
    return '$name کو منتقل';
  }

  @override
  String get editEntry => 'اندراج تبدیل کریں';

  @override
  String get was => 'پہلے';

  @override
  String partysBalance(String name) {
    return '$name کا بیلنس';
  }

  @override
  String sendUpdatedSlip(String name) {
    return '$name کو نئی پرچی بھیجیں';
  }

  @override
  String get saveChanges => 'تبدیلیاں محفوظ کریں';

  @override
  String get changesSaved => 'تبدیلیاں محفوظ';

  @override
  String get deleteEntryTitle => 'یہ اندراج حذف کریں؟';

  @override
  String balanceNowOf(String name) {
    return '$name کا موجودہ بیلنس';
  }

  @override
  String get afterDelete => 'حذف کے بعد';

  @override
  String get goesToTrash =>
      'یہ 30 دن کے لیے ردی میں جائے گا۔ کبھی بھی واپس لا سکتے ہیں۔';

  @override
  String get pinNeededToDelete => 'حذف کرنے کے لیے PIN چاہیے (ایپ لاک آن ہے)۔';

  @override
  String entryDeletedBalance(String name, String amount) {
    return 'اندراج حذف · $name کا بیلنس اب $amount';
  }

  @override
  String get entryDeleted => 'اندراج حذف';

  @override
  String get trash => 'ردی';

  @override
  String get trashSub => '30 دن رکھا جاتا ہے، پھر ہمیشہ کے لیے ہٹ جاتا ہے';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن باقی',
      one: '1 دن باقی',
      zero: 'آج ہٹ جائے گا',
    );
    return '$_temp0';
  }

  @override
  String get restore => 'واپس لائیں';

  @override
  String get entryRestored => 'اندراج واپس آ گیا';

  @override
  String get trashEmpty => 'ردی خالی ہے';

  @override
  String get editHistory => 'تبدیلیوں کی ہسٹری';

  @override
  String get currentAmount => 'موجودہ رقم';

  @override
  String changedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بار تبدیل · ہر تبدیلی محفوظ رہتی ہے',
      one: 'ایک بار تبدیل · ہر تبدیلی محفوظ رہتی ہے',
      zero: 'کوئی تبدیلی نہیں · ہر تبدیلی محفوظ رہتی ہے',
    );
    return '$_temp0';
  }

  @override
  String get logCaps => 'ریکارڈ';

  @override
  String get amountChanged => 'رقم بدلی';

  @override
  String get noteChanged => 'نوٹ بدلا';

  @override
  String get dateChanged => 'تاریخ بدلی';

  @override
  String get typeChanged => 'قسم بدلی';

  @override
  String get dueChanged => 'آخری تاریخ بدلی';

  @override
  String get partyChanged => 'دوسرے نام پر منتقل';

  @override
  String get accountChanged => 'اکاؤنٹ بدلا';

  @override
  String get photoAdded => 'بل کی تصویر لگی';

  @override
  String get detailsChanged => 'تفصیل بدلی';

  @override
  String get movedToTrashLog => 'ردی میں گیا';

  @override
  String get restoredLog => 'ردی سے واپس آیا';

  @override
  String get entryCreated => 'اندراج بنا';

  @override
  String get onThisPhone => 'اس فون پر';

  @override
  String editLogInStatement(String name) {
    return 'یہ ریکارڈ $name کے اسٹیٹمنٹ PDF کے آخر میں بھی چھپتا ہے۔';
  }

  @override
  String restoreAmount(String amount) {
    return '$amount واپس لائیں';
  }

  @override
  String get sourceQuick => 'فوری اندراج';

  @override
  String get sourceVoice => 'آواز سے اندراج';

  @override
  String get sourceScan => 'اسکین بل';

  @override
  String get sourceManual => 'ہاتھ سے لکھا';

  @override
  String get sourceImport => 'امپورٹ';

  @override
  String get sourceList => 'سامان کی فہرست';

  @override
  String get bankAndWallets => 'بینک اور والیٹ';

  @override
  String get whereMoneyIs => 'آپ کے پیسے ابھی کہاں ہیں';

  @override
  String get totalMoney => 'کل رقم';

  @override
  String get cashBankWallets => 'نقد + بینک + والیٹ';

  @override
  String get todaysMoves => 'آج کی لین دین';

  @override
  String get noMovesToday => 'آج کوئی لین دین نہیں';

  @override
  String get addAccount => 'اکاؤنٹ شامل کریں';

  @override
  String get moveMoney => 'رقم منتقل کریں';

  @override
  String get cashBankWalletSub => 'نقد، بینک یا موبائل والیٹ';

  @override
  String get typeCash => 'نقد';

  @override
  String get typeBank => 'بینک';

  @override
  String get typeWallet => 'موبائل والیٹ';

  @override
  String get typeOther => 'دیگر';

  @override
  String get wallet => 'والیٹ';

  @override
  String get moreBanks => 'مزید بینک';

  @override
  String get typeBankName => 'بینک کا نام لکھیں';

  @override
  String get accountName => 'اکاؤنٹ کا نام';

  @override
  String get last4 => 'آخری 4 ہندسے';

  @override
  String get moneyInItNow => 'اس میں ابھی کتنی رقم ہے';

  @override
  String asOf(String date) {
    return 'بتاریخ $date';
  }

  @override
  String get showOnSlips => 'ادائیگی کے لیے پرچی پر دکھائیں';

  @override
  String slipPreview(String text) {
    return 'گاہک دیکھیں گے \"$text پر ادائیگی کریں\"';
  }

  @override
  String get openingNotIncome =>
      'ابتدائی بیلنس آمدنی یا منافع میں شمار نہیں ہوتا۔';

  @override
  String get saveAccount => 'اکاؤنٹ محفوظ کریں';

  @override
  String get currentAccount => 'کرنٹ اکاؤنٹ';

  @override
  String get cashInGallaSub => 'آپ کے گلے میں نقد';

  @override
  String get balance => 'بیلنس';

  @override
  String get inThisMonth => 'اس مہینے آیا';

  @override
  String get outThisMonth => 'اس مہینے گیا';

  @override
  String get deposit => 'جمع';

  @override
  String get withdraw => 'نکالیں';

  @override
  String get transfer => 'منتقلی';

  @override
  String get thisMonthCaps => 'اس مہینے';

  @override
  String get earlierCaps => 'اس سے پہلے';

  @override
  String movedFromAccount(String name) {
    return '$name سے آیا';
  }

  @override
  String movedToAccount(String name) {
    return '$name میں گیا';
  }

  @override
  String partyPaid(String name) {
    return '$name نے ادا کیے';
  }

  @override
  String paidParty(String name) {
    return '$name کو ادا کیے';
  }

  @override
  String get cashIn => 'نقد آیا';

  @override
  String get cashOut => 'نقد گیا';

  @override
  String get cashSale => 'نقد فروخت';

  @override
  String get expense => 'خرچ';

  @override
  String feeAmount(String amount) {
    return 'فیس $amount';
  }

  @override
  String get noAccountEntries => 'ابھی کوئی لین دین نہیں';

  @override
  String get moveMoneySub => 'نقد، بینک اور والیٹ کے درمیان';

  @override
  String get cashToBank => 'نقد ← بینک';

  @override
  String get bankToCash => 'بینک ← نقد';

  @override
  String get bankToBank => 'بینک ← بینک / والیٹ';

  @override
  String get fromCaps => 'سے';

  @override
  String get toCaps => 'میں';

  @override
  String get bankFeeOptional => 'بینک فیس (اختیاری)';

  @override
  String totalStays(String amount) {
    return 'کل رقم $amount ہی رہے گی۔ منتقلی آمدنی یا خرچ نہیں ہے۔';
  }

  @override
  String feeIsExpense(String amount) {
    return 'فیس $amount دکان کے خرچ (بینک چارجز) میں جائے گی۔ منتقلی خود آمدنی یا خرچ نہیں۔';
  }

  @override
  String moveAmount(String amount) {
    return '$amount منتقل کریں';
  }

  @override
  String get chooseAccount => 'اکاؤنٹ چنیں';

  @override
  String get addBankFirst => 'پہلے بینک یا والیٹ شامل کریں';

  @override
  String get moneyMoved => 'رقم منتقل ہو گئی';

  @override
  String get pickTwoAccounts => 'دو الگ اکاؤنٹ چنیں';

  @override
  String onlyHas(String name, String amount) {
    return '$name میں صرف $amount ہیں';
  }

  @override
  String get dailyCash => 'روزانہ نقد';

  @override
  String get shopExpenses => 'دکان کے خرچے';

  @override
  String get cashInHand => 'ہاتھ میں نقد';

  @override
  String get cashAtDayEnd => 'دن کے آخر میں نقد';

  @override
  String get inToday => 'آج آیا';

  @override
  String get outToday => 'آج گیا';

  @override
  String get inThatDay => 'آیا';

  @override
  String get outThatDay => 'گیا';

  @override
  String entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اندراج',
      one: '1 اندراج',
      zero: 'کوئی اندراج نہیں',
    );
    return '$_temp0';
  }

  @override
  String openingAmount(String amount) {
    return 'ابتدائی $amount';
  }

  @override
  String get noCashToday =>
      'اس دن کوئی نقد لین دین نہیں۔ فروخت کے بعد \"نقد آیا\" دبائیں۔';

  @override
  String get cashInSaved => 'نقد آمد محفوظ';

  @override
  String get cashOutSaved => 'نقد خرچ محفوظ';

  @override
  String get saleSaved => 'فروخت محفوظ';

  @override
  String get expenseSaved => 'خرچ محفوظ';

  @override
  String cashAmountIn(String amount, String account) {
    return '$amount $account میں';
  }

  @override
  String cashAmountOut(String amount, String account) {
    return '$amount $account سے';
  }

  @override
  String get whatFor => 'کس لیے؟ (اختیاری)';

  @override
  String get cashSaleSub => 'فروخت اور منافع میں شمار ہوگا';

  @override
  String get cashInHint => 'مثلاً مالک نے رقم ڈالی';

  @override
  String get cashOutHint => 'مثلاً عملے کی چائے';

  @override
  String get cashInHandNow => 'اب ہاتھ میں نقد';

  @override
  String get expensesComing => 'دکان کے خرچے اگلی اپڈیٹ میں۔';

  @override
  String get catRent => 'کرایہ';

  @override
  String get catElectricity => 'بجلی';

  @override
  String get catGas => 'گیس';

  @override
  String get catSalary => 'عملے کی تنخواہ';

  @override
  String get catTransport => 'کرایہ گاڑی';

  @override
  String get catSupplies => 'دکان کا سامان';

  @override
  String get catTea => 'چائے اور کھانا';

  @override
  String get catBankCharges => 'بینک چارجز';

  @override
  String get catOther => 'دیگر';

  @override
  String get spentThisMonth => 'اس مہینے خرچ';

  @override
  String spentIn(String month) {
    return '$month میں خرچ';
  }

  @override
  String monthAmount(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String get category => 'قسم';

  @override
  String get newCategory => 'نئی قسم';

  @override
  String get categoryNameHint => 'مثلاً مرمت';

  @override
  String get billsComingUp => 'آنے والے بل';

  @override
  String get noBills => 'کوئی بل نہیں۔ کرایہ، بجلی یا انٹرنیٹ کا بل شامل کریں۔';

  @override
  String get addBill => 'بل شامل کریں';

  @override
  String get billName => 'بل کا نام';

  @override
  String get billNameHint => 'مثلاً بجلی کا بل';

  @override
  String get everyMonth => 'ہر مہینے';

  @override
  String get addExpense => 'خرچ شامل کریں';

  @override
  String get noExpensesMonth => 'اس مہینے کوئی خرچ نہیں';

  @override
  String get billSaved => 'بل محفوظ';

  @override
  String billOverdue(String date) {
    return '$date کو واجب تھا';
  }

  @override
  String get removeBill => 'بل ہٹائیں';

  @override
  String get chooseCategory => 'قسم چنیں';

  @override
  String get slipCreditEntry => 'ادھار اندراج';

  @override
  String get slipPaymentReceived => 'ادائیگی وصول';

  @override
  String get slipPurchase => 'خریداری';

  @override
  String get slipPaymentMade => 'ادائیگی کی گئی';

  @override
  String get slipOpening => 'پرانا بیلنس';

  @override
  String get previousBalance => 'پچھلا بیلنس';

  @override
  String get totalDueNow => 'اب کل واجب';

  @override
  String get balanceNow => 'اب بیلنس';

  @override
  String get advanceNow => 'ہمارے پاس ایڈوانس';

  @override
  String get allSettled => 'حساب برابر';

  @override
  String get scanToPay => 'ادائیگی کے لیے اسکین کریں';

  @override
  String payVia(String accounts) {
    return 'ادائیگی: $accounts';
  }

  @override
  String entryNo(String no) {
    return 'اندراج #$no';
  }

  @override
  String get shareThisEntry => 'یہ اندراج بھیجیں';

  @override
  String whatsappDirect(String name) {
    return '$name کو سیدھا واٹس ایپ';
  }

  @override
  String whatsappDirectSub(String name) {
    return '$name کی چیٹ میں یہ پرچی کھلے گی';
  }

  @override
  String get whatsappNoPhoneSub =>
      'سیدھا چیٹ میں بھیجنے کے لیے موبائل نمبر شامل کریں';

  @override
  String get otherApps => 'دوسری ایپس';

  @override
  String get saveImage => 'تصویر محفوظ کریں';

  @override
  String get pdf => 'PDF';

  @override
  String get smsText => 'SMS پیغام';

  @override
  String get savedCopy => 'محفوظ ہو گیا';

  @override
  String get sendSlipOnWhatsapp => 'واٹس ایپ پر پرچی بھیجیں';

  @override
  String get sentToOtherApps => 'واٹس ایپ نہیں ملا۔ بھیجنے کے لیے ایپ چنیں۔';

  @override
  String get statementPdf => 'اسٹیٹمنٹ PDF';

  @override
  String get thisMonth => 'اس مہینے';

  @override
  String get last3Months => 'پچھلے 3 مہینے';

  @override
  String get customRange => 'اپنی تاریخیں';

  @override
  String get accountStatement => 'کھاتے کی تفصیل';

  @override
  String get openingCol => 'شروع کا بیلنس';

  @override
  String get gaveGotCol => 'دیا / لیا';

  @override
  String get boughtPaidCol => 'خریدا / ادا کیا';

  @override
  String get dueNow => 'اب واجب';

  @override
  String get youOweNow => 'آپ کو دینے ہیں';

  @override
  String get detailsCol => 'تفصیل';

  @override
  String get gaveCol => 'دیا';

  @override
  String get gotCol => 'لیا';

  @override
  String get openingBalanceRow => 'شروع کا بیلنس';

  @override
  String payNoteDateVia(String amount, String date, String accounts) {
    return 'براہ کرم $amount $date تک $accounts یا دکان پر ادا کریں۔';
  }

  @override
  String payNoteDate(String amount, String date) {
    return 'براہ کرم $amount $date تک ادا کریں۔';
  }

  @override
  String payNoteVia(String amount, String accounts) {
    return 'براہ کرم $amount $accounts یا دکان پر ادا کریں۔';
  }

  @override
  String payNote(String amount) {
    return 'براہ کرم $amount جلد ادا کریں۔';
  }

  @override
  String pageOf(int page, int pages) {
    return 'صفحہ $page از $pages · Galla سے بنایا گیا';
  }

  @override
  String get includeBillPhotos => 'بل کی تصویریں شامل کریں';

  @override
  String get savePdf => 'PDF محفوظ کریں';

  @override
  String get shareOtherApps => 'دوسری ایپس پر بھیجیں';

  @override
  String whatsappName(String name) {
    return '$name کو واٹس ایپ';
  }

  @override
  String get billPhotos => 'بل کی تصویریں';

  @override
  String get editLog => 'محفوظ کرنے کے بعد تبدیلیاں';

  @override
  String get noEntriesInRange => 'ان تاریخوں میں کوئی اندراج نہیں';

  @override
  String statementMessage(String shop, String period, String balance) {
    return '$shop: آپ کی اسٹیٹمنٹ، $period۔ بیلنس: $balance۔';
  }

  @override
  String get stmtBoughtCol => 'خریدا';

  @override
  String get stmtPaidCol => 'ادا کیا';

  @override
  String get paymentReminder => 'ادائیگی کی یاد دہانی';

  @override
  String reminderTo(String name, String amount) {
    return '$name کو · $amount واجب';
  }

  @override
  String get messagePreview => 'پیغام کی جھلک';

  @override
  String reminderGreeting(String name) {
    return 'السلام علیکم $name بھائی،';
  }

  @override
  String reminderBalanceDue(String shop, String amount, String date) {
    return '$shop پر آپ کا بقایا $amount ہے، آخری تاریخ $date۔';
  }

  @override
  String reminderBalance(String shop, String amount) {
    return '$shop پر آپ کا بقایا $amount ہے۔';
  }

  @override
  String reminderPayVia(String accounts) {
    return '$accounts سے یا دکان پر ادائیگی کریں۔';
  }

  @override
  String get reminderPayShop => 'مہربانی کر کے جلد دکان پر ادا کر دیں۔';

  @override
  String get statementAttached => 'اسٹیٹمنٹ ساتھ ہے (PDF)۔';

  @override
  String get sentWithGalla => 'Galla سے بھیجا گیا';

  @override
  String get setDate => 'تاریخ رکھیں';

  @override
  String get remindMeToCollect => 'وصولی کی یاد دلائیں';

  @override
  String get everySaturdayUntilPaid => 'ادائیگی تک ہر ہفتے';

  @override
  String get attachPdfStatement => 'PDF اسٹیٹمنٹ ساتھ لگائیں';

  @override
  String get last30DaysEntries => 'پچھلے 30 دن کے اندراج';

  @override
  String get sms => 'SMS';

  @override
  String get sendOnWhatsapp => 'واٹس ایپ پر بھیجیں';

  @override
  String get nothingDue => 'ابھی کچھ واجب نہیں';

  @override
  String get remindersTitle => 'یاد دہانیاں';

  @override
  String phoneAlertAt(String time) {
    return 'روزانہ $time بجے فون الرٹ';
  }

  @override
  String get phoneAlertOff => 'فون الرٹ بند ہیں';

  @override
  String get reminderSettings => 'یاد دہانی کی ترتیبات';

  @override
  String get filterCollect => 'وصولی';

  @override
  String get filterPay => 'ادائیگی';

  @override
  String get filterBills => 'بل';

  @override
  String get filterTodo => 'کرنے کے کام';

  @override
  String todaySection(String date) {
    return 'آج · $date';
  }

  @override
  String get thisWeek => 'اس ہفتے';

  @override
  String get laterSection => 'بعد میں';

  @override
  String collectFrom(String name) {
    return '$name سے وصول کریں';
  }

  @override
  String payTo(String name) {
    return '$name کو ادا کریں';
  }

  @override
  String get promisedToday => 'آج کا وعدہ';

  @override
  String promisedOn(String date) {
    return 'وعدہ $date';
  }

  @override
  String overdueSince(String date) {
    return 'تاخیر · $date';
  }

  @override
  String get everyDay => 'روزانہ';

  @override
  String get everyWeek => 'ہر ہفتے';

  @override
  String get markDone => 'ہو گیا';

  @override
  String get markedDone => 'مکمل ہو گیا';

  @override
  String get addReminder => 'یاد دہانی شامل کریں';

  @override
  String get noReminders =>
      'ابھی کوئی یاد دہانی نہیں۔ نئی شامل کریں یا گاہک پر وصولی کی تاریخ رکھیں۔';

  @override
  String get reminderWho => 'کون';

  @override
  String get chooseParty => 'چنیں';

  @override
  String get whatToDo => 'کیا کرنا ہے';

  @override
  String get whatToDoHint => 'مثلاً کنولا تیل منگوانا';

  @override
  String get repeatLabel => 'دہرائیں';

  @override
  String get noRepeat => 'ایک بار';

  @override
  String get reminderSaved => 'یاد دہانی شامل ہو گئی';

  @override
  String get dailyAlert => 'روزانہ فون الرٹ';

  @override
  String get dailyAlertSub => 'اس دن کے واجبات کا ایک خلاصہ';

  @override
  String get alertTime => 'الرٹ کا وقت';

  @override
  String filterAllCount(int count) {
    return 'سب $count';
  }

  @override
  String get notifTodayTitle => 'آج کی یاد دہانیاں';

  @override
  String notifCollect(String amount, int count) {
    return '$count گاہکوں سے $amount وصول کریں';
  }

  @override
  String notifPay(String amount, int count) {
    return '$count سپلائرز کو $amount ادا کریں';
  }

  @override
  String notifBills(int count) {
    return '$count بل واجب';
  }

  @override
  String notifTodos(int count) {
    return '$count کام';
  }

  @override
  String get notifChannel => 'یاد دہانیاں';

  @override
  String get notifChannelDesc => 'وصولی، بل اور کام';

  @override
  String get reportPdfExcel => 'PDF / Excel';

  @override
  String get rangeWeek => 'اس ہفتے';

  @override
  String get rangeMonth => 'مہینہ';

  @override
  String get creditVsCollected => 'دیا گیا ادھار بمقابلہ وصولی';

  @override
  String legendGave(String amount) {
    return 'دیا $amount';
  }

  @override
  String legendGot(String amount) {
    return 'لیا $amount';
  }

  @override
  String get duesByAge => 'بقایا کی عمر';

  @override
  String get age0to30 => '0–30 دن';

  @override
  String get age31to60 => '31–60 دن';

  @override
  String get age60plus => '60+ دن';

  @override
  String get highestDues => 'سب سے زیادہ بقایا';

  @override
  String get noDues => 'ابھی کسی پر بقایا نہیں';

  @override
  String get exportReport => 'رپورٹ بھیجیں';

  @override
  String get exportPdfSub => 'خلاصہ، بقایا کی عمر اور سب بقایا دار';

  @override
  String get excel => 'Excel';

  @override
  String get exportExcelSub => 'اندراج اور بیلنس، Excel یا Sheets میں کھولیں';

  @override
  String get reportTitle => 'رپورٹ';

  @override
  String get everyoneWhoOwes => 'سب بقایا دار';

  @override
  String get sheetEntries => 'اندراج';

  @override
  String get sheetBalances => 'بیلنس';

  @override
  String get colType => 'قسم';

  @override
  String get colPhone => 'فون';

  @override
  String get colWho => 'گاہک / سپلائر';

  @override
  String weekOf(String start, String end) {
    return '$start–$end';
  }

  @override
  String get profit => 'منافع';

  @override
  String profitSub(String month) {
    return '$month · فروخت میں سے لاگت اور خرچے';
  }

  @override
  String get sales => 'فروخت';

  @override
  String get cogs => 'بیچے گئے مال کی لاگت';

  @override
  String get grossProfit => 'مجموعی منافع';

  @override
  String get netProfit => 'خالص منافع';

  @override
  String get profitByWeek => 'ہفتہ وار منافع';

  @override
  String weekN(int n) {
    return 'ہفتہ $n';
  }

  @override
  String get mostProfitableItems => 'سب سے زیادہ منافع والی اشیاء';

  @override
  String soldEach(String qty, String amount) {
    return '$qty بکے · $amount فی عدد';
  }

  @override
  String noItemCost(String amount) {
    return '$amount کی فروخت میں اشیاء کی لاگت نہیں، اس لیے منافع زیادہ لگ سکتا ہے۔ اصل منافع کے لیے خرید قیمت والی اشیاء شامل کریں۔';
  }

  @override
  String get noProfitItems =>
      'خرید قیمت والی اشیاء بیچیں تاکہ پتا چلے کون سی زیادہ کماتی ہیں';

  @override
  String get previousMonth => 'پچھلا مہینہ';

  @override
  String get nextMonth => 'اگلا مہینہ';

  @override
  String get profitThisMonth => 'اس مہینے کا منافع';

  @override
  String get products => 'اشیاء';

  @override
  String get productsSub => 'کسی بھی اندراج میں چنیں، لکھنا نہیں پڑے گا';

  @override
  String productsLearnedSub(int count, int voice) {
    return '$count اشیاء · $voice آواز سے سیکھی';
  }

  @override
  String get listBuildsItself => 'آپ کی فہرست خود بنتی ہے';

  @override
  String get listBuildsItselfSub =>
      'آپ جو بھی نئی چیز بولیں، اس کی اکائی اور آخری قیمت محفوظ ہو جاتی ہے۔ اگلی بار بس کہیں “دال آدھا کلو”۔';

  @override
  String get searchProducts => 'اشیاء تلاش کریں';

  @override
  String allCount(int count) {
    return 'سب · $count';
  }

  @override
  String lowStockCount(int count) {
    return 'کم اسٹاک · $count';
  }

  @override
  String get productCol => 'شے';

  @override
  String get sellPriceCol => 'فروخت قیمت';

  @override
  String buyAt(String amount) {
    return 'خرید $amount';
  }

  @override
  String soldTimes(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بار بکا',
      one: 'ایک بار بکا',
    );
    return '$_temp0 · $when';
  }

  @override
  String addedByYou(String date) {
    return 'آپ نے شامل کیا · $date';
  }

  @override
  String get voiceTag => 'آواز';

  @override
  String get noPrice => 'قیمت نہیں';

  @override
  String perUnit(String amount, String unit) {
    return '$amount / $unit';
  }

  @override
  String stockLeft(String qty) {
    return '$qty باقی';
  }

  @override
  String get outOfStock => 'اسٹاک ختم';

  @override
  String get noProducts =>
      'ابھی کوئی شے نہیں۔ جو بیچتے ہیں شامل کریں، یا بل بناتے ہوئے خود بھر جائیں گی۔';

  @override
  String get noProductsMatch => 'کچھ نہیں ملا';

  @override
  String get addProduct => 'شے شامل کریں';

  @override
  String get newProduct => 'نئی شے';

  @override
  String get editProduct => 'شے میں تبدیلی';

  @override
  String get productName => 'شے کا نام';

  @override
  String get productNameHint => 'مثلاً چینی 1 کلو';

  @override
  String get size => 'سائز';

  @override
  String get sizeHint => 'مثلاً 3 لیٹر';

  @override
  String get sellPrice => 'فروخت قیمت';

  @override
  String get buyPrice => 'خرید قیمت';

  @override
  String sellPricePer(String unit) {
    return 'فروخت قیمت / $unit';
  }

  @override
  String buyPricePer(String unit) {
    return 'خرید قیمت / $unit';
  }

  @override
  String profitEach(String amount) {
    return 'منافع $amount فی عدد';
  }

  @override
  String lossEach(String amount) {
    return 'نقصان $amount فی عدد: خرید قیمت فروخت سے زیادہ ہے';
  }

  @override
  String get unitLabel => 'کس حساب سے بکتی ہے';

  @override
  String get stockNow => 'موجودہ اسٹاک';

  @override
  String get stockHint => 'گنتی نہیں';

  @override
  String get lowStockAt => 'کم اسٹاک کی حد';

  @override
  String get barcode => 'بارکوڈ';

  @override
  String barcodeUsed(String name) {
    return '$name کا یہی بارکوڈ ہے';
  }

  @override
  String get expiry => 'میعاد';

  @override
  String get pickMonth => 'مہینہ چنیں';

  @override
  String get otherNames => 'دوسرے نام';

  @override
  String get otherNamesSub => 'لکھنے یا بولنے پر گلہ انہیں پہچانتا ہے';

  @override
  String get addName => 'نام شامل کریں';

  @override
  String get mergeWith => 'ملا دیں…';

  @override
  String get mergeWithSub =>
      'ایک ہی چیز دو بار محفوظ ہے؟ دوسری کو اس میں ملا دیں۔';

  @override
  String mergeTitle(String other, String keep) {
    return '$other کو $keep میں ملائیں؟';
  }

  @override
  String mergeBody(String other, String keep) {
    return 'اس کی فروخت، اسٹاک اور نام $keep میں چلے جائیں گے۔ “$other” اس کا دوسرا نام بن جائے گا۔';
  }

  @override
  String get merge => 'ملائیں';

  @override
  String get merged => 'ملا دیا';

  @override
  String get deleteProduct => 'شے حذف کریں';

  @override
  String deleteProductTitle(String name) {
    return '$name حذف کریں؟';
  }

  @override
  String get deleteProductBody =>
      'یہ فہرست سے ہٹ جائے گی۔ پرانے بلوں میں لائنیں رہیں گی۔';

  @override
  String productDeleted(String name) {
    return '$name حذف ہو گئی';
  }

  @override
  String get saveProduct => 'شے محفوظ کریں';

  @override
  String soldStats(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بار بکا',
      one: 'ایک بار بکا',
    );
    return '$_temp0 · آخری $when';
  }

  @override
  String get unitPiece => 'عدد';

  @override
  String get unitKg => 'کلو';

  @override
  String get unitG => 'گرام';

  @override
  String get unitLitre => 'لیٹر';

  @override
  String get unitMl => 'ملی لیٹر';

  @override
  String get unitDozen => 'درجن';

  @override
  String get unitPack => 'پیکٹ';

  @override
  String get unitBottle => 'بوتل';

  @override
  String get unitBag => 'بوری';

  @override
  String get unitTin => 'ڈبہ';

  @override
  String get unitBundle => 'گڈی';

  @override
  String get unitMetre => 'میٹر';

  @override
  String get catOilGhee => 'تیل اور گھی';

  @override
  String get catFlourRice => 'آٹا اور چاول';

  @override
  String get catDaal => 'دالیں';

  @override
  String get catSugarTea => 'چینی اور چائے';

  @override
  String get catSpices => 'مصالحے';

  @override
  String get catSoap => 'صابن اور سرف';

  @override
  String get catDrinks => 'مشروبات';

  @override
  String get catSnacks => 'اسنیکس اور بسکٹ';

  @override
  String get catDairy => 'دودھ اور انڈے';

  @override
  String get catTablets => 'گولیاں';

  @override
  String get catSyrups => 'شربت';

  @override
  String get catInjections => 'انجکشن';

  @override
  String get catBabyCare => 'بچوں کی اشیاء';

  @override
  String get catFirstAid => 'ابتدائی طبی امداد';

  @override
  String get catPhones => 'فون';

  @override
  String get catChargers => 'چارجر اور کیبل';

  @override
  String get catCovers => 'کور';

  @override
  String get catLoad => 'کارڈ اور لوڈ';

  @override
  String get catBread => 'ڈبل روٹی';

  @override
  String get catCakes => 'کیک اور مٹھائی';

  @override
  String get catMen => 'مردانہ';

  @override
  String get catWomen => 'زنانہ';

  @override
  String get catKids => 'بچے';

  @override
  String get catUnstitched => 'ان سلا';

  @override
  String get catTools => 'اوزار';

  @override
  String get catPaint => 'پینٹ';

  @override
  String get catElectric => 'بجلی کا سامان';

  @override
  String get catPlumbing => 'پلمبنگ';

  @override
  String restock(String names) {
    return '$names دوبارہ منگوائیں';
  }

  @override
  String lowOnStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count چیزوں کا اسٹاک کم',
      one: '1 چیز کا اسٹاک کم',
    );
    return '$_temp0';
  }

  @override
  String andMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String get newBill => 'نیا بل';

  @override
  String get newBillSub =>
      'اشیاء چنیں، پھر ادھار یا نقد فروخت کے طور پر محفوظ کریں';

  @override
  String get walkIn => 'عام گاہک';

  @override
  String get pickCustomer => 'گاہک چنیں';

  @override
  String inThisBill(int count) {
    return 'اس بل میں · $count';
  }

  @override
  String get amountCol => 'رقم';

  @override
  String eachPrice(String amount) {
    return '$amount فی عدد';
  }

  @override
  String get total => 'کل';

  @override
  String addToKhata(String amount) {
    return '$amount کھاتے میں ڈالیں';
  }

  @override
  String get paidNow => 'ابھی ادا';

  @override
  String addItemNamed(String name) {
    return '$name شامل کریں';
  }

  @override
  String get less => 'کم';

  @override
  String onlyLeft(String qty) {
    return 'صرف $qty باقی';
  }

  @override
  String get editLine => 'لائن بدلیں';

  @override
  String get quantity => 'مقدار';

  @override
  String pricePer(String unit) {
    return 'قیمت / $unit';
  }

  @override
  String get removeLine => 'ہٹائیں';

  @override
  String get noProductsYetBill =>
      'ابھی کوئی شے نہیں۔ پہلے جو بیچتے ہیں شامل کریں۔';

  @override
  String get pickFromProducts => 'اشیاء سے چنیں';

  @override
  String get moreQty => 'زیادہ';

  @override
  String get supplierBill => 'سپلائر کا بل';

  @override
  String get customerBill => 'گاہک کا بل';

  @override
  String get flash => 'روشنی';

  @override
  String get pickFromGallery => 'گیلری سے چنیں';

  @override
  String get takePhoto => 'تصویر لیں';

  @override
  String get typeInstead => 'لکھ کر ڈالیں';

  @override
  String get fitBillHint => 'بل کو کونوں کے اندر رکھیں';

  @override
  String get cameraDenied => 'بل اسکین کرنے کے لیے کیمرے کی اجازت دیں';

  @override
  String get cameraMissing => 'کیمرا دستیاب نہیں۔ تصویر چنیں یا لکھ کر ڈالیں۔';

  @override
  String get tryAgain => 'دوبارہ کوشش کریں';

  @override
  String get photoNotRead => 'یہ تصویر نہیں کھلی';

  @override
  String get removePhoto => 'تصویر ہٹائیں';

  @override
  String get zoom => 'بڑا کریں';

  @override
  String get handwrittenBill => 'ہاتھ سے لکھا بل';

  @override
  String get handBillSub => 'تصویر محفوظ · بس کل رقم لکھیں';

  @override
  String get handBillSubNoPhoto => 'بل کی کل رقم لکھیں';

  @override
  String get cashSaleCaps => 'نقد فروخت';

  @override
  String get couldNotRead =>
      'لکھائی نہیں پڑھی جا سکی۔ تصویر اس اندراج کے ساتھ رہے گی۔';

  @override
  String get pickSupplier => 'سپلائر چنیں';

  @override
  String get billTotal => 'بل کی کل رقم';

  @override
  String get addItemsNow => 'ابھی اشیاء ڈالیں';

  @override
  String get orLaterFromBills => 'یا بعد میں \"مکمل کرنے والے بل\" سے';

  @override
  String boughtAmount(String amount) {
    return 'خریدا $amount';
  }

  @override
  String creditAmount(String amount) {
    return 'ادھار $amount';
  }

  @override
  String cashSaleAmount(String amount) {
    return 'نقد فروخت $amount';
  }

  @override
  String get paidForBill => 'بل کی ادائیگی';

  @override
  String get billsToComplete => 'مکمل کرنے والے بل';

  @override
  String billsToCompleteCount(int count) {
    return 'مکمل کرنے والے بل · $count';
  }

  @override
  String get billsToCompleteSub =>
      'کل رقم اور تصویر کے ساتھ محفوظ۔ فرصت میں اشیاء ڈالیں۔';

  @override
  String get balancesAlreadyRight =>
      'بیلنس پہلے سے درست ہیں۔ اشیاء صرف تفصیل بڑھاتی ہیں۔';

  @override
  String get addDetails => 'تفصیل ڈالیں';

  @override
  String get remindAt9 => 'اگر بل باقی ہوں تو گلہ رات 9 بجے یاد دلاتا ہے';

  @override
  String get noBillsWaiting =>
      'کوئی بل باقی نہیں۔ صرف کل رقم اور تصویر والے بل یہاں دکھتے ہیں۔';

  @override
  String get addBillDetails => 'بل کی تفصیل';

  @override
  String itemsOfTotal(String items, String total) {
    return 'اشیاء $items از کل بل $total';
  }

  @override
  String amountLeft(String amount) {
    return '$amount باقی';
  }

  @override
  String amountOver(String amount) {
    return '$amount زیادہ';
  }

  @override
  String get addItemSearch => 'شے ڈالیں: تلاش کریں یا بارکوڈ اسکین کریں';

  @override
  String itemsCaps(int count) {
    return 'اشیاء · $count';
  }

  @override
  String get later => 'بعد میں';

  @override
  String get saveDetails => 'تفصیل محفوظ کریں';

  @override
  String get detailsSaved => 'بل کی تفصیل محفوظ';

  @override
  String notifBillsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بل اشیاء کے منتظر ہیں',
      one: '1 بل اشیاء کا منتظر ہے',
    );
    return '$_temp0';
  }

  @override
  String newProductNamed(String name) {
    return 'نئی شے: $name';
  }

  @override
  String billTotalStays(String amount) {
    return 'اشیاء میل نہیں کھاتیں؟ بل کی کل رقم $amount ہی رہے گی۔';
  }

  @override
  String get checkBillDetails => 'بل کی تفصیل دیکھیں';

  @override
  String get readFromPhoto => 'تصویر سے پڑھا · درست کرنے کے لیے ٹیپ کریں';

  @override
  String get readingBill => 'بل پڑھا جا رہا ہے…';

  @override
  String get newSupplierWillSave => 'نیا سپلائر · آپ کی فہرست میں محفوظ ہوگا';

  @override
  String get newCustomerWillSave => 'نیا گاہک · آپ کی فہرست میں محفوظ ہوگا';

  @override
  String invoiceNo(String no) {
    return 'انوائس # $no';
  }

  @override
  String get netValueCaps => 'کل قیمت';

  @override
  String qtyTimesRate(String qty, String rate) {
    return '$qty × $rate';
  }

  @override
  String get itemsMatch => 'اشیاء میل کھاتی ہیں';

  @override
  String itemsComeTo(String amount) {
    return 'اشیاء $amount بنتی ہیں';
  }

  @override
  String get handwrittenCheck => 'ہاتھ سے لکھا، براہِ کرم دیکھ لیں';

  @override
  String addToNamesKhata(String name) {
    return '$name کے کھاتے میں ڈالیں';
  }

  @override
  String get payByReminderSet => 'ادائیگی کی تاریخ بل سے · یاد دہانی لگ گئی';

  @override
  String productsAddedRates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اشیاء قیمتوں سمیت آپ کی فہرست میں شامل',
      one: '1 شے قیمت سمیت آپ کی فہرست میں شامل',
    );
    return '$_temp0';
  }

  @override
  String skippedBuyer(String name) {
    return '\"Sale To: $name\" چھوڑ دیا (آپ کی اپنی دکان)';
  }

  @override
  String get retake => 'دوبارہ لیں';

  @override
  String saveAmount(String amount) {
    return '$amount محفوظ کریں';
  }

  @override
  String get changeItem => 'شے بدلیں';

  @override
  String get itemName => 'شے کا نام';

  @override
  String get labelAndBarcode => 'لیبل + بارکوڈ';

  @override
  String get fitLabelHint => 'لیبل کونوں کے اندر رکھیں';

  @override
  String get pointAtBarcode => 'بارکوڈ کی طرف کیمرہ کریں';

  @override
  String get barcodeFoundTakeLabel => 'بارکوڈ مل گیا · لیبل کی تصویر لیں';

  @override
  String get noBarcodeFound => 'بارکوڈ نہیں ملا۔ قریب سے دوبارہ کوشش کریں۔';

  @override
  String get scanProduct => 'شے اسکین کریں';

  @override
  String get scanBarcode => 'بارکوڈ اسکین کریں';

  @override
  String get filledFromLabel => 'لیبل سے بھرا · دیکھ کر محفوظ کریں';

  @override
  String barcodeSavedNote(String code) {
    return 'بارکوڈ $code محفوظ۔ اگلی بار بل میں ڈالنے کے لیے اسکین کریں۔';
  }

  @override
  String get fromLabel => 'لیبل سے';

  @override
  String get labelMrp => 'لیبل کی قیمت';

  @override
  String get lastBill => 'پچھلا بل';

  @override
  String get checkTag => 'دیکھ لیں';

  @override
  String buyPriceFromBill(String name, String no) {
    return 'خرید قیمت $name کے بل #$no سے ملی';
  }

  @override
  String buyPriceFromLastBill(String name) {
    return 'خرید قیمت $name کے پچھلے بل سے ملی';
  }

  @override
  String expiryAlertNote(String month) {
    return '$month سے 30 دن پہلے میعاد کی یاد دہانی';
  }

  @override
  String checkExpiry(String names) {
    return 'میعاد دیکھیں: $names';
  }

  @override
  String expiringSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اشیاء کی میعاد 30 دن میں ختم',
      one: '1 شے کی میعاد 30 دن میں ختم',
    );
    return '$_temp0';
  }

  @override
  String get speakEntrySub => 'اردو، ہندی یا انگریزی';

  @override
  String get listening => 'سن رہا ہے…';

  @override
  String get tapMicToSpeak => 'مائیک دبا کر بولیں';

  @override
  String get gallaUnderstood => 'گلہ نے سمجھا';

  @override
  String noteAndDay(String note, String day) {
    return 'نوٹ: $note · $day';
  }

  @override
  String savingInEdit(int seconds) {
    return '$seconds سیکنڈ میں محفوظ · بدلنے کے لیے Edit دبائیں';
  }

  @override
  String get youCanAlsoSay => 'آپ یہ بھی کہہ سکتے ہیں';

  @override
  String get voiceExampleGot => '“ثنا نے 5000 دیے” ← آپ کو ملے';

  @override
  String get voiceExampleGave => '“حمزہ 650 ادھار” ← آپ نے دیے';

  @override
  String get voiceExamplePaid =>
      '“عثمان ٹریڈرز کو 3500 دیے” ← سپلائر کو ادائیگی';

  @override
  String get saveNow => 'ابھی محفوظ کریں';

  @override
  String get didntCatch => 'سمجھ نہیں آیا۔ مائیک دبا کر دوبارہ بولیں۔';

  @override
  String get whoIsIt => 'کون ہے؟';

  @override
  String get someoneElse => 'کوئی اور';

  @override
  String get sayTheAmount => 'رقم سنائی نہیں دی۔ دوبارہ بولیں یا Edit دبائیں۔';

  @override
  String get gaveOrGot => 'پیسے کس طرف گئے؟';

  @override
  String get micDenied => 'بول کر اندراج کے لیے مائیک کی اجازت دیں۔';

  @override
  String get voiceOnlineNotice =>
      'آپ کی آواز کو Google متن میں بدلتا ہے۔ اسے فون پر ہی رکھنے کے لیے آف لائن آواز ڈاؤن لوڈ کریں۔';

  @override
  String get speak => 'بولیں';

  @override
  String get voiceBill => 'آواز سے بل';

  @override
  String get voiceBillSub => 'ہر چیز بولیں: نام · مقدار · قیمت';

  @override
  String get voiceBillMoreSub => 'چیزیں بولیں، گلہ بل لکھ دے گا';

  @override
  String billSoFar(int count) {
    return 'اب تک بل · $count';
  }

  @override
  String get holdMicToSpeak => 'مائیک دبائے رکھیں اور بولیں';

  @override
  String get tapMicToStart => 'شروع کرنے کے لیے مائیک دبائیں';

  @override
  String get listeningLift => 'سن رہا ہے… ختم ہو تو انگلی اٹھا لیں';

  @override
  String get listeningTapStop => 'سن رہا ہے… روکنے کے لیے دبائیں';

  @override
  String get worksOfflineLangs =>
      'بغیر انٹرنیٹ چلتا ہے · اردو، ہندی یا انگریزی';

  @override
  String get needsInternetLangs =>
      'اس فون پر انٹرنیٹ چاہیے · اردو، ہندی یا انگریزی';

  @override
  String get voiceBillTip => 'مائیک دبائے رکھیں اور کہیں: دال آدھا کلو 150';

  @override
  String get checkAndSave => 'دیکھیں اور محفوظ کریں';

  @override
  String get discardThisBill => 'یہ بل ختم کر دیں؟';

  @override
  String get discardBillBody => 'بولی گئی لائنیں ختم ہو جائیں گی۔';

  @override
  String get keep => 'رکھیں';

  @override
  String voiceBillToday(String time) {
    return 'آواز سے بل · آج $time';
  }

  @override
  String linesNeedPrice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count لائنوں کی قیمت چاہیے۔ ٹھیک کرنے کے لیے دبائیں۔',
      one: '1 لائن کی قیمت چاہیے۔ ٹھیک کرنے کے لیے دبائیں۔',
    );
    return '$_temp0';
  }

  @override
  String linesNeedCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count لائنیں دیکھنی ہیں۔ ٹھیک کرنے کے لیے دبائیں۔',
      one: '1 لائن دیکھنی ہے۔ ٹھیک کرنے کے لیے دبائیں۔',
    );
    return '$_temp0';
  }

  @override
  String get priceNotHeard => 'قیمت سنائی نہیں دی';

  @override
  String useAmount(String amount) {
    return '$amount لگائیں';
  }

  @override
  String lastTimeAmount(String amount) {
    return 'پچھلی بار $amount';
  }

  @override
  String get whichItem => 'کون سی چیز؟';

  @override
  String get newItem => 'نئی چیز';

  @override
  String get newItemTag => 'نئی';

  @override
  String get addByVoice => 'بول کر شامل کریں';

  @override
  String get typeAnItem => 'چیز لکھیں';

  @override
  String whenPriced(String names) {
    return '+ $names قیمت لگنے پر';
  }

  @override
  String get fixThisLine => 'یہ لائن ٹھیک کریں';

  @override
  String heardText(String text) {
    return 'سنا: “$text”';
  }

  @override
  String priceIn(String symbol) {
    return 'قیمت ($symbol)';
  }

  @override
  String lastSoldFor(String amount, String date) {
    return 'پچھلی بار $amount میں بکا · $date';
  }

  @override
  String lastPriceFor(String amount) {
    return 'پچھلی قیمت $amount';
  }

  @override
  String get saveLine => 'لائن محفوظ کریں';

  @override
  String get voiceSettings => 'آواز';

  @override
  String get voiceSettingsSub => 'زبان، مائیک کا طریقہ، قیمت کی جانچ';

  @override
  String get voiceLanguage => 'زبان';

  @override
  String get langAuto => 'خودکار';

  @override
  String get langUrdu => 'اردو';

  @override
  String get langHindi => 'ہندی';

  @override
  String get langEnglish => 'انگریزی';

  @override
  String get micStyle => 'مائیک کا طریقہ';

  @override
  String get holdToTalk => 'دبا کر بولیں';

  @override
  String get tapStartStop => 'شروع کے لیے دبائیں / روکنے کے لیے دبائیں';

  @override
  String get offlineVoice => 'بغیر انٹرنیٹ آواز';

  @override
  String get offlineVoiceSub =>
      'گلہ فون کی اپنی وائس ٹائپنگ استعمال کرتا ہے۔ فون کی آواز کی سیٹنگز میں اردو یا ہندی آف لائن شامل کریں۔';

  @override
  String get priceCheckWarning => 'قیمت کی جانچ کی تنبیہ';

  @override
  String get priceCheckSub => 'قیمت پچھلی سے بہت مختلف ہو تو پیلا';

  @override
  String get sayAgain => 'دوبارہ بولیں';

  @override
  String get myShopCaps => 'میری دکان';

  @override
  String get appCaps => 'ایپ';

  @override
  String get helpCaps => 'مدد';

  @override
  String get businessProfile => 'کاروبار کی معلومات';

  @override
  String get addShopDetails => 'دکان کا نام اور فون لکھیں';

  @override
  String get paymentQrOnSlips => 'رسید پر ادائیگی کا QR';

  @override
  String qrOnEverySlip(String name) {
    return '$name · ہر رسید اور PDF پر';
  }

  @override
  String get qrOnSlipsOn => 'ہر رسید اور PDF پر';

  @override
  String get addQrHint => 'اپنا ایزی پیسہ، جاز کیش یا بینک QR لگائیں';

  @override
  String productsCountLow(int count, int low) {
    return '$count چیزیں · $low کم اسٹاک';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count چیزیں',
      zero: 'ابھی کوئی چیز نہیں',
    );
    return '$_temp0';
  }

  @override
  String get languageAndCurrency => 'زبان اور کرنسی';

  @override
  String languageCurrencySub(String language, String currency) {
    return '$language · $currency';
  }

  @override
  String get pinAndFingerprint => 'PIN + فنگر پرنٹ';

  @override
  String get backupTitle => 'بیک اپ';

  @override
  String get backupSubOff => 'اپنی گوگل ڈرائیو پر کاپی رکھیں';

  @override
  String get importFromContacts => 'کانٹیکٹس یا ایکسل سے لائیں';

  @override
  String get soundsTitle => 'آوازیں';

  @override
  String get soundsSub => 'پیسے آنے پر ہلکی آواز';

  @override
  String get sendFeedback => 'رائے بھیجیں';

  @override
  String get sendFeedbackSub => 'بتائیں کیا ٹھیک کریں یا کیا شامل کریں';

  @override
  String get feedbackHint => 'ہم کیا ٹھیک کریں یا کیا شامل کریں؟';

  @override
  String get feedbackSend => 'بھیجیں';

  @override
  String get feedbackSubject => 'گلہ کے بارے میں رائے';

  @override
  String get noEmailApp => 'ای میل ایپ نہیں ملی';

  @override
  String get rateGalla => 'پلے اسٹور پر گلہ کو ریٹ کریں';

  @override
  String get shareGalla => 'کسی دکاندار کو گلہ بھیجیں';

  @override
  String get shareGallaSub => 'واٹس ایپ پر ایپ کا لنک بھیجیں';

  @override
  String shareGallaText(String link) {
    return 'میں اپنی دکان کا کھاتہ گلہ پر رکھتا ہوں۔ مفت، بغیر انٹرنیٹ چلتا ہے: $link';
  }

  @override
  String get toolsCaps => 'مزید ٹولز';

  @override
  String get deleteAllData => 'سارا ڈیٹا مٹائیں';

  @override
  String get deleteAllDataSub => 'اس فون سے ہر کھاتہ، بل اور تصویر ہٹا دیتا ہے';

  @override
  String get deleteAllTitle => 'سب کچھ مٹا دیں؟';

  @override
  String get deleteAllBody =>
      'اس فون پر سارے گاہک، سپلائر، اندراج، بل، چیزیں اور تصاویر ہٹ جائیں گی۔ یہ واپس نہیں ہو سکتا۔';

  @override
  String get typeDeleteToConfirm => 'تصدیق کے لیے DELETE لکھیں';

  @override
  String get deleteEverything => 'سب مٹا دیں';

  @override
  String get address => 'پتہ (اختیاری)';

  @override
  String get printedOnSlipsShort => 'رسیدوں اور PDF پر دکھایا جاتا ہے';

  @override
  String get pickQrImage => 'QR تصویر چنیں';

  @override
  String get changeQr => 'بدلیں';

  @override
  String get removeQr => 'ہٹائیں';

  @override
  String get qrLabel => 'QR پر نام (مثلاً ایزی پیسہ)';

  @override
  String get qrSaved => 'QR محفوظ ہو گیا۔ یہ ہر رسید پر آئے گا۔';

  @override
  String get saved => 'محفوظ ہو گیا';

  @override
  String get comingNext => 'جلد آ رہا ہے';

  @override
  String get enterYourPin => 'اپنا 4 ہندسوں کا PIN لکھیں';

  @override
  String get wrongPin => 'غلط PIN۔ دوبارہ کوشش کریں۔';

  @override
  String pinPaused(String time) {
    return 'بہت زیادہ کوششیں۔ $time بعد دوبارہ کوشش کریں';
  }

  @override
  String get forgotPinGoogle => 'PIN بھول گئے؟ گوگل اکاؤنٹ سے ری سیٹ کریں';

  @override
  String get forgotPinPhone => 'PIN بھول گئے؟ فون کا اسکرین لاک استعمال کریں';

  @override
  String get unlockReason => 'گلہ کھولیں';

  @override
  String get resetPinReason => 'PIN ری سیٹ کرنے کے لیے تصدیق کریں کہ یہ آپ ہیں';

  @override
  String get lockTurnedOff =>
      'ایپ لاک بند ہو گیا۔ More → App lock میں نیا PIN لگائیں۔';

  @override
  String get setPinTitle => '4 ہندسوں کا PIN بنائیں';

  @override
  String get setPinSub => 'گلہ کھولتے وقت یہ لکھنا ہوگا';

  @override
  String get confirmPinTitle => 'PIN دوبارہ لکھیں';

  @override
  String get pinsDontMatch => 'PIN ایک جیسے نہیں۔ دوبارہ شروع کریں۔';

  @override
  String get appLockOnToast => 'ایپ لاک چالو ہے';

  @override
  String get unlockWithFingerprint => 'فنگر پرنٹ سے کھولیں';

  @override
  String get noFingerprintOnPhone => 'اس فون پر فنگر پرنٹ سیٹ نہیں';

  @override
  String get fingerprintReason => 'اپنا فنگر پرنٹ تصدیق کریں';

  @override
  String get lockAfterTitle => 'کب لاک ہو';

  @override
  String get lockRightAway => 'فوراً';

  @override
  String lockAfterSeconds(int count) {
    return '$count سیکنڈ بعد';
  }

  @override
  String lockAfterMinutes(int count) {
    return '$count منٹ بعد';
  }

  @override
  String get changePin => 'PIN بدلیں';

  @override
  String get enterCurrentPin => 'موجودہ PIN لکھیں';

  @override
  String get enterPinToContinue => 'آگے بڑھنے کے لیے PIN لکھیں';

  @override
  String get appLockAbout =>
      'گلہ کھلتے وقت اور کچھ مٹانے سے پہلے PIN مانگتا ہے۔';

  @override
  String get appLockOff => 'بند';

  @override
  String get backupRestoreTitle => 'بیک اپ اور ریسٹور';

  @override
  String get backupRestoreSub => 'فون گم ہو جائے تو بھی آپ کا کھاتہ محفوظ ہے';

  @override
  String backedUpAt(String when) {
    return 'بیک اپ ہو گیا $when';
  }

  @override
  String get notBackedUpYet => 'ابھی بیک اپ نہیں ہوا';

  @override
  String noBackupForDays(int count) {
    return '$count دن سے بیک اپ نہیں';
  }

  @override
  String googleDriveAccount(String email) {
    return 'گوگل ڈرائیو · $email';
  }

  @override
  String get backUpNow => 'ابھی بیک اپ کریں';

  @override
  String get backingUp => 'بیک اپ ہو رہا ہے…';

  @override
  String get backupDone => 'گوگل ڈرائیو پر بیک اپ ہو گیا';

  @override
  String get backupFailed =>
      'بیک اپ مکمل نہیں ہوا۔ انٹرنیٹ چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get backupNotSetUp =>
      'گلہ کے اس ورژن میں گوگل ڈرائیو بیک اپ سیٹ نہیں۔ آپ کا کھاتہ اسی فون پر ہے۔';

  @override
  String get connectFailed => 'گوگل سے رابطہ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get settingsCaps => 'سیٹنگز';

  @override
  String get autoBackupNightly => 'ہر رات خودکار بیک اپ';

  @override
  String get autoBackupNightlySub => 'رات 9 بجے، وائی فائی یا موبائل ڈیٹا پر';

  @override
  String get warnNoBackup => '3 دن بیک اپ نہ ہو تو بتائیں';

  @override
  String get recentBackupsCaps => 'حالیہ بیک اپ';

  @override
  String backupEntriesSize(String entries, String size) {
    return '$entries اندراج · $size';
  }

  @override
  String get backupsLoadFailed => 'بیک اپ لوڈ نہیں ہو سکے۔ انٹرنیٹ چیک کریں۔';

  @override
  String get noBackupsYet => 'اس گوگل اکاؤنٹ میں ابھی کوئی بیک اپ نہیں';

  @override
  String get restoreFromBackup => 'بیک اپ سے واپس لائیں';

  @override
  String get chooseBackup => 'بیک اپ چنیں';

  @override
  String get restoreConfirmTitle => 'یہ بیک اپ واپس لائیں؟';

  @override
  String restoreConfirmBody(String when) {
    return 'اس فون کا کھاتہ $when والے بیک اپ سے بدل جائے گا۔';
  }

  @override
  String get restoreAction => 'واپس لائیں';

  @override
  String get restoreDownloading => 'بیک اپ ڈاؤن لوڈ ہو رہا ہے…';

  @override
  String get restoreChecking => 'بیک اپ چیک ہو رہا ہے…';

  @override
  String get restoreRestoring => 'آپ کا کھاتہ واپس آ رہا ہے…';

  @override
  String get restoreDone => 'بیک اپ واپس آ گیا';

  @override
  String get restoreFailedTitle => 'واپس نہیں آ سکا';

  @override
  String get restoreFailedSafe => 'اس فون پر کچھ نہیں بدلا۔';

  @override
  String get restoreFailedNetwork =>
      'بیک اپ ڈاؤن لوڈ نہیں ہو سکا۔ انٹرنیٹ چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get restoreFailedDamaged => 'یہ بیک اپ خراب ہے۔';

  @override
  String get restoreFailedNewer =>
      'یہ بیک اپ گلہ کے نئے ورژن کا ہے۔ پہلے Play Store سے گلہ اپڈیٹ کریں۔';

  @override
  String get disconnectGoogle => 'گوگل اکاؤنٹ ہٹائیں';

  @override
  String lastBackupAt(String when) {
    return 'آخری: $when';
  }

  @override
  String dayAtTime(String day, String time) {
    return '$day، $time';
  }

  @override
  String get backupToKeepSafe => 'کھاتہ محفوظ رکھنے کے لیے ابھی بیک اپ کریں';

  @override
  String get deleteAllDriveToo => 'آپ کے گوگل ڈرائیو بیک اپ بھی مٹ جائیں گے۔';

  @override
  String connectedAs(String email) {
    return 'جڑ گیا · $email';
  }

  @override
  String get wrongGoogleAccount =>
      'یہ وہ گوگل اکاؤنٹ نہیں جو بیک اپ کے لیے استعمال ہوا۔';

  @override
  String get backupIncludePhotos => 'بل کی تصویریں بھی';

  @override
  String get backupIncludePhotosSub => 'ڈرائیو کی زیادہ جگہ لیتا ہے';

  @override
  String get importTitle => 'گاہک امپورٹ کریں';

  @override
  String get importFromContactsTitle => 'اپنے کانٹیکٹس سے';

  @override
  String get importFromContactsSub =>
      'ایک ایک کر کے چنیں۔ گلہ آپ کی پوری کانٹیکٹ لسٹ نہیں پڑھتا۔';

  @override
  String get pickAContact => 'کانٹیکٹ چنیں';

  @override
  String get importFromFileTitle => 'ایکسل یا CSV سے';

  @override
  String get importFromFileSub =>
      'کالم: نام، فون، بقایا، قسم (گاہک یا سپلائر)۔ بقایا یعنی آج کتنا باقی ہے؛ ایڈوانس کے لیے − لگائیں۔';

  @override
  String get chooseFile => 'فائل چنیں';

  @override
  String get importAddAs => 'بطور شامل کریں';

  @override
  String importToAdd(int count) {
    return 'شامل ہوں گے · $count';
  }

  @override
  String get importAlreadyIn => 'پہلے سے گلہ میں ہے';

  @override
  String importAddCount(int count) {
    return '$count شامل کریں';
  }

  @override
  String importDone(int count) {
    return '$count آپ کے کھاتے میں شامل';
  }

  @override
  String importSkippedRows(int count) {
    return 'بغیر نام کی $count قطاریں چھوڑ دی گئیں';
  }

  @override
  String get importBadFile =>
      'یہ فائل نہیں پڑھی جا سکی۔ اسے .xlsx یا .csv میں محفوظ کر کے دوبارہ کوشش کریں۔';

  @override
  String get importNothing => 'اس فائل میں کوئی گاہک نہیں ملا';

  @override
  String advanceAmount(String amount) {
    return 'ایڈوانس $amount';
  }

  @override
  String get removeRow => 'ہٹائیں';
}
