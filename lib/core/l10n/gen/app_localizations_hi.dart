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

  @override
  String get welcomeHeadline => 'आपकी दुकान का खाता,\nआपकी जेब में सुरक्षित';

  @override
  String get welcomeFeature1 => '3 टैप में उधार लिखें';

  @override
  String get welcomeFeature1Sub => 'या बस बोल दें';

  @override
  String get welcomeFeature2 => 'व्हाट्सऐप पर रिमाइंडर और पर्ची';

  @override
  String get welcomeFeature2Sub => 'जल्दी पैसे पाएँ';

  @override
  String get welcomeFeature3 => 'इंटरनेट के बिना चलता है';

  @override
  String get welcomeFeature3Sub => 'न साइनअप, न OTP';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get haveBackupRestore => 'मेरे पास बैकअप है · रिस्टोर करें';

  @override
  String get chooseLanguage => 'अपनी भाषा चुनें';

  @override
  String get changeLaterInSettings =>
      'आप इसे बाद में सेटिंग्स में बदल सकते हैं';

  @override
  String get countryFoundFromPhone => 'देश · आपके फ़ोन से पता चला';

  @override
  String get country => 'देश';

  @override
  String get currency => 'मुद्रा';

  @override
  String get currencyFromCountry => 'आपके देश से तय · बदल सकते हैं';

  @override
  String get more => 'और';

  @override
  String get searchCountry => 'देश खोजें';

  @override
  String get aboutYourShop => 'आपकी दुकान';

  @override
  String get printedOnSlips => 'आपकी पर्चियों और PDF पर छपेगा';

  @override
  String get shopName => 'दुकान का नाम';

  @override
  String get shopPhoneOptional => 'दुकान का फ़ोन (वैकल्पिक)';

  @override
  String get whatDoYouSell => 'आप क्या बेचते हैं?';

  @override
  String get shopTypeHint => 'हम आपकी दुकान के हिसाब से तैयार कैटेगरी जोड़ेंगे';

  @override
  String get shopTypeGeneral => 'किराना';

  @override
  String get shopTypeWholesale => 'होलसेल';

  @override
  String get shopTypeMedical => 'मेडिकल';

  @override
  String get shopTypeMobile => 'मोबाइल शॉप';

  @override
  String get shopTypeBakery => 'बेकरी';

  @override
  String get shopTypeClothes => 'कपड़े';

  @override
  String get shopTypeHardware => 'हार्डवेयर';

  @override
  String get shopTypeOther => 'अन्य';

  @override
  String get defaultShopName => 'मेरी दुकान';

  @override
  String get keepLedgerSafe => 'अपना खाता सुरक्षित रखें';

  @override
  String get bothOptional => 'दोनों वैकल्पिक हैं। बाद में भी चालू कर सकते हैं।';

  @override
  String get appLock => 'ऐप लॉक';

  @override
  String get appLockSub => 'गल्ला खोलने के लिए PIN या फ़िंगरप्रिंट';

  @override
  String get pinSet => 'PIN सेट है';

  @override
  String get driveBackup => 'गूगल ड्राइव बैकअप';

  @override
  String get driveBackupSub => 'फ़ोन खो जाए तब भी खाता सुरक्षित';

  @override
  String get connectGoogle => 'गूगल अकाउंट जोड़ें';

  @override
  String get backupOwnDrive =>
      'बैकअप आपकी अपनी ड्राइव में जाता है। गल्ला इसे नहीं देखता।';

  @override
  String get connected => 'जुड़ गया';

  @override
  String get addFirstCustomer => 'अपना पहला ग्राहक जोड़ें';

  @override
  String get addFirstCustomerSub =>
      'वह व्यक्ति जो आपसे सबसे ज़्यादा उधार लेता है';

  @override
  String get pickFromContacts => 'फ़ोन कॉन्टैक्ट से चुनें';

  @override
  String get fastestWay => 'शुरू करने का सबसे तेज़ तरीका';

  @override
  String get typeAName => 'नाम लिखें';

  @override
  String get nameAndNumber => 'नाम और नंबर';

  @override
  String get importFromExcel => 'एक्सेल या दूसरे खाता ऐप से लाएँ';

  @override
  String get bringOldRecord => 'अपना पुराना रिकॉर्ड लाएँ';

  @override
  String get scanPaperPage => 'अपने कागज़ी खाते का पेज स्कैन करें';

  @override
  String get suppliersToo => 'सप्लायर भी? होम पर सप्लायर टैब से जोड़ें।';

  @override
  String get doItLater => 'बाद में करूँगा';

  @override
  String get name => 'नाम';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get optional => 'वैकल्पिक';

  @override
  String get add => 'जोड़ें';
}
