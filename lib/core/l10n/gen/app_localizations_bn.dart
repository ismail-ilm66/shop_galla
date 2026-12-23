// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'গাল্লা';

  @override
  String get splashTagline => 'দোকানের খাতা ও বাকির বই';

  @override
  String get ledgerTab => 'খাতা';

  @override
  String get cashBookTab => 'ক্যাশ বই';

  @override
  String get reportsTab => 'রিপোর্ট';

  @override
  String get moreTab => 'আরও';

  @override
  String get credit => 'বাকি';

  @override
  String get creditSaved => 'বাকি সেভ হয়েছে';

  @override
  String get creditLimit => 'বাকির সীমা';

  @override
  String get overCreditLimit => 'বাকির সীমা ছাড়িয়েছে';

  @override
  String get onCreditButton => 'বাকিতে';

  @override
  String addToLedger(String name) {
    return '$name-এর খাতায় যোগ করুন';
  }

  @override
  String ledgerClear(String name) {
    return '$name-এর খাতা পরিষ্কার!';
  }

  @override
  String get pressBackAgainToExit => 'বের হতে আবার ব্যাক চাপুন';

  @override
  String get discardEntryTitle => 'এই এন্ট্রি বাতিল করবেন?';

  @override
  String get discardEntryBody => 'লেখা টাকার পরিমাণ মুছে যাবে।';

  @override
  String get discard => 'বাতিল';

  @override
  String get keepEditing => 'লেখা চালিয়ে যান';

  @override
  String get save => 'সেভ করুন';

  @override
  String get cancel => 'বাতিল';

  @override
  String get done => 'হয়ে গেছে';

  @override
  String get undo => 'ফিরিয়ে নিন';

  @override
  String get delete => 'মুছুন';

  @override
  String get edit => 'এডিট';

  @override
  String get skip => 'এড়িয়ে যান';

  @override
  String get next => 'পরবর্তী';

  @override
  String get back => 'পেছনে';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get change => 'পরিবর্তন';

  @override
  String get today => 'আজ';

  @override
  String get yesterday => 'গতকাল';

  @override
  String get customer => 'ক্রেতা';

  @override
  String get supplier => 'সাপ্লায়ার';

  @override
  String get customers => 'ক্রেতা';

  @override
  String get suppliers => 'সাপ্লায়ার';

  @override
  String get customerLabel => 'ক্রেতা';

  @override
  String get supplierLabel => 'সাপ্লায়ার';

  @override
  String get youGave => 'আপনি দিলেন';

  @override
  String get youGot => 'আপনি পেলেন';

  @override
  String get boughtGoods => 'মাল কিনলেন';

  @override
  String get paid => 'পরিশোধ';

  @override
  String get madeWithGalla => 'গাল্লা দিয়ে তৈরি';

  @override
  String get comingSoon => 'শীঘ্রই আসছে';

  @override
  String get welcomeHeadline => 'আপনার দোকানের খাতা,\nআপনার পকেটে নিরাপদ';

  @override
  String get welcomeFeature1 => '৩ ট্যাপে বাকি লিখুন';

  @override
  String get welcomeFeature1Sub => 'অথবা শুধু বলুন';

  @override
  String get welcomeFeature2 => 'হোয়াটসঅ্যাপে রিমাইন্ডার ও স্লিপ';

  @override
  String get welcomeFeature2Sub => 'দ্রুত টাকা পান';

  @override
  String get welcomeFeature3 => 'ইন্টারনেট ছাড়াই চলে';

  @override
  String get welcomeFeature3Sub => 'সাইনআপ নেই, OTP নেই';

  @override
  String get getStarted => 'শুরু করুন';

  @override
  String get haveBackupRestore => 'আমার ব্যাকআপ আছে · রিস্টোর';

  @override
  String get chooseLanguage => 'আপনার ভাষা বেছে নিন';

  @override
  String get changeLaterInSettings => 'পরে সেটিংসে বদলাতে পারবেন';

  @override
  String get countryFoundFromPhone => 'দেশ · আপনার ফোন থেকে পাওয়া';

  @override
  String get country => 'দেশ';

  @override
  String get currency => 'মুদ্রা';

  @override
  String get currencyFromCountry => 'আপনার দেশ অনুযায়ী · বদলাতে পারবেন';

  @override
  String get more => 'আরও';

  @override
  String get searchCountry => 'দেশ খুঁজুন';

  @override
  String get aboutYourShop => 'আপনার দোকান';

  @override
  String get printedOnSlips => 'আপনার স্লিপ ও PDF-এ ছাপা হবে';

  @override
  String get shopName => 'দোকানের নাম';

  @override
  String get shopPhoneOptional => 'দোকানের ফোন (ঐচ্ছিক)';

  @override
  String get whatDoYouSell => 'আপনি কী বিক্রি করেন?';

  @override
  String get shopTypeHint => 'আপনার দোকান অনুযায়ী তৈরি ক্যাটাগরি যোগ করব';

  @override
  String get shopTypeGeneral => 'মুদি';

  @override
  String get shopTypeWholesale => 'পাইকারি';

  @override
  String get shopTypeMedical => 'ওষুধ';

  @override
  String get shopTypeMobile => 'মোবাইল দোকান';

  @override
  String get shopTypeBakery => 'বেকারি';

  @override
  String get shopTypeClothes => 'কাপড়';

  @override
  String get shopTypeHardware => 'হার্ডওয়্যার';

  @override
  String get shopTypeOther => 'অন্যান্য';

  @override
  String get defaultShopName => 'আমার দোকান';

  @override
  String get keepLedgerSafe => 'আপনার খাতা নিরাপদ রাখুন';

  @override
  String get bothOptional => 'দুটোই ঐচ্ছিক। পরে চালু করতে পারবেন।';

  @override
  String get appLock => 'অ্যাপ লক';

  @override
  String get appLockSub => 'গাল্লা খুলতে পিন বা আঙুলের ছাপ';

  @override
  String get pinSet => 'পিন সেট হয়েছে';

  @override
  String get driveBackup => 'গুগল ড্রাইভ ব্যাকআপ';

  @override
  String get driveBackupSub => 'ফোন হারালেও খাতা থাকবে';

  @override
  String get connectGoogle => 'গুগল অ্যাকাউন্ট যুক্ত করুন';

  @override
  String get backupOwnDrive =>
      'ব্যাকআপ আপনার নিজের ড্রাইভে যায়। গাল্লা দেখে না।';

  @override
  String get connected => 'যুক্ত হয়েছে';

  @override
  String get addFirstCustomer => 'প্রথম ক্রেতা যোগ করুন';

  @override
  String get addFirstCustomerSub => 'যিনি আপনার কাছ থেকে সবচেয়ে বেশি বাকি নেন';

  @override
  String get pickFromContacts => 'ফোনের কন্টাক্ট থেকে বাছুন';

  @override
  String get fastestWay => 'শুরুর সবচেয়ে দ্রুত উপায়';

  @override
  String get typeAName => 'নাম লিখুন';

  @override
  String get nameAndNumber => 'নাম ও নম্বর';

  @override
  String get importFromExcel => 'এক্সেল বা অন্য খাতা অ্যাপ থেকে আনুন';

  @override
  String get bringOldRecord => 'পুরনো হিসাব আনুন';

  @override
  String get scanPaperPage => 'কাগজের খাতার পাতা স্ক্যান করুন';

  @override
  String get suppliersToo =>
      'সাপ্লায়ারও? হোমের সাপ্লায়ার ট্যাব থেকে যোগ করুন।';

  @override
  String get doItLater => 'পরে করব';

  @override
  String get name => 'নাম';

  @override
  String get mobileNumber => 'মোবাইল নম্বর';

  @override
  String get optional => 'ঐচ্ছিক';

  @override
  String get add => 'যোগ করুন';
}
