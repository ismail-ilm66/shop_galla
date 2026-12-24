// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'শপ গাল্লা';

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

  @override
  String get myBusiness => 'আমার ব্যবসা';

  @override
  String get addBusiness => 'আরেকটি ব্যবসা যোগ করুন';

  @override
  String remindersToday(int count) {
    return 'রিমাইন্ডার, আজ $count';
  }

  @override
  String get youWillGet => 'আপনি পাবেন';

  @override
  String get youWillGive => 'আপনি দেবেন';

  @override
  String fromCustomers(int count) {
    return '$count জন ক্রেতার কাছ থেকে';
  }

  @override
  String toSuppliers(int count) {
    return '$count জন সাপ্লায়ারকে';
  }

  @override
  String overdue30(String amount) {
    return '$amount ৩০+ দিন ধরে বাকি';
  }

  @override
  String customersCount(int count) {
    return 'ক্রেতা · $count';
  }

  @override
  String suppliersCount(int count) {
    return 'সাপ্লায়ার · $count';
  }

  @override
  String get searchCustomer => 'ক্রেতা বা ফোন খুঁজুন';

  @override
  String get searchSupplier => 'সাপ্লায়ার বা ফোন খুঁজুন';

  @override
  String get filterAndSort => 'ফিল্টার ও সাজান';

  @override
  String get sortRecent => 'সাম্প্রতিক';

  @override
  String get sortHighest => 'সবচেয়ে বেশি টাকা';

  @override
  String get sortName => 'নাম অ–ঁ';

  @override
  String get sortOldestDue => 'সবচেয়ে পুরনো তারিখ';

  @override
  String get filterAll => 'সব';

  @override
  String get filterAdvance => 'অগ্রিম';

  @override
  String get filterSettled => 'পরিষ্কার';

  @override
  String get sortBy => 'সাজান';

  @override
  String get show => 'দেখান';

  @override
  String get due => 'বাকি';

  @override
  String get toPay => 'দিতে হবে';

  @override
  String get advance => 'অগ্রিম';

  @override
  String get settled => 'পরিষ্কার';

  @override
  String lastGave(String amount) {
    return 'দিলেন $amount';
  }

  @override
  String lastGot(String amount) {
    return 'পেলেন $amount';
  }

  @override
  String lastBought(String amount) {
    return 'কিনলেন $amount';
  }

  @override
  String lastPaid(String amount) {
    return 'দিলেন $amount';
  }

  @override
  String get openingBalance => 'আগের বাকি';

  @override
  String get noEntriesYet => 'এখনও কোনো এন্ট্রি নেই';

  @override
  String daysAgo(int count) {
    return '$count দিন আগে';
  }

  @override
  String get quickEntry => 'দ্রুত এন্ট্রি';

  @override
  String get speakAnEntry => 'বলে লিখুন';

  @override
  String get addCustomer => 'ক্রেতা যোগ করুন';

  @override
  String get addSupplier => 'সাপ্লায়ার যোগ করুন';

  @override
  String get noCustomersYet => 'এখনও কোনো ক্রেতা নেই';

  @override
  String get noSuppliersYet => 'এখনও কোনো সাপ্লায়ার নেই';

  @override
  String get noMatches => 'খোঁজে কিছু পাওয়া যায়নি';

  @override
  String get addFirstPartyHint =>
      'যোগ করতে + চাপুন, বা দ্রুত এন্ট্রি ব্যবহার করুন।';

  @override
  String partyAdded(String name) {
    return '$name যোগ হয়েছে';
  }

  @override
  String get homeTipBody => 'এবার প্রথম বাকি লিখুন। মাত্র ৩ ট্যাপ।';

  @override
  String get homeTipSteps =>
      'দ্রুত এন্ট্রি চাপুন → টাকা লিখুন → নাম চাপুন → আপনি দিলেন চাপুন';

  @override
  String get homeTipNoParty => 'আপনার খাতা তৈরি';

  @override
  String get gotIt => 'বুঝেছি';

  @override
  String get editCustomer => 'ক্রেতা এডিট করুন';

  @override
  String get editSupplier => 'সাপ্লায়ার এডিট করুন';

  @override
  String get nameFillsItself => 'নাম ও নম্বর নিজেই ভরে যাবে';

  @override
  String get oldBalanceOptional => 'আগের বাকি (ঐচ্ছিক)';

  @override
  String get theyOweYou => 'উনি দেবেন';

  @override
  String get youOweThem => 'আপনি দেবেন';

  @override
  String get none => 'নেই';

  @override
  String get other => 'অন্য';

  @override
  String get limitWarnHint => 'এর বেশি দেওয়ার আগে গাল্লা সতর্ক করবে';

  @override
  String get tag => 'ট্যাগ';

  @override
  String get tagRegular => 'নিয়মিত';

  @override
  String get tagGoodPayer => 'ভালো পরিশোধকারী';

  @override
  String get tagLatePayer => 'দেরিতে পরিশোধকারী';

  @override
  String get saveCustomer => 'ক্রেতা সেভ করুন';

  @override
  String get saveSupplier => 'সাপ্লায়ার সেভ করুন';

  @override
  String get enterName => 'নাম লিখুন';

  @override
  String get amount => 'টাকার পরিমাণ';

  @override
  String get contactNoNumber => 'এই কন্টাক্টে কোনো ফোন নম্বর নেই';

  @override
  String nameAlreadyExists(String name) {
    return '$name আগে থেকেই তালিকায় আছে';
  }

  @override
  String get addAnyway => 'তবুও যোগ করুন';

  @override
  String get discardChangesTitle => 'পরিবর্তন বাতিল করবেন?';

  @override
  String get discardChangesBody => 'যা লিখেছেন তা মুছে যাবে।';

  @override
  String partyWillGiveYou(String name) {
    return '$name আপনাকে দেবেন';
  }

  @override
  String youWillGiveParty(String name) {
    return 'আপনি $name-কে দেবেন';
  }

  @override
  String advanceFromParty(String name) {
    return '$name-এর অগ্রিম';
  }

  @override
  String advancePaidToParty(String name) {
    return '$name-কে দেওয়া অগ্রিম';
  }

  @override
  String collectBy(String date) {
    return '$date-এর মধ্যে আদায় করুন';
  }

  @override
  String payBy(String date) {
    return '$date-এর মধ্যে দিন';
  }

  @override
  String get setCollectDate => 'আদায়ের তারিখ দিন';

  @override
  String get setPayDate => 'পরিশোধের তারিখ দিন';

  @override
  String get remind => 'মনে করান';

  @override
  String get statement => 'স্টেটমেন্ট';

  @override
  String get whatsapp => 'হোয়াটসঅ্যাপ';

  @override
  String get call => 'কল';

  @override
  String get payLater => 'পরে দেব';

  @override
  String get scanBill => 'বিল স্ক্যান';

  @override
  String get entriesCol => 'এন্ট্রি';

  @override
  String get youGaveCol => 'আপনি দিলেন';

  @override
  String get youGotCol => 'আপনি পেলেন';

  @override
  String get boughtCol => 'কেনা';

  @override
  String get paidCol => 'পরিশোধ';

  @override
  String balanceShort(String amount) {
    return 'ব্যালেন্স $amount';
  }

  @override
  String paymentVia(String account) {
    return 'পেমেন্ট · $account';
  }

  @override
  String paidVia(String account) {
    return 'পরিশোধ · $account';
  }

  @override
  String get payment => 'পেমেন্ট';

  @override
  String get billTag => 'বিল';

  @override
  String get detailsPending => 'বিবরণ বাকি';

  @override
  String get moreOptions => 'আরও বিকল্প';

  @override
  String deletePartyTitle(String name) {
    return '$name মুছবেন?';
  }

  @override
  String get deletePartyBody =>
      'তালিকা থেকে সরে যাবে। এন্ট্রিগুলো রিপোর্ট ও ইতিহাসে থাকবে।';

  @override
  String get noPhoneNumber => 'কোনো ফোন নম্বর সেভ নেই';

  @override
  String get addPhone => 'নম্বর যোগ করুন';

  @override
  String get noEntriesHint =>
      'প্রথম এন্ট্রি লিখতে নিচে আপনি দিলেন বা আপনি পেলেন চাপুন।';

  @override
  String get removeDate => 'তারিখ সরান';

  @override
  String get whatsappNotInstalled => 'হোয়াটসঅ্যাপ ইনস্টল নেই';

  @override
  String get boughtMaal => 'মাল কিনলাম';

  @override
  String get boughtThisMonth => 'এই মাসে কেনা';

  @override
  String get gaveThisMonth => 'এই মাসে দেওয়া';

  @override
  String get showOlder => 'পুরনো এন্ট্রি দেখান';

  @override
  String youGaveTo(String name) {
    return 'আপনি $name-কে দিলেন';
  }

  @override
  String youGotFrom(String name) {
    return 'আপনি $name-এর থেকে পেলেন';
  }

  @override
  String boughtFrom(String name) {
    return '$name-এর থেকে কেনা';
  }

  @override
  String paidTo(String name) {
    return '$name-কে দেওয়া';
  }

  @override
  String get addsToTheirDue => 'ওনার বাকি বাড়বে';

  @override
  String get lowersTheirDue => 'ওনার বাকি কমবে';

  @override
  String get addsToYourDue => 'আপনার দেনা বাড়বে';

  @override
  String get lowersYourDue => 'আপনার দেনা কমবে';

  @override
  String newBalanceDue(String amount) {
    return 'নতুন ব্যালেন্স: $amount বাকি';
  }

  @override
  String newBalanceToPay(String amount) {
    return 'নতুন ব্যালেন্স: $amount দিতে হবে';
  }

  @override
  String newBalanceAdvance(String amount) {
    return 'নতুন ব্যালেন্স: $amount অগ্রিম';
  }

  @override
  String get newBalanceSettled => 'নতুন ব্যালেন্স: হিসাব মিটে গেছে';

  @override
  String get itemsOrNote => 'জিনিস বা নোট';

  @override
  String todayWithDate(String date) {
    return 'আজ, $date';
  }

  @override
  String dueOn(String date) {
    return 'শেষ তারিখ $date';
  }

  @override
  String get dueDate => 'শেষ তারিখ';

  @override
  String viaAccount(String account) {
    return '$account দিয়ে';
  }

  @override
  String get paidViaTitle => 'কীভাবে পেমেন্ট';

  @override
  String get saveEntry => 'এন্ট্রি সেভ করুন';

  @override
  String get entrySaved => 'এন্ট্রি সেভ হয়েছে';

  @override
  String get enterAmount => 'টাকার পরিমাণ লিখুন';

  @override
  String get alreadyDue => 'আগের বাকি';

  @override
  String get thisEntry => 'এই এন্ট্রি';

  @override
  String get newBalance => 'নতুন ব্যালেন্স';

  @override
  String get theirLimit => 'ওনার সীমা';

  @override
  String get giveAnyway => 'তবুও দিন';

  @override
  String get askToPayFirst => 'আগে টাকা চান';

  @override
  String giveOnlyUpTo(String amount) {
    return 'শুধু $amount দিন (সীমা পর্যন্ত)';
  }

  @override
  String lastPaymentDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'শেষ পেমেন্ট $days দিন আগে।',
      one: 'শেষ পেমেন্ট গতকাল।',
      zero: 'শেষ পেমেন্ট আজ।',
    );
    return '$_temp0';
  }

  @override
  String get noPaymentYet => 'এখনও কোনো পেমেন্ট নেই।';

  @override
  String reminderMessage(String name, String shop, String amount) {
    return 'নমস্কার $name, $shop-এ আপনার বাকি $amount। অনুগ্রহ করে শীঘ্রই পরিশোধ করুন। ধন্যবাদ।';
  }

  @override
  String get quickEntryHint => 'টাকা → কে → দিলেন বা পেলেন';

  @override
  String toName(String name) {
    return '$name-কে';
  }

  @override
  String get recentCustomers => 'সাম্প্রতিক ক্রেতা';

  @override
  String get recentSuppliers => 'সাম্প্রতিক সাপ্লায়ার';

  @override
  String get newParty => 'নতুন';

  @override
  String get findOrAdd => 'খুঁজুন বা যোগ';

  @override
  String get note => 'নোট';

  @override
  String get pickAName => 'আগে নাম বাছুন';

  @override
  String addNamed(String name) {
    return '\"$name\" যোগ করুন';
  }

  @override
  String amountUdhaar(String amount) {
    return '$amount · বাকি';
  }

  @override
  String amountPayment(String amount) {
    return '$amount · পেমেন্ট';
  }

  @override
  String amountPurchase(String amount) {
    return '$amount · কেনা';
  }

  @override
  String get purchaseSaved => 'কেনা সেভ হয়েছে';

  @override
  String get paymentReceived => 'পেমেন্ট পাওয়া গেছে!';

  @override
  String get paymentSaved => 'পেমেন্ট সেভ হয়েছে';

  @override
  String writtenInLedger(String amount, String name) {
    return '$amount $name-এর খাতায় লেখা হয়েছে';
  }

  @override
  String partyPaidAmount(String name, String amount) {
    return '$name $amount দিলেন';
  }

  @override
  String youPaidAmount(String name, String amount) {
    return 'আপনি $name-কে $amount দিলেন';
  }

  @override
  String get balanceLeft => 'বাকি ব্যালেন্স';

  @override
  String get pleasePayBy => 'পরিশোধের তারিখ';

  @override
  String get addedTo => 'জমা হলো';

  @override
  String get takenFrom => 'এখান থেকে দেওয়া';

  @override
  String sendSlipTo(String name) {
    return '$name-কে হোয়াটসঅ্যাপে স্লিপ পাঠান';
  }

  @override
  String get sendThankYouSlip => 'ধন্যবাদ স্লিপ পাঠান';

  @override
  String get addAnother => 'আরও একটি';

  @override
  String get closesByItself =>
      '৩ সেকেন্ডে নিজেই বন্ধ হবে · এগোতে যেকোনো জায়গায় চাপুন';

  @override
  String amountSaved(String amount) {
    return '✓ $amount সেভ';
  }

  @override
  String get entryRemoved => 'এন্ট্রি সরানো হয়েছে';

  @override
  String slipText(String shop, String what, String amount, String balance) {
    return '$shop: $what $amount। ব্যালেন্স: $balance।';
  }

  @override
  String get creditCaps => 'বাকি';

  @override
  String get paymentCaps => 'পেমেন্ট';

  @override
  String get openingCaps => 'শুরুর ব্যালেন্স';

  @override
  String get items => 'জিনিস';

  @override
  String get date => 'তারিখ';

  @override
  String get dueBy => 'শেষ তারিখ';

  @override
  String get billPhoto => 'বিলের ছবি';

  @override
  String get photoAttached => '১টি ছবি যুক্ত';

  @override
  String get account => 'অ্যাকাউন্ট';

  @override
  String editedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count বার বদলানো',
      one: 'একবার বদলানো',
    );
    return '$_temp0';
  }

  @override
  String amountWas(String amount) {
    return 'টাকা ছিল $amount';
  }

  @override
  String get history => 'ইতিহাস';

  @override
  String get shareSlip => 'স্লিপ পাঠান';

  @override
  String get move => 'সরান';

  @override
  String movedTo(String name) {
    return '$name-এ সরানো হলো';
  }

  @override
  String get editEntry => 'এন্ট্রি এডিট';

  @override
  String get was => 'আগে';

  @override
  String partysBalance(String name) {
    return '$name-এর ব্যালেন্স';
  }

  @override
  String sendUpdatedSlip(String name) {
    return '$name-কে নতুন স্লিপ পাঠান';
  }

  @override
  String get saveChanges => 'পরিবর্তন সেভ করুন';

  @override
  String get changesSaved => 'পরিবর্তন সেভ হয়েছে';

  @override
  String get deleteEntryTitle => 'এই এন্ট্রি মুছবেন?';

  @override
  String balanceNowOf(String name) {
    return '$name-এর এখনকার ব্যালেন্স';
  }

  @override
  String get afterDelete => 'মোছার পরে';

  @override
  String get goesToTrash =>
      'এটি ৩০ দিনের জন্য ট্র্যাশে যাবে। যেকোনো সময় ফেরত আনা যাবে।';

  @override
  String get pinNeededToDelete => 'মুছতে PIN লাগবে (অ্যাপ লক চালু)।';

  @override
  String entryDeletedBalance(String name, String amount) {
    return 'এন্ট্রি মোছা হয়েছে · $name-এর ব্যালেন্স এখন $amount';
  }

  @override
  String get entryDeleted => 'এন্ট্রি মোছা হয়েছে';

  @override
  String get trash => 'ট্র্যাশ';

  @override
  String get trashSub => '৩০ দিন রাখা হয়, তারপর চিরতরে মুছে যায়';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন বাকি',
      one: '১ দিন বাকি',
      zero: 'আজ মুছে যাবে',
    );
    return '$_temp0';
  }

  @override
  String get restore => 'ফেরত আনুন';

  @override
  String get entryRestored => 'এন্ট্রি ফেরত এসেছে';

  @override
  String get trashEmpty => 'ট্র্যাশ খালি';

  @override
  String get editHistory => 'পরিবর্তনের ইতিহাস';

  @override
  String get currentAmount => 'বর্তমান টাকা';

  @override
  String changedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count বার বদলানো · প্রতিটি পরিবর্তন রাখা হয়',
      one: 'একবার বদলানো · প্রতিটি পরিবর্তন রাখা হয়',
      zero: 'কোনো পরিবর্তন নেই · প্রতিটি পরিবর্তন রাখা হয়',
    );
    return '$_temp0';
  }

  @override
  String get logCaps => 'লগ';

  @override
  String get amountChanged => 'টাকা বদলানো';

  @override
  String get noteChanged => 'নোট বদলানো';

  @override
  String get dateChanged => 'তারিখ বদলানো';

  @override
  String get typeChanged => 'ধরন বদলানো';

  @override
  String get dueChanged => 'শেষ তারিখ বদলানো';

  @override
  String get partyChanged => 'অন্য নামে সরানো';

  @override
  String get accountChanged => 'অ্যাকাউন্ট বদলানো';

  @override
  String get photoAdded => 'বিলের ছবি যোগ হয়েছে';

  @override
  String get detailsChanged => 'বিবরণ বদলানো';

  @override
  String get movedToTrashLog => 'ট্র্যাশে গেছে';

  @override
  String get restoredLog => 'ট্র্যাশ থেকে ফেরত';

  @override
  String get entryCreated => 'এন্ট্রি তৈরি';

  @override
  String get onThisPhone => 'এই ফোনে';

  @override
  String editLogInStatement(String name) {
    return 'এই লগ $name-এর স্টেটমেন্ট PDF-এর শেষেও ছাপা হয়।';
  }

  @override
  String restoreAmount(String amount) {
    return '$amount ফেরত আনুন';
  }

  @override
  String get sourceQuick => 'কুইক এন্ট্রি';

  @override
  String get sourceVoice => 'ভয়েস এন্ট্রি';

  @override
  String get sourceScan => 'স্ক্যান বিল';

  @override
  String get sourceManual => 'হাতে লেখা';

  @override
  String get sourceImport => 'ইমপোর্ট';

  @override
  String get sourceList => 'পণ্যের তালিকা';

  @override
  String get bankAndWallets => 'ব্যাংক ও ওয়ালেট';

  @override
  String get whereMoneyIs => 'আপনার টাকা এখন কোথায়';

  @override
  String get totalMoney => 'মোট টাকা';

  @override
  String get cashBankWallets => 'নগদ + ব্যাংক + ওয়ালেট';

  @override
  String get todaysMoves => 'আজকের লেনদেন';

  @override
  String get noMovesToday => 'আজ কোনো লেনদেন নেই';

  @override
  String get addAccount => 'অ্যাকাউন্ট যোগ করুন';

  @override
  String get moveMoney => 'টাকা সরান';

  @override
  String get cashBankWalletSub => 'নগদ, ব্যাংক বা মোবাইল ওয়ালেট';

  @override
  String get typeCash => 'নগদ';

  @override
  String get typeBank => 'ব্যাংক';

  @override
  String get typeWallet => 'মোবাইল ওয়ালেট';

  @override
  String get typeOther => 'অন্যান্য';

  @override
  String get wallet => 'ওয়ালেট';

  @override
  String get moreBanks => 'আরও ব্যাংক';

  @override
  String get typeBankName => 'ব্যাংকের নাম লিখুন';

  @override
  String get accountName => 'অ্যাকাউন্টের নাম';

  @override
  String get last4 => 'শেষ ৪ অঙ্ক';

  @override
  String get moneyInItNow => 'এতে এখন কত টাকা আছে';

  @override
  String asOf(String date) {
    return '$date পর্যন্ত';
  }

  @override
  String get showOnSlips => 'পেমেন্টের জন্য স্লিপে দেখান';

  @override
  String slipPreview(String text) {
    return 'ক্রেতারা দেখবেন \"$text-এ টাকা দিন\"';
  }

  @override
  String get openingNotIncome =>
      'শুরুর ব্যালেন্স আয় বা লাভ হিসেবে গোনা হয় না।';

  @override
  String get saveAccount => 'অ্যাকাউন্ট সেভ করুন';

  @override
  String get currentAccount => 'চলতি অ্যাকাউন্ট';

  @override
  String get cashInGallaSub => 'আপনার ক্যাশবাক্সে নগদ';

  @override
  String get balance => 'ব্যালেন্স';

  @override
  String get inThisMonth => 'এই মাসে এসেছে';

  @override
  String get outThisMonth => 'এই মাসে গেছে';

  @override
  String get deposit => 'জমা';

  @override
  String get withdraw => 'তুলুন';

  @override
  String get transfer => 'ট্রান্সফার';

  @override
  String get thisMonthCaps => 'এই মাস';

  @override
  String get earlierCaps => 'আগে';

  @override
  String movedFromAccount(String name) {
    return '$name থেকে এসেছে';
  }

  @override
  String movedToAccount(String name) {
    return '$name-এ গেছে';
  }

  @override
  String partyPaid(String name) {
    return '$name দিলেন';
  }

  @override
  String paidParty(String name) {
    return '$name-কে দেওয়া';
  }

  @override
  String get cashIn => 'নগদ এলো';

  @override
  String get cashOut => 'নগদ গেল';

  @override
  String get cashSale => 'নগদ বিক্রি';

  @override
  String get expense => 'খরচ';

  @override
  String feeAmount(String amount) {
    return 'ফি $amount';
  }

  @override
  String get noAccountEntries => 'এখনও কোনো লেনদেন নেই';

  @override
  String get moveMoneySub => 'নগদ, ব্যাংক ও ওয়ালেটের মধ্যে';

  @override
  String get cashToBank => 'নগদ → ব্যাংক';

  @override
  String get bankToCash => 'ব্যাংক → নগদ';

  @override
  String get bankToBank => 'ব্যাংক → ব্যাংক / ওয়ালেট';

  @override
  String get fromCaps => 'থেকে';

  @override
  String get toCaps => 'তে';

  @override
  String get bankFeeOptional => 'ব্যাংক ফি (ঐচ্ছিক)';

  @override
  String totalStays(String amount) {
    return 'মোট টাকা $amount-ই থাকবে। টাকা সরানো আয় বা খরচ নয়।';
  }

  @override
  String feeIsExpense(String amount) {
    return 'ফি $amount দোকানের খরচ (ব্যাংক চার্জ) হিসেবে থাকবে। টাকা সরানো নিজে আয় বা খরচ নয়।';
  }

  @override
  String moveAmount(String amount) {
    return '$amount সরান';
  }

  @override
  String get chooseAccount => 'অ্যাকাউন্ট বাছুন';

  @override
  String get addBankFirst => 'আগে ব্যাংক বা ওয়ালেট যোগ করুন';

  @override
  String get moneyMoved => 'টাকা সরানো হয়েছে';

  @override
  String get pickTwoAccounts => 'দুটি আলাদা অ্যাকাউন্ট বাছুন';

  @override
  String onlyHas(String name, String amount) {
    return '$name-এ মাত্র $amount আছে';
  }

  @override
  String get dailyCash => 'দৈনিক নগদ';

  @override
  String get shopExpenses => 'দোকানের খরচ';

  @override
  String get cashInHand => 'হাতে নগদ';

  @override
  String get cashAtDayEnd => 'দিনের শেষে নগদ';

  @override
  String get inToday => 'আজ এলো';

  @override
  String get outToday => 'আজ গেল';

  @override
  String get inThatDay => 'এলো';

  @override
  String get outThatDay => 'গেল';

  @override
  String entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি এন্ট্রি',
      one: '১টি এন্ট্রি',
      zero: 'কোনো এন্ট্রি নেই',
    );
    return '$_temp0';
  }

  @override
  String openingAmount(String amount) {
    return 'শুরু $amount';
  }

  @override
  String get noCashToday =>
      'এই দিনে নগদ লেনদেন নেই। বিক্রির পরে \"নগদ এলো\" চাপুন।';

  @override
  String get cashInSaved => 'নগদ আয় সেভ হয়েছে';

  @override
  String get cashOutSaved => 'নগদ খরচ সেভ হয়েছে';

  @override
  String get saleSaved => 'বিক্রি সেভ হয়েছে';

  @override
  String get expenseSaved => 'খরচ সেভ হয়েছে';

  @override
  String cashAmountIn(String amount, String account) {
    return '$amount $account-এ';
  }

  @override
  String cashAmountOut(String amount, String account) {
    return '$amount $account থেকে';
  }

  @override
  String get whatFor => 'কিসের জন্য? (ঐচ্ছিক)';

  @override
  String get cashSaleSub => 'বিক্রি ও লাভে গোনা হবে';

  @override
  String get cashInHint => 'যেমন মালিক টাকা দিলেন';

  @override
  String get cashOutHint => 'যেমন কর্মীদের চা';

  @override
  String get cashInHandNow => 'এখন হাতে নগদ';

  @override
  String get expensesComing => 'দোকানের খরচ পরের আপডেটে।';

  @override
  String get catRent => 'ভাড়া';

  @override
  String get catElectricity => 'বিদ্যুৎ';

  @override
  String get catGas => 'গ্যাস';

  @override
  String get catSalary => 'কর্মীর বেতন';

  @override
  String get catTransport => 'পরিবহন';

  @override
  String get catSupplies => 'দোকানের সামগ্রী';

  @override
  String get catTea => 'চা ও খাবার';

  @override
  String get catBankCharges => 'ব্যাংক চার্জ';

  @override
  String get catOther => 'অন্যান্য';

  @override
  String get spentThisMonth => 'এই মাসে খরচ';

  @override
  String spentIn(String month) {
    return '$month-এ খরচ';
  }

  @override
  String monthAmount(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String get category => 'ধরন';

  @override
  String get newCategory => 'নতুন ধরন';

  @override
  String get categoryNameHint => 'যেমন মেরামত';

  @override
  String get billsComingUp => 'আসন্ন বিল';

  @override
  String get noBills =>
      'কোনো বিল নেই। ভাড়া, বিদ্যুৎ বা ইন্টারনেট বিল যোগ করুন।';

  @override
  String get addBill => 'বিল যোগ করুন';

  @override
  String get billName => 'বিলের নাম';

  @override
  String get billNameHint => 'যেমন বিদ্যুৎ বিল';

  @override
  String get everyMonth => 'প্রতি মাসে';

  @override
  String get addExpense => 'খরচ যোগ করুন';

  @override
  String get noExpensesMonth => 'এই মাসে কোনো খরচ নেই';

  @override
  String get billSaved => 'বিল সেভ হয়েছে';

  @override
  String billOverdue(String date) {
    return '$date-এ দেয় ছিল';
  }

  @override
  String get removeBill => 'বিল সরান';

  @override
  String get chooseCategory => 'ধরন বাছুন';

  @override
  String get slipCreditEntry => 'বাকির এন্ট্রি';

  @override
  String get slipPaymentReceived => 'পেমেন্ট পাওয়া গেছে';

  @override
  String get slipPurchase => 'কেনাকাটা';

  @override
  String get slipPaymentMade => 'পেমেন্ট করা হয়েছে';

  @override
  String get slipOpening => 'পুরনো ব্যালেন্স';

  @override
  String get previousBalance => 'আগের ব্যালেন্স';

  @override
  String get totalDueNow => 'এখন মোট বাকি';

  @override
  String get balanceNow => 'এখন ব্যালেন্স';

  @override
  String get advanceNow => 'আমাদের কাছে অগ্রিম';

  @override
  String get allSettled => 'হিসাব মিটে গেছে';

  @override
  String get scanToPay => 'পেমেন্টের জন্য স্ক্যান করুন';

  @override
  String payVia(String accounts) {
    return 'পেমেন্ট: $accounts';
  }

  @override
  String entryNo(String no) {
    return 'এন্ট্রি #$no';
  }

  @override
  String get shareThisEntry => 'এই এন্ট্রি পাঠান';

  @override
  String whatsappDirect(String name) {
    return '$name-কে সরাসরি WhatsApp';
  }

  @override
  String whatsappDirectSub(String name) {
    return '$name-এর চ্যাটে এই স্লিপ খুলবে';
  }

  @override
  String get whatsappNoPhoneSub => 'সরাসরি চ্যাটে পাঠাতে মোবাইল নম্বর যোগ করুন';

  @override
  String get otherApps => 'অন্য অ্যাপ';

  @override
  String get saveImage => 'ছবি সেভ করুন';

  @override
  String get pdf => 'PDF';

  @override
  String get smsText => 'SMS বার্তা';

  @override
  String get savedCopy => 'সেভ হয়েছে';

  @override
  String get sendSlipOnWhatsapp => 'WhatsApp-এ স্লিপ পাঠান';

  @override
  String get sentToOtherApps => 'WhatsApp পাওয়া যায়নি। পাঠাতে অ্যাপ বাছুন।';

  @override
  String get statementPdf => 'স্টেটমেন্ট PDF';

  @override
  String get thisMonth => 'এই মাস';

  @override
  String get last3Months => 'গত ৩ মাস';

  @override
  String get customRange => 'নিজের তারিখ';

  @override
  String get accountStatement => 'হিসাবের স্টেটমেন্ট';

  @override
  String get openingCol => 'শুরুর';

  @override
  String get gaveGotCol => 'দিলেন / পেলেন';

  @override
  String get boughtPaidCol => 'কিনলেন / দিলেন';

  @override
  String get dueNow => 'এখন বাকি';

  @override
  String get youOweNow => 'আপনাকে দিতে হবে';

  @override
  String get detailsCol => 'বিবরণ';

  @override
  String get gaveCol => 'দিলেন';

  @override
  String get gotCol => 'পেলেন';

  @override
  String get openingBalanceRow => 'শুরুর ব্যালেন্স';

  @override
  String payNoteDateVia(String amount, String date, String accounts) {
    return 'অনুগ্রহ করে $amount $date-এর মধ্যে $accounts বা দোকানে দিন।';
  }

  @override
  String payNoteDate(String amount, String date) {
    return 'অনুগ্রহ করে $amount $date-এর মধ্যে দিন।';
  }

  @override
  String payNoteVia(String amount, String accounts) {
    return 'অনুগ্রহ করে $amount $accounts বা দোকানে দিন।';
  }

  @override
  String payNote(String amount) {
    return 'অনুগ্রহ করে $amount তাড়াতাড়ি দিন।';
  }

  @override
  String pageOf(int page, int pages) {
    return 'পৃষ্ঠা $page / $pages · Galla দিয়ে তৈরি';
  }

  @override
  String get includeBillPhotos => 'বিলের ছবি যোগ করুন';

  @override
  String get savePdf => 'PDF সেভ করুন';

  @override
  String get shareOtherApps => 'অন্য অ্যাপে পাঠান';

  @override
  String whatsappName(String name) {
    return '$name-কে WhatsApp';
  }

  @override
  String get billPhotos => 'বিলের ছবি';

  @override
  String get editLog => 'সেভের পরে পরিবর্তন';

  @override
  String get noEntriesInRange => 'এই তারিখগুলোতে কোনো এন্ট্রি নেই';

  @override
  String statementMessage(String shop, String period, String balance) {
    return '$shop: আপনার স্টেটমেন্ট, $period। ব্যালেন্স: $balance।';
  }

  @override
  String get stmtBoughtCol => 'কিনলেন';

  @override
  String get stmtPaidCol => 'দিলেন';

  @override
  String get paymentReminder => 'পেমেন্ট রিমাইন্ডার';

  @override
  String reminderTo(String name, String amount) {
    return '$name-কে · $amount বাকি';
  }

  @override
  String get messagePreview => 'বার্তার প্রিভিউ';

  @override
  String reminderGreeting(String name) {
    return 'আসসালামু আলাইকুম $name ভাই,';
  }

  @override
  String reminderBalanceDue(String shop, String amount, String date) {
    return '$shop-এ আপনার বাকি $amount, দেওয়ার তারিখ $date।';
  }

  @override
  String reminderBalance(String shop, String amount) {
    return '$shop-এ আপনার বাকি $amount।';
  }

  @override
  String reminderPayVia(String accounts) {
    return '$accounts দিয়ে বা দোকানে দিন।';
  }

  @override
  String get reminderPayShop => 'অনুগ্রহ করে সুবিধামতো দোকানে দিন।';

  @override
  String get statementAttached => 'স্টেটমেন্ট সংযুক্ত (PDF)।';

  @override
  String get sentWithGalla => 'Galla দিয়ে পাঠানো';

  @override
  String get setDate => 'তারিখ দিন';

  @override
  String get remindMeToCollect => 'আদায়ের কথা মনে করান';

  @override
  String get everySaturdayUntilPaid => 'টাকা না দেওয়া পর্যন্ত প্রতি শনিবার';

  @override
  String get attachPdfStatement => 'PDF স্টেটমেন্ট যোগ করুন';

  @override
  String get last30DaysEntries => 'গত ৩০ দিনের এন্ট্রি';

  @override
  String get sms => 'SMS';

  @override
  String get sendOnWhatsapp => 'WhatsApp-এ পাঠান';

  @override
  String get nothingDue => 'এখন কিছু বাকি নেই';

  @override
  String get remindersTitle => 'রিমাইন্ডার';

  @override
  String phoneAlertAt(String time) {
    return 'প্রতিদিন $time-এ ফোন অ্যালার্ট';
  }

  @override
  String get phoneAlertOff => 'ফোন অ্যালার্ট বন্ধ';

  @override
  String get reminderSettings => 'রিমাইন্ডার সেটিংস';

  @override
  String get filterCollect => 'আদায়';

  @override
  String get filterPay => 'দেওয়া';

  @override
  String get filterBills => 'বিল';

  @override
  String get filterTodo => 'করণীয়';

  @override
  String todaySection(String date) {
    return 'আজ · $date';
  }

  @override
  String get thisWeek => 'এই সপ্তাহ';

  @override
  String get laterSection => 'পরে';

  @override
  String collectFrom(String name) {
    return '$name-এর কাছ থেকে আদায়';
  }

  @override
  String payTo(String name) {
    return '$name-কে দিন';
  }

  @override
  String get promisedToday => 'আজ দেওয়ার কথা';

  @override
  String promisedOn(String date) {
    return 'কথা $date';
  }

  @override
  String overdueSince(String date) {
    return 'দেরি · $date';
  }

  @override
  String get everyDay => 'প্রতিদিন';

  @override
  String get everyWeek => 'প্রতি সপ্তাহে';

  @override
  String get markDone => 'হয়ে গেছে';

  @override
  String get markedDone => 'সম্পন্ন';

  @override
  String get addReminder => 'রিমাইন্ডার যোগ করুন';

  @override
  String get noReminders =>
      'এখন কোনো রিমাইন্ডার নেই। নতুন যোগ করুন বা কাস্টমারের আদায়ের তারিখ দিন।';

  @override
  String get reminderWho => 'কে';

  @override
  String get chooseParty => 'বাছুন';

  @override
  String get whatToDo => 'কী করতে হবে';

  @override
  String get whatToDoHint => 'যেমন ক্যানোলা তেল অর্ডার';

  @override
  String get repeatLabel => 'পুনরাবৃত্তি';

  @override
  String get noRepeat => 'একবার';

  @override
  String get reminderSaved => 'রিমাইন্ডার যোগ হয়েছে';

  @override
  String get dailyAlert => 'প্রতিদিনের ফোন অ্যালার্ট';

  @override
  String get dailyAlertSub => 'সেদিনের বাকির একটি সারাংশ';

  @override
  String get alertTime => 'অ্যালার্টের সময়';

  @override
  String filterAllCount(int count) {
    return 'সব $count';
  }

  @override
  String get notifTodayTitle => 'আজকের রিমাইন্ডার';

  @override
  String notifCollect(String amount, int count) {
    return '$count জন কাস্টমারের কাছ থেকে $amount আদায়';
  }

  @override
  String notifPay(String amount, int count) {
    return '$count জন সাপ্লায়ারকে $amount দিন';
  }

  @override
  String notifBills(int count) {
    return '$countটি বিল বাকি';
  }

  @override
  String notifTodos(int count) {
    return '$countটি করণীয়';
  }

  @override
  String get notifChannel => 'রিমাইন্ডার';

  @override
  String get notifChannelDesc => 'আদায়, বিল ও করণীয়';

  @override
  String get reportPdfExcel => 'PDF / Excel';

  @override
  String get rangeWeek => 'এই সপ্তাহ';

  @override
  String get rangeMonth => 'মাস';

  @override
  String get creditVsCollected => 'দেওয়া বাকি বনাম আদায়';

  @override
  String legendGave(String amount) {
    return 'দিলেন $amount';
  }

  @override
  String legendGot(String amount) {
    return 'পেলেন $amount';
  }

  @override
  String get duesByAge => 'বাকির বয়স';

  @override
  String get age0to30 => '০–৩০ দিন';

  @override
  String get age31to60 => '৩১–৬০ দিন';

  @override
  String get age60plus => '৬০+ দিন';

  @override
  String get highestDues => 'সবচেয়ে বেশি বাকি';

  @override
  String get noDues => 'এখন কারও কাছে বাকি নেই';

  @override
  String get exportReport => 'রিপোর্ট পাঠান';

  @override
  String get exportPdfSub => 'সারাংশ, বাকির বয়স ও সব বাকিদার';

  @override
  String get excel => 'Excel';

  @override
  String get exportExcelSub => 'এন্ট্রি ও ব্যালেন্স, Excel বা Sheets-এ খুলুন';

  @override
  String get reportTitle => 'রিপোর্ট';

  @override
  String get everyoneWhoOwes => 'সব বাকিদার';

  @override
  String get sheetEntries => 'এন্ট্রি';

  @override
  String get sheetBalances => 'ব্যালেন্স';

  @override
  String get colType => 'ধরন';

  @override
  String get colPhone => 'ফোন';

  @override
  String get colWho => 'কাস্টমার / সাপ্লায়ার';

  @override
  String weekOf(String start, String end) {
    return '$start–$end';
  }

  @override
  String get profit => 'লাভ';

  @override
  String profitSub(String month) {
    return '$month · বিক্রি থেকে খরচ ও ব্যয় বাদে';
  }

  @override
  String get sales => 'বিক্রি';

  @override
  String get cogs => 'বিক্রি হওয়া মালের খরচ';

  @override
  String get grossProfit => 'মোট লাভ';

  @override
  String get netProfit => 'নিট লাভ';

  @override
  String get profitByWeek => 'সপ্তাহ অনুযায়ী লাভ';

  @override
  String weekN(int n) {
    return 'সপ্তাহ $n';
  }

  @override
  String get mostProfitableItems => 'সবচেয়ে লাভের পণ্য';

  @override
  String soldEach(String qty, String amount) {
    return '$qtyটি বিক্রি · প্রতিটি $amount';
  }

  @override
  String noItemCost(String amount) {
    return '$amount বিক্রিতে পণ্যের খরচ নেই, তাই লাভ বেশি দেখাতে পারে। আসল লাভ দেখতে কেনা দামসহ পণ্য যোগ করুন।';
  }

  @override
  String get noProfitItems =>
      'কেনা দামসহ পণ্য বিক্রি করুন, তাহলে দেখবেন কোনটা বেশি লাভ দেয়';

  @override
  String get previousMonth => 'আগের মাস';

  @override
  String get nextMonth => 'পরের মাস';

  @override
  String get profitThisMonth => 'এই মাসের লাভ';

  @override
  String get products => 'পণ্য';

  @override
  String get productsSub => 'যেকোনো এন্ট্রিতে বেছে নিন, টাইপ করতে হবে না';

  @override
  String productsLearnedSub(int count, int voice) {
    return '$countটি পণ্য · $voiceটি কণ্ঠ থেকে শেখা';
  }

  @override
  String get listBuildsItself => 'আপনার তালিকা নিজে থেকেই তৈরি হয়';

  @override
  String get listBuildsItselfSub =>
      'আপনি যে নতুন পণ্য বলবেন, তার একক ও শেষ দাম সেভ হয়। পরের বার শুধু নাম বলুন।';

  @override
  String get searchProducts => 'পণ্য খুঁজুন';

  @override
  String allCount(int count) {
    return 'সব · $count';
  }

  @override
  String lowStockCount(int count) {
    return 'কম স্টক · $count';
  }

  @override
  String get productCol => 'পণ্য';

  @override
  String get sellPriceCol => 'বিক্রয় মূল্য';

  @override
  String buyAt(String amount) {
    return 'কেনা $amount';
  }

  @override
  String soldTimes(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count বার বিক্রি',
      one: 'একবার বিক্রি',
    );
    return '$_temp0 · $when';
  }

  @override
  String addedByYou(String date) {
    return 'আপনি যোগ করেছেন · $date';
  }

  @override
  String get voiceTag => 'কণ্ঠ';

  @override
  String get noPrice => 'দাম নেই';

  @override
  String perUnit(String amount, String unit) {
    return '$amount / $unit';
  }

  @override
  String stockLeft(String qty) {
    return '$qty বাকি';
  }

  @override
  String get outOfStock => 'স্টক শেষ';

  @override
  String get noProducts =>
      'এখনও কোনো পণ্য নেই। যা বিক্রি করেন যোগ করুন, বা বিল বানালে নিজে থেকেই যুক্ত হবে।';

  @override
  String get noProductsMatch => 'কিছু মেলেনি';

  @override
  String get addProduct => 'পণ্য যোগ করুন';

  @override
  String get newProduct => 'নতুন পণ্য';

  @override
  String get editProduct => 'পণ্য সম্পাদনা';

  @override
  String get productName => 'পণ্যের নাম';

  @override
  String get productNameHint => 'যেমন চিনি ১ কেজি';

  @override
  String get size => 'সাইজ';

  @override
  String get sizeHint => 'যেমন ৩ লিটার';

  @override
  String get sellPrice => 'বিক্রয় মূল্য';

  @override
  String get buyPrice => 'কেনা দাম';

  @override
  String sellPricePer(String unit) {
    return 'বিক্রয় মূল্য / $unit';
  }

  @override
  String buyPricePer(String unit) {
    return 'কেনা দাম / $unit';
  }

  @override
  String profitEach(String amount) {
    return 'প্রতিটিতে লাভ $amount';
  }

  @override
  String lossEach(String amount) {
    return 'প্রতিটিতে লোকসান $amount: কেনা দাম বিক্রয় মূল্যের চেয়ে বেশি';
  }

  @override
  String get unitLabel => 'কীভাবে বিক্রি হয়';

  @override
  String get stockNow => 'এখন স্টক';

  @override
  String get stockHint => 'গোনা হয় না';

  @override
  String get lowStockAt => 'কম স্টকের সীমা';

  @override
  String get barcode => 'বারকোড';

  @override
  String barcodeUsed(String name) {
    return '$name-এর এই বারকোড আছে';
  }

  @override
  String get expiry => 'মেয়াদ';

  @override
  String get pickMonth => 'মাস বেছে নিন';

  @override
  String get otherNames => 'অন্য নাম';

  @override
  String get otherNamesSub => 'টাইপ বা বললে গল্লা এগুলো চিনে নেয়';

  @override
  String get addName => 'নাম যোগ করুন';

  @override
  String get mergeWith => 'একসাথে করুন…';

  @override
  String get mergeWithSub => 'একই পণ্য দুবার সেভ? অন্যটিকে এতে মিলিয়ে দিন।';

  @override
  String mergeTitle(String other, String keep) {
    return '$other-কে $keep-এ মেলাবেন?';
  }

  @override
  String mergeBody(String other, String keep) {
    return 'এর বিক্রি, স্টক ও নাম $keep-এ যাবে। “$other” এর অন্য নাম হবে।';
  }

  @override
  String get merge => 'মেলান';

  @override
  String get merged => 'মেলানো হয়েছে';

  @override
  String get deleteProduct => 'পণ্য মুছুন';

  @override
  String deleteProductTitle(String name) {
    return '$name মুছবেন?';
  }

  @override
  String get deleteProductBody =>
      'এটি তালিকা থেকে সরবে। পুরোনো বিলে লাইন থাকবে।';

  @override
  String productDeleted(String name) {
    return '$name মুছে ফেলা হয়েছে';
  }

  @override
  String get saveProduct => 'পণ্য সেভ করুন';

  @override
  String soldStats(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count বার বিক্রি',
      one: 'একবার বিক্রি',
    );
    return '$_temp0 · শেষ $when';
  }

  @override
  String get unitPiece => 'পিস';

  @override
  String get unitKg => 'কেজি';

  @override
  String get unitG => 'গ্রাম';

  @override
  String get unitLitre => 'লিটার';

  @override
  String get unitMl => 'মি.লি.';

  @override
  String get unitDozen => 'ডজন';

  @override
  String get unitPack => 'প্যাকেট';

  @override
  String get unitBottle => 'বোতল';

  @override
  String get unitBag => 'বস্তা';

  @override
  String get unitTin => 'টিন';

  @override
  String get unitBundle => 'বান্ডিল';

  @override
  String get unitMetre => 'মিটার';

  @override
  String get catOilGhee => 'তেল ও ঘি';

  @override
  String get catFlourRice => 'আটা ও চাল';

  @override
  String get catDaal => 'ডাল';

  @override
  String get catSugarTea => 'চিনি ও চা';

  @override
  String get catSpices => 'মসলা';

  @override
  String get catSoap => 'সাবান ও ডিটারজেন্ট';

  @override
  String get catDrinks => 'পানীয়';

  @override
  String get catSnacks => 'স্ন্যাকস ও বিস্কুট';

  @override
  String get catDairy => 'দুধ ও ডিম';

  @override
  String get catTablets => 'ট্যাবলেট';

  @override
  String get catSyrups => 'সিরাপ';

  @override
  String get catInjections => 'ইনজেকশন';

  @override
  String get catBabyCare => 'শিশু যত্ন';

  @override
  String get catFirstAid => 'প্রাথমিক চিকিৎসা';

  @override
  String get catPhones => 'ফোন';

  @override
  String get catChargers => 'চার্জার ও কেবল';

  @override
  String get catCovers => 'কভার';

  @override
  String get catLoad => 'কার্ড ও রিচার্জ';

  @override
  String get catBread => 'পাউরুটি';

  @override
  String get catCakes => 'কেক ও মিষ্টি';

  @override
  String get catMen => 'পুরুষ';

  @override
  String get catWomen => 'মহিলা';

  @override
  String get catKids => 'শিশু';

  @override
  String get catUnstitched => 'আনস্টিচড';

  @override
  String get catTools => 'যন্ত্রপাতি';

  @override
  String get catPaint => 'রং';

  @override
  String get catElectric => 'ইলেকট্রিক';

  @override
  String get catPlumbing => 'প্লাম্বিং';

  @override
  String restock(String names) {
    return '$names আবার আনুন';
  }

  @override
  String lowOnStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পণ্যের স্টক কম',
      one: '১টি পণ্যের স্টক কম',
    );
    return '$_temp0';
  }

  @override
  String andMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String get newBill => 'নতুন বিল';

  @override
  String get newBillSub =>
      'পণ্য বেছে নিন, তারপর বাকি বা নগদ বিক্রি হিসেবে সেভ করুন';

  @override
  String get walkIn => 'সাধারণ ক্রেতা';

  @override
  String get pickCustomer => 'কাস্টমার বেছে নিন';

  @override
  String inThisBill(int count) {
    return 'এই বিলে · $count';
  }

  @override
  String get amountCol => 'টাকা';

  @override
  String eachPrice(String amount) {
    return 'প্রতিটি $amount';
  }

  @override
  String get total => 'মোট';

  @override
  String addToKhata(String amount) {
    return '$amount খাতায় যোগ করুন';
  }

  @override
  String get paidNow => 'এখন পরিশোধ';

  @override
  String addItemNamed(String name) {
    return '$name যোগ করুন';
  }

  @override
  String get less => 'কম';

  @override
  String onlyLeft(String qty) {
    return 'মাত্র $qty বাকি';
  }

  @override
  String get editLine => 'লাইন বদলান';

  @override
  String get quantity => 'পরিমাণ';

  @override
  String pricePer(String unit) {
    return 'দাম / $unit';
  }

  @override
  String get removeLine => 'সরান';

  @override
  String get noProductsYetBill =>
      'এখনও কোনো পণ্য নেই। আগে যা বিক্রি করেন যোগ করুন।';

  @override
  String get pickFromProducts => 'পণ্য থেকে বেছে নিন';

  @override
  String get moreQty => 'বেশি';

  @override
  String get supplierBill => 'সাপ্লায়ারের বিল';

  @override
  String get customerBill => 'কাস্টমারের বিল';

  @override
  String get flash => 'ফ্ল্যাশ';

  @override
  String get pickFromGallery => 'গ্যালারি থেকে নিন';

  @override
  String get takePhoto => 'ছবি তুলুন';

  @override
  String get typeInstead => 'টাইপ করে দিন';

  @override
  String get fitBillHint => 'বিলটি কোণগুলোর ভেতরে রাখুন';

  @override
  String get cameraDenied => 'বিল স্ক্যান করতে ক্যামেরার অনুমতি দিন';

  @override
  String get cameraMissing =>
      'ক্যামেরা পাওয়া যাচ্ছে না। ছবি বেছে নিন বা টাইপ করুন।';

  @override
  String get tryAgain => 'আবার চেষ্টা করুন';

  @override
  String get photoNotRead => 'ছবিটি খোলা যায়নি';

  @override
  String get removePhoto => 'ছবি সরান';

  @override
  String get zoom => 'বড় করুন';

  @override
  String get handwrittenBill => 'হাতে লেখা বিল';

  @override
  String get handBillSub => 'ছবি সেভ হয়েছে · শুধু মোট লিখুন';

  @override
  String get handBillSubNoPhoto => 'বিলের মোট লিখুন';

  @override
  String get cashSaleCaps => 'নগদ বিক্রি';

  @override
  String get couldNotRead =>
      'হাতের লেখা পড়া যায়নি। ছবিটি এই এন্ট্রির সাথে থাকবে।';

  @override
  String get pickSupplier => 'সাপ্লায়ার বেছে নিন';

  @override
  String get billTotal => 'বিলের মোট';

  @override
  String get addItemsNow => 'এখনই পণ্য যোগ করুন';

  @override
  String get orLaterFromBills => 'অথবা পরে \"সম্পূর্ণ করার বিল\" থেকে';

  @override
  String boughtAmount(String amount) {
    return 'কেনা $amount';
  }

  @override
  String creditAmount(String amount) {
    return 'বাকি $amount';
  }

  @override
  String cashSaleAmount(String amount) {
    return 'নগদ বিক্রি $amount';
  }

  @override
  String get paidForBill => 'বিলের পেমেন্ট';

  @override
  String get billsToComplete => 'সম্পূর্ণ করার বিল';

  @override
  String billsToCompleteCount(int count) {
    return 'সম্পূর্ণ করার বিল · $count';
  }

  @override
  String get billsToCompleteSub => 'মোট + ছবি সহ সেভ। সময় পেলে পণ্য যোগ করুন।';

  @override
  String get balancesAlreadyRight =>
      'ব্যালান্স আগে থেকেই ঠিক। পণ্য যোগ করলে শুধু বিস্তারিত বাড়ে।';

  @override
  String get addDetails => 'বিস্তারিত দিন';

  @override
  String get remindAt9 => 'বিল বাকি থাকলে গাল্লা রাত ৯টায় মনে করিয়ে দেয়';

  @override
  String get noBillsWaiting =>
      'কোনো বিল বাকি নেই। শুধু মোট ও ছবি দিয়ে সেভ করা বিল এখানে দেখায়।';

  @override
  String get addBillDetails => 'বিলের বিস্তারিত';

  @override
  String itemsOfTotal(String items, String total) {
    return 'পণ্য $items, বিলের মোট $total';
  }

  @override
  String amountLeft(String amount) {
    return '$amount বাকি';
  }

  @override
  String amountOver(String amount) {
    return '$amount বেশি';
  }

  @override
  String get addItemSearch => 'পণ্য যোগ করুন: খুঁজুন বা বারকোড স্ক্যান করুন';

  @override
  String itemsCaps(int count) {
    return 'পণ্য · $count';
  }

  @override
  String get later => 'পরে';

  @override
  String get saveDetails => 'বিস্তারিত সেভ করুন';

  @override
  String get detailsSaved => 'বিলের বিস্তারিত সেভ হয়েছে';

  @override
  String notifBillsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি বিল পণ্যের অপেক্ষায়',
      one: '১টি বিল পণ্যের অপেক্ষায়',
    );
    return '$_temp0';
  }

  @override
  String newProductNamed(String name) {
    return 'নতুন পণ্য: $name';
  }

  @override
  String billTotalStays(String amount) {
    return 'পণ্য মিলছে না? বিলের মোট $amount-ই থাকবে।';
  }

  @override
  String get checkBillDetails => 'বিলের বিস্তারিত দেখুন';

  @override
  String get readFromPhoto => 'ছবি থেকে পড়া · ঠিক করতে ট্যাপ করুন';

  @override
  String get readingBill => 'বিল পড়া হচ্ছে…';

  @override
  String get newSupplierWillSave => 'নতুন সাপ্লায়ার · আপনার তালিকায় সেভ হবে';

  @override
  String get newCustomerWillSave => 'নতুন কাস্টমার · আপনার তালিকায় সেভ হবে';

  @override
  String invoiceNo(String no) {
    return 'ইনভয়েস # $no';
  }

  @override
  String get netValueCaps => 'মোট মূল্য';

  @override
  String qtyTimesRate(String qty, String rate) {
    return '$qty × $rate';
  }

  @override
  String get itemsMatch => 'পণ্য মিলেছে';

  @override
  String itemsComeTo(String amount) {
    return 'পণ্যের মোট $amount';
  }

  @override
  String get handwrittenCheck => 'হাতে লেখা, দেখে নিন';

  @override
  String addToNamesKhata(String name) {
    return '$name-এর খাতায় যোগ করুন';
  }

  @override
  String get payByReminderSet => 'পেমেন্টের তারিখ বিল থেকে · রিমাইন্ডার সেট';

  @override
  String productsAddedRates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পণ্য দাম সহ আপনার তালিকায় যোগ হয়েছে',
      one: '১টি পণ্য দাম সহ আপনার তালিকায় যোগ হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String skippedBuyer(String name) {
    return '\"Sale To: $name\" বাদ দেওয়া হয়েছে (আপনার নিজের দোকান)';
  }

  @override
  String get retake => 'আবার তুলুন';

  @override
  String saveAmount(String amount) {
    return '$amount সেভ করুন';
  }

  @override
  String get changeItem => 'পণ্য বদলান';

  @override
  String get itemName => 'পণ্যের নাম';

  @override
  String get labelAndBarcode => 'লেবেল + বারকোড';

  @override
  String get fitLabelHint => 'লেবেলটি কোণগুলোর ভেতরে রাখুন';

  @override
  String get pointAtBarcode => 'বারকোডের দিকে ক্যামেরা ধরুন';

  @override
  String get barcodeFoundTakeLabel => 'বারকোড পাওয়া গেছে · লেবেলের ছবি তুলুন';

  @override
  String get noBarcodeFound =>
      'বারকোড পাওয়া যায়নি। কাছ থেকে আবার চেষ্টা করুন।';

  @override
  String get scanProduct => 'পণ্য স্ক্যান করুন';

  @override
  String get scanBarcode => 'বারকোড স্ক্যান করুন';

  @override
  String get filledFromLabel => 'লেবেল থেকে পূরণ · দেখে সেভ করুন';

  @override
  String barcodeSavedNote(String code) {
    return 'বারকোড $code সেভ হয়েছে। পরের বার বিলে যোগ করতে স্ক্যান করুন।';
  }

  @override
  String get fromLabel => 'লেবেল থেকে';

  @override
  String get labelMrp => 'লেবেলের MRP';

  @override
  String get lastBill => 'শেষ বিল';

  @override
  String get checkTag => 'দেখুন';

  @override
  String buyPriceFromBill(String name, String no) {
    return 'কেনা দাম $name-এর বিল #$no থেকে মিলেছে';
  }

  @override
  String buyPriceFromLastBill(String name) {
    return 'কেনা দাম $name-এর শেষ বিল থেকে মিলেছে';
  }

  @override
  String expiryAlertNote(String month) {
    return '$month-এর ৩০ দিন আগে মেয়াদ শেষের সতর্কতা';
  }

  @override
  String checkExpiry(String names) {
    return 'মেয়াদ দেখুন: $names';
  }

  @override
  String expiringSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পণ্যের মেয়াদ ৩০ দিনের মধ্যে শেষ',
      one: '১টি পণ্যের মেয়াদ ৩০ দিনের মধ্যে শেষ',
    );
    return '$_temp0';
  }

  @override
  String get speakEntrySub => 'উর্দু, হিন্দি বা ইংরেজি';

  @override
  String get listening => 'শুনছে…';

  @override
  String get tapMicToSpeak => 'মাইক চেপে বলুন';

  @override
  String get gallaUnderstood => 'গাল্লা বুঝেছে';

  @override
  String noteAndDay(String note, String day) {
    return 'নোট: $note · $day';
  }

  @override
  String savingInEdit(int seconds) {
    return '$seconds সেকেন্ডে সেভ · বদলাতে Edit চাপুন';
  }

  @override
  String get youCanAlsoSay => 'আপনি এটাও বলতে পারেন';

  @override
  String get voiceExampleGot => '“সানা ৫০০০ দিল” → আপনি পেলেন';

  @override
  String get voiceExampleGave => '“হামজা ৬৫০ বাকি” → আপনি দিলেন';

  @override
  String get voiceExamplePaid =>
      '“উসমান ট্রেডার্সকে ৩৫০০ দিলাম” → সাপ্লায়ারকে পেমেন্ট';

  @override
  String get saveNow => 'এখনই সেভ করুন';

  @override
  String get didntCatch => 'বোঝা যায়নি। মাইক চেপে আবার বলুন।';

  @override
  String get whoIsIt => 'কে?';

  @override
  String get someoneElse => 'অন্য কেউ';

  @override
  String get sayTheAmount => 'টাকার অঙ্ক শোনা যায়নি। আবার বলুন বা Edit চাপুন।';

  @override
  String get gaveOrGot => 'টাকা কোন দিকে গেল?';

  @override
  String get micDenied => 'বলে এন্ট্রি করতে মাইকের অনুমতি দিন।';

  @override
  String get voiceOnlineNotice =>
      'আপনার কণ্ঠ Google লেখায় বদলায়। ফোনেই রাখতে অফলাইন ভয়েস ডাউনলোড করুন।';

  @override
  String get speak => 'বলুন';

  @override
  String get voiceBill => 'ভয়েস বিল';

  @override
  String get voiceBillSub => 'প্রতিটি জিনিস বলুন: নাম · পরিমাণ · দাম';

  @override
  String get voiceBillMoreSub => 'জিনিস বলুন, গাল্লা বিল লিখবে';

  @override
  String billSoFar(int count) {
    return 'এ পর্যন্ত বিল · $count';
  }

  @override
  String get holdMicToSpeak => 'মাইক চেপে ধরে বলুন';

  @override
  String get tapMicToStart => 'শুরু করতে মাইক চাপুন';

  @override
  String get listeningLift => 'শুনছে… শেষ হলে আঙুল তুলুন';

  @override
  String get listeningTapStop => 'শুনছে… থামাতে চাপুন';

  @override
  String get worksOfflineLangs =>
      'ইন্টারনেট ছাড়া চলে · উর্দু, হিন্দি বা ইংরেজি';

  @override
  String get needsInternetLangs =>
      'এই ফোনে ইন্টারনেট লাগবে · উর্দু, হিন্দি বা ইংরেজি';

  @override
  String get voiceBillTip => 'মাইক চেপে বলুন: ডাল আধা কেজি ১৫০';

  @override
  String get checkAndSave => 'দেখে সেভ করুন';

  @override
  String get discardThisBill => 'এই বিল বাদ দেবেন?';

  @override
  String get discardBillBody => 'বলা লাইনগুলো মুছে যাবে।';

  @override
  String get keep => 'রাখুন';

  @override
  String voiceBillToday(String time) {
    return 'ভয়েস বিল · আজ $time';
  }

  @override
  String linesNeedPrice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি লাইনের দাম দরকার। ঠিক করতে চাপুন।',
      one: '১টি লাইনের দাম দরকার। ঠিক করতে চাপুন।',
    );
    return '$_temp0';
  }

  @override
  String linesNeedCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি লাইন দেখতে হবে। ঠিক করতে চাপুন।',
      one: '১টি লাইন দেখতে হবে। ঠিক করতে চাপুন।',
    );
    return '$_temp0';
  }

  @override
  String get priceNotHeard => 'দাম শোনা যায়নি';

  @override
  String useAmount(String amount) {
    return '$amount নিন';
  }

  @override
  String lastTimeAmount(String amount) {
    return 'গতবার $amount';
  }

  @override
  String get whichItem => 'কোন জিনিস?';

  @override
  String get newItem => 'নতুন জিনিস';

  @override
  String get newItemTag => 'নতুন';

  @override
  String get addByVoice => 'বলে যোগ করুন';

  @override
  String get typeAnItem => 'জিনিস লিখুন';

  @override
  String whenPriced(String names) {
    return '+ $names দাম দিলে';
  }

  @override
  String get fixThisLine => 'এই লাইন ঠিক করুন';

  @override
  String heardText(String text) {
    return 'শোনা: “$text”';
  }

  @override
  String priceIn(String symbol) {
    return 'দাম ($symbol)';
  }

  @override
  String lastSoldFor(String amount, String date) {
    return 'গতবার $amount-এ বিক্রি · $date';
  }

  @override
  String lastPriceFor(String amount) {
    return 'শেষ দাম $amount';
  }

  @override
  String get saveLine => 'লাইন সেভ করুন';

  @override
  String get voiceSettings => 'ভয়েস';

  @override
  String get voiceSettingsSub => 'ভাষা, মাইকের ধরন, দাম যাচাই';

  @override
  String get voiceLanguage => 'ভাষা';

  @override
  String get langAuto => 'স্বয়ংক্রিয়';

  @override
  String get langUrdu => 'উর্দু';

  @override
  String get langHindi => 'হিন্দি';

  @override
  String get langEnglish => 'ইংরেজি';

  @override
  String get micStyle => 'মাইকের ধরন';

  @override
  String get holdToTalk => 'চেপে ধরে বলুন';

  @override
  String get tapStartStop => 'শুরু করতে চাপুন / থামাতে চাপুন';

  @override
  String get offlineVoice => 'অফলাইন ভয়েস';

  @override
  String get offlineVoiceSub =>
      'গাল্লা ফোনের নিজের ভয়েস টাইপিং ব্যবহার করে। ফোনের ভয়েস সেটিংসে উর্দু বা হিন্দি অফলাইন যোগ করুন।';

  @override
  String get priceCheckWarning => 'দাম যাচাই সতর্কতা';

  @override
  String get priceCheckSub => 'দাম আগের থেকে অনেক আলাদা হলে হলুদ';

  @override
  String get sayAgain => 'আবার বলুন';

  @override
  String get myShopCaps => 'আমার দোকান';

  @override
  String get appCaps => 'অ্যাপ';

  @override
  String get helpCaps => 'সাহায্য';

  @override
  String get businessProfile => 'ব্যবসার তথ্য';

  @override
  String get addShopDetails => 'দোকানের নাম ও ফোন দিন';

  @override
  String get paymentQrOnSlips => 'স্লিপে পেমেন্ট QR';

  @override
  String qrOnEverySlip(String name) {
    return '$name · প্রতিটি স্লিপ ও PDF-এ';
  }

  @override
  String get qrOnSlipsOn => 'প্রতিটি স্লিপ ও PDF-এ';

  @override
  String get addQrHint => 'আপনার bKash বা ব্যাংক QR দিন';

  @override
  String productsCountLow(int count, int low) {
    return '$countটি জিনিস · $lowটি কম স্টক';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি জিনিস',
      zero: 'এখনো কিছু নেই',
    );
    return '$_temp0';
  }

  @override
  String get languageAndCurrency => 'ভাষা ও মুদ্রা';

  @override
  String languageCurrencySub(String language, String currency) {
    return '$language · $currency';
  }

  @override
  String get pinAndFingerprint => 'PIN + আঙুলের ছাপ';

  @override
  String get backupTitle => 'ব্যাকআপ';

  @override
  String get backupSubOff => 'আপনার Google Drive-এ কপি রাখুন';

  @override
  String get importFromContacts => 'কন্টাক্ট বা Excel থেকে আনুন';

  @override
  String get soundsTitle => 'শব্দ';

  @override
  String get soundsSub => 'টাকা এলে হালকা শব্দ';

  @override
  String get sendFeedback => 'মতামত পাঠান';

  @override
  String get sendFeedbackSub => 'কী ঠিক করব বা যোগ করব বলুন';

  @override
  String get feedbackHint => 'আমরা কী ঠিক করব বা যোগ করব?';

  @override
  String get feedbackSend => 'পাঠান';

  @override
  String get feedbackSubject => 'গাল্লা মতামত';

  @override
  String get noEmailApp => 'ইমেইল অ্যাপ পাওয়া যায়নি';

  @override
  String get rateGalla => 'Play Store-এ গাল্লাকে রেট দিন';

  @override
  String get shareGalla => 'কোনো দোকানদারকে গাল্লা পাঠান';

  @override
  String get shareGallaSub => 'WhatsApp-এ অ্যাপের লিংক পাঠান';

  @override
  String shareGallaText(String link) {
    return 'আমি আমার দোকানের খাতা গাল্লায় রাখি। ফ্রি, ইন্টারনেট ছাড়া চলে: $link';
  }

  @override
  String get toolsCaps => 'আরও টুল';

  @override
  String get deleteAllData => 'সব ডেটা মুছুন';

  @override
  String get deleteAllDataSub => 'এই ফোন থেকে সব খাতা, বিল ও ছবি মুছে দেয়';

  @override
  String get deleteAllTitle => 'সব মুছে ফেলবেন?';

  @override
  String get deleteAllBody =>
      'এই ফোনের সব কাস্টমার, সাপ্লায়ার, এন্ট্রি, বিল, পণ্য ও ছবি মুছে যাবে। এটি ফেরানো যাবে না।';

  @override
  String get typeDeleteToConfirm => 'নিশ্চিত করতে DELETE লিখুন';

  @override
  String get deleteEverything => 'সব মুছুন';

  @override
  String get address => 'ঠিকানা (ঐচ্ছিক)';

  @override
  String get printedOnSlipsShort => 'স্লিপ ও PDF-এ দেখায়';

  @override
  String get pickQrImage => 'QR ছবি বাছুন';

  @override
  String get changeQr => 'বদলান';

  @override
  String get removeQr => 'সরান';

  @override
  String get qrLabel => 'QR-এর নাম (যেমন bKash)';

  @override
  String get qrSaved => 'QR সেভ হয়েছে। প্রতিটি স্লিপে দেখাবে।';

  @override
  String get saved => 'সেভ হয়েছে';

  @override
  String get comingNext => 'শীঘ্রই আসছে';

  @override
  String get enterYourPin => 'আপনার ৪ সংখ্যার PIN দিন';

  @override
  String get wrongPin => 'ভুল PIN। আবার চেষ্টা করুন।';

  @override
  String pinPaused(String time) {
    return 'অনেকবার চেষ্টা হয়েছে। $time পরে আবার চেষ্টা করুন';
  }

  @override
  String get forgotPinGoogle =>
      'PIN ভুলে গেছেন? Google অ্যাকাউন্ট দিয়ে রিসেট করুন';

  @override
  String get forgotPinPhone => 'PIN ভুলে গেছেন? ফোনের স্ক্রিন লক ব্যবহার করুন';

  @override
  String get unlockReason => 'গাল্লা খুলুন';

  @override
  String get resetPinReason => 'PIN রিসেট করতে নিশ্চিত করুন এটি আপনি';

  @override
  String get lockTurnedOff => 'অ্যাপ লক বন্ধ। More → App lock-এ নতুন PIN দিন।';

  @override
  String get setPinTitle => '৪ সংখ্যার PIN দিন';

  @override
  String get setPinSub => 'গাল্লা খোলার সময় এটি দিতে হবে';

  @override
  String get confirmPinTitle => 'PIN আবার দিন';

  @override
  String get pinsDontMatch => 'PIN মেলেনি। আবার শুরু করুন।';

  @override
  String get appLockOnToast => 'অ্যাপ লক চালু';

  @override
  String get unlockWithFingerprint => 'আঙুলের ছাপে খুলুন';

  @override
  String get noFingerprintOnPhone => 'এই ফোনে আঙুলের ছাপ সেট নেই';

  @override
  String get fingerprintReason => 'আঙুলের ছাপ নিশ্চিত করুন';

  @override
  String get lockAfterTitle => 'কখন লক হবে';

  @override
  String get lockRightAway => 'সাথে সাথে';

  @override
  String lockAfterSeconds(int count) {
    return '$count সেকেন্ড পরে';
  }

  @override
  String lockAfterMinutes(int count) {
    return '$count মিনিট পরে';
  }

  @override
  String get changePin => 'PIN বদলান';

  @override
  String get enterCurrentPin => 'বর্তমান PIN দিন';

  @override
  String get enterPinToContinue => 'চালিয়ে যেতে PIN দিন';

  @override
  String get appLockAbout => 'গাল্লা খোলার সময় এবং কিছু মোছার আগে PIN চায়।';

  @override
  String get appLockOff => 'বন্ধ';

  @override
  String get backupRestoreTitle => 'ব্যাকআপ ও রিস্টোর';

  @override
  String get backupRestoreSub => 'ফোন হারালেও আপনার খাতা নিরাপদ';

  @override
  String backedUpAt(String when) {
    return 'ব্যাকআপ হয়েছে $when';
  }

  @override
  String get notBackedUpYet => 'এখনো ব্যাকআপ হয়নি';

  @override
  String noBackupForDays(int count) {
    return '$count দিন ব্যাকআপ নেই';
  }

  @override
  String googleDriveAccount(String email) {
    return 'Google Drive · $email';
  }

  @override
  String get backUpNow => 'এখনই ব্যাকআপ';

  @override
  String get backingUp => 'ব্যাকআপ হচ্ছে…';

  @override
  String get backupDone => 'Google Drive-এ ব্যাকআপ হয়েছে';

  @override
  String get backupFailed =>
      'ব্যাকআপ শেষ হয়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get backupNotSetUp =>
      'গাল্লার এই সংস্করণে Google Drive ব্যাকআপ সেট নেই। আপনার খাতা এই ফোনেই আছে।';

  @override
  String get connectFailed => 'Google-এ যুক্ত হওয়া যায়নি। আবার চেষ্টা করুন।';

  @override
  String get settingsCaps => 'সেটিংস';

  @override
  String get autoBackupNightly => 'প্রতি রাতে নিজে থেকে ব্যাকআপ';

  @override
  String get autoBackupNightlySub => 'রাত ৯টায়, Wi-Fi বা মোবাইল ডেটায়';

  @override
  String get warnNoBackup => '৩ দিন ব্যাকআপ না হলে জানান';

  @override
  String get recentBackupsCaps => 'সাম্প্রতিক ব্যাকআপ';

  @override
  String backupEntriesSize(String entries, String size) {
    return '$entries এন্ট্রি · $size';
  }

  @override
  String get backupsLoadFailed => 'ব্যাকআপ লোড হয়নি। ইন্টারনেট দেখুন।';

  @override
  String get noBackupsYet => 'এই Google অ্যাকাউন্টে এখনো ব্যাকআপ নেই';

  @override
  String get restoreFromBackup => 'ব্যাকআপ থেকে ফেরত আনুন';

  @override
  String get chooseBackup => 'একটি ব্যাকআপ বাছুন';

  @override
  String get restoreConfirmTitle => 'এই ব্যাকআপ ফেরত আনবেন?';

  @override
  String restoreConfirmBody(String when) {
    return 'এই ফোনের খাতা $when-এর ব্যাকআপ দিয়ে বদলে যাবে।';
  }

  @override
  String get restoreAction => 'ফেরত আনুন';

  @override
  String get restoreDownloading => 'ব্যাকআপ ডাউনলোড হচ্ছে…';

  @override
  String get restoreChecking => 'ব্যাকআপ যাচাই হচ্ছে…';

  @override
  String get restoreRestoring => 'আপনার খাতা ফেরত আসছে…';

  @override
  String get restoreDone => 'ব্যাকআপ ফেরত এসেছে';

  @override
  String get restoreFailedTitle => 'ফেরত আনা যায়নি';

  @override
  String get restoreFailedSafe => 'এই ফোনে কিছুই বদলায়নি।';

  @override
  String get restoreFailedNetwork =>
      'ব্যাকআপ ডাউনলোড হয়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get restoreFailedDamaged => 'এই ব্যাকআপটি নষ্ট।';

  @override
  String get restoreFailedNewer =>
      'এই ব্যাকআপ গাল্লার নতুন সংস্করণের। আগে Play Store থেকে গাল্লা আপডেট করুন।';

  @override
  String get disconnectGoogle => 'Google অ্যাকাউন্ট সরান';

  @override
  String lastBackupAt(String when) {
    return 'শেষ: $when';
  }

  @override
  String dayAtTime(String day, String time) {
    return '$day, $time';
  }

  @override
  String get backupToKeepSafe => 'খাতা নিরাপদ রাখতে এখনই ব্যাকআপ করুন';

  @override
  String get deleteAllDriveToo => 'আপনার Google Drive ব্যাকআপও মুছে যাবে।';

  @override
  String connectedAs(String email) {
    return 'যুক্ত · $email';
  }

  @override
  String get wrongGoogleAccount => 'এটি ব্যাকআপের Google অ্যাকাউন্ট নয়।';

  @override
  String get backupIncludePhotos => 'বিলের ছবিও';

  @override
  String get backupIncludePhotosSub => 'Drive-এ বেশি জায়গা লাগে';

  @override
  String get importTitle => 'গ্রাহক ইমপোর্ট করুন';

  @override
  String get importFromContactsTitle => 'আপনার কন্টাক্ট থেকে';

  @override
  String get importFromContactsSub =>
      'একটি একটি করে বাছুন। গাল্লা আপনার পুরো কন্টাক্ট তালিকা পড়ে না।';

  @override
  String get pickAContact => 'কন্টাক্ট বাছুন';

  @override
  String get importFromFileTitle => 'Excel বা CSV থেকে';

  @override
  String get importFromFileSub =>
      'কলাম: নাম, ফোন, বাকি, ধরন (গ্রাহক বা সাপ্লায়ার)। বাকি মানে আজ কত পাওনা; অগ্রিমের জন্য − দিন।';

  @override
  String get chooseFile => 'ফাইল বাছুন';

  @override
  String get importAddAs => 'যেভাবে যোগ হবে';

  @override
  String importToAdd(int count) {
    return 'যোগ হবে · $count';
  }

  @override
  String get importAlreadyIn => 'আগে থেকেই গাল্লায় আছে';

  @override
  String importAddCount(int count) {
    return '$count যোগ করুন';
  }

  @override
  String importDone(int count) {
    return '$count আপনার খাতায় যোগ হয়েছে';
  }

  @override
  String importSkippedRows(int count) {
    return 'নামহীন $countটি সারি বাদ দেওয়া হয়েছে';
  }

  @override
  String get importBadFile =>
      'ফাইলটি পড়া যায়নি। .xlsx বা .csv হিসেবে সেভ করে আবার চেষ্টা করুন।';

  @override
  String get importNothing => 'এই ফাইলে কোনো গ্রাহক পাওয়া যায়নি';

  @override
  String advanceAmount(String amount) {
    return 'অগ্রিম $amount';
  }

  @override
  String get removeRow => 'সরান';
}
