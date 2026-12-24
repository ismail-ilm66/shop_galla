// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'शॉप गल्ला';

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

  @override
  String get myBusiness => 'मेरा कारोबार';

  @override
  String get addBusiness => 'एक और कारोबार जोड़ें';

  @override
  String remindersToday(int count) {
    return 'रिमाइंडर, आज $count';
  }

  @override
  String get youWillGet => 'आपको मिलेंगे';

  @override
  String get youWillGive => 'आप देंगे';

  @override
  String fromCustomers(int count) {
    return '$count ग्राहकों से';
  }

  @override
  String toSuppliers(int count) {
    return '$count सप्लायरों को';
  }

  @override
  String overdue30(String amount) {
    return '$amount 30+ दिन से बकाया';
  }

  @override
  String customersCount(int count) {
    return 'ग्राहक · $count';
  }

  @override
  String suppliersCount(int count) {
    return 'सप्लायर · $count';
  }

  @override
  String get searchCustomer => 'ग्राहक या फ़ोन खोजें';

  @override
  String get searchSupplier => 'सप्लायर या फ़ोन खोजें';

  @override
  String get filterAndSort => 'फ़िल्टर और क्रम';

  @override
  String get sortRecent => 'सबसे हाल का';

  @override
  String get sortHighest => 'सबसे ज़्यादा रकम';

  @override
  String get sortName => 'नाम अ–ज्ञ';

  @override
  String get sortOldestDue => 'सबसे पुरानी तारीख';

  @override
  String get filterAll => 'सभी';

  @override
  String get filterAdvance => 'एडवांस';

  @override
  String get filterSettled => 'साफ़';

  @override
  String get sortBy => 'क्रम';

  @override
  String get show => 'दिखाएँ';

  @override
  String get due => 'बकाया';

  @override
  String get toPay => 'देना है';

  @override
  String get advance => 'एडवांस';

  @override
  String get settled => 'साफ़';

  @override
  String lastGave(String amount) {
    return 'दिया $amount';
  }

  @override
  String lastGot(String amount) {
    return 'मिला $amount';
  }

  @override
  String lastBought(String amount) {
    return 'खरीदा $amount';
  }

  @override
  String lastPaid(String amount) {
    return 'चुकाया $amount';
  }

  @override
  String get openingBalance => 'पुराना बैलेंस';

  @override
  String get noEntriesYet => 'अभी कोई एंट्री नहीं';

  @override
  String daysAgo(int count) {
    return '$count दिन पहले';
  }

  @override
  String get quickEntry => 'क्विक एंट्री';

  @override
  String get speakAnEntry => 'बोलकर लिखें';

  @override
  String get addCustomer => 'ग्राहक जोड़ें';

  @override
  String get addSupplier => 'सप्लायर जोड़ें';

  @override
  String get noCustomersYet => 'अभी कोई ग्राहक नहीं';

  @override
  String get noSuppliersYet => 'अभी कोई सप्लायर नहीं';

  @override
  String get noMatches => 'खोज से कुछ नहीं मिला';

  @override
  String get addFirstPartyHint =>
      'जोड़ने के लिए + दबाएँ, या क्विक एंट्री इस्तेमाल करें।';

  @override
  String partyAdded(String name) {
    return '$name जुड़ गए';
  }

  @override
  String get homeTipBody => 'अब पहला उधार लिखें। सिर्फ़ 3 टैप।';

  @override
  String get homeTipSteps =>
      'क्विक एंट्री दबाएँ → रकम लिखें → नाम दबाएँ → आपने दिया दबाएँ';

  @override
  String get homeTipNoParty => 'आपका खाता तैयार है';

  @override
  String get gotIt => 'समझ गया';

  @override
  String get editCustomer => 'ग्राहक बदलें';

  @override
  String get editSupplier => 'सप्लायर बदलें';

  @override
  String get nameFillsItself => 'नाम और नंबर अपने आप भर जाएँगे';

  @override
  String get oldBalanceOptional => 'पुराना बैलेंस (वैकल्पिक)';

  @override
  String get theyOweYou => 'उन्हें देना है';

  @override
  String get youOweThem => 'आपको देना है';

  @override
  String get none => 'कोई नहीं';

  @override
  String get other => 'अन्य';

  @override
  String get limitWarnHint => 'इससे ज़्यादा देने से पहले गल्ला आपको बताएगा';

  @override
  String get tag => 'टैग';

  @override
  String get tagRegular => 'नियमित';

  @override
  String get tagGoodPayer => 'समय पर देने वाला';

  @override
  String get tagLatePayer => 'देर से देने वाला';

  @override
  String get saveCustomer => 'ग्राहक सेव करें';

  @override
  String get saveSupplier => 'सप्लायर सेव करें';

  @override
  String get enterName => 'नाम लिखें';

  @override
  String get amount => 'रकम';

  @override
  String get contactNoNumber => 'इस कॉन्टैक्ट का कोई फ़ोन नंबर नहीं';

  @override
  String nameAlreadyExists(String name) {
    return '$name पहले से सूची में है';
  }

  @override
  String get addAnyway => 'फिर भी जोड़ें';

  @override
  String get discardChangesTitle => 'बदलाव छोड़ दें?';

  @override
  String get discardChangesBody => 'जो आपने लिखा वह हट जाएगा।';

  @override
  String partyWillGiveYou(String name) {
    return '$name आपको देंगे';
  }

  @override
  String youWillGiveParty(String name) {
    return 'आप $name को देंगे';
  }

  @override
  String advanceFromParty(String name) {
    return '$name का एडवांस';
  }

  @override
  String advancePaidToParty(String name) {
    return '$name को दिया एडवांस';
  }

  @override
  String collectBy(String date) {
    return '$date तक वसूलें';
  }

  @override
  String payBy(String date) {
    return '$date तक चुकाएँ';
  }

  @override
  String get setCollectDate => 'वसूली की तारीख़ लगाएँ';

  @override
  String get setPayDate => 'चुकाने की तारीख़ लगाएँ';

  @override
  String get remind => 'याद दिलाएँ';

  @override
  String get statement => 'स्टेटमेंट';

  @override
  String get whatsapp => 'व्हाट्सऐप';

  @override
  String get call => 'कॉल';

  @override
  String get payLater => 'बाद में चुकाएँ';

  @override
  String get scanBill => 'बिल स्कैन करें';

  @override
  String get entriesCol => 'एंट्री';

  @override
  String get youGaveCol => 'आपने दिया';

  @override
  String get youGotCol => 'आपको मिला';

  @override
  String get boughtCol => 'खरीदा';

  @override
  String get paidCol => 'चुकाया';

  @override
  String balanceShort(String amount) {
    return 'बैलेंस $amount';
  }

  @override
  String paymentVia(String account) {
    return 'भुगतान · $account';
  }

  @override
  String paidVia(String account) {
    return 'चुकाया · $account';
  }

  @override
  String get payment => 'भुगतान';

  @override
  String get billTag => 'बिल';

  @override
  String get detailsPending => 'विवरण बाकी';

  @override
  String get moreOptions => 'और विकल्प';

  @override
  String deletePartyTitle(String name) {
    return '$name को हटाएँ?';
  }

  @override
  String get deletePartyBody =>
      'ये सूची से हट जाएँगे। इनकी एंट्री रिपोर्ट और हिस्ट्री में रहेंगी।';

  @override
  String get noPhoneNumber => 'कोई फ़ोन नंबर सेव नहीं';

  @override
  String get addPhone => 'नंबर जोड़ें';

  @override
  String get noEntriesHint =>
      'पहली एंट्री लिखने के लिए नीचे आपने दिया या आपको मिला दबाएँ।';

  @override
  String get removeDate => 'तारीख़ हटाएँ';

  @override
  String get whatsappNotInstalled => 'व्हाट्सऐप इंस्टॉल नहीं है';

  @override
  String get boughtMaal => 'माल खरीदा';

  @override
  String get boughtThisMonth => 'इस महीने खरीदा';

  @override
  String get gaveThisMonth => 'इस महीने दिया';

  @override
  String get showOlder => 'पुरानी एंट्री दिखाएँ';

  @override
  String youGaveTo(String name) {
    return 'आपने $name को दिया';
  }

  @override
  String youGotFrom(String name) {
    return 'आपको $name से मिला';
  }

  @override
  String boughtFrom(String name) {
    return '$name से खरीदा';
  }

  @override
  String paidTo(String name) {
    return '$name को चुकाया';
  }

  @override
  String get addsToTheirDue => 'उनका बकाया बढ़ेगा';

  @override
  String get lowersTheirDue => 'उनका बकाया घटेगा';

  @override
  String get addsToYourDue => 'आपका बकाया बढ़ेगा';

  @override
  String get lowersYourDue => 'आपका बकाया घटेगा';

  @override
  String newBalanceDue(String amount) {
    return 'नया बैलेंस: $amount बाकी';
  }

  @override
  String newBalanceToPay(String amount) {
    return 'नया बैलेंस: $amount चुकाना है';
  }

  @override
  String newBalanceAdvance(String amount) {
    return 'नया बैलेंस: $amount एडवांस';
  }

  @override
  String get newBalanceSettled => 'नया बैलेंस: हिसाब बराबर';

  @override
  String get itemsOrNote => 'सामान या नोट';

  @override
  String todayWithDate(String date) {
    return 'आज, $date';
  }

  @override
  String dueOn(String date) {
    return 'देय $date';
  }

  @override
  String get dueDate => 'देय तारीख़';

  @override
  String viaAccount(String account) {
    return '$account से';
  }

  @override
  String get paidViaTitle => 'किससे भुगतान';

  @override
  String get saveEntry => 'एंट्री सेव करें';

  @override
  String get entrySaved => 'एंट्री सेव हो गई';

  @override
  String get enterAmount => 'रक़म लिखें';

  @override
  String get alreadyDue => 'पहले से बाकी';

  @override
  String get thisEntry => 'यह एंट्री';

  @override
  String get newBalance => 'नया बैलेंस';

  @override
  String get theirLimit => 'उनकी सीमा';

  @override
  String get giveAnyway => 'फिर भी दें';

  @override
  String get askToPayFirst => 'पहले भुगतान माँगें';

  @override
  String giveOnlyUpTo(String amount) {
    return 'सिर्फ़ $amount दें (सीमा तक)';
  }

  @override
  String lastPaymentDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'आख़िरी भुगतान $days दिन पहले।',
      one: 'आख़िरी भुगतान कल।',
      zero: 'आख़िरी भुगतान आज।',
    );
    return '$_temp0';
  }

  @override
  String get noPaymentYet => 'अभी तक कोई भुगतान नहीं।';

  @override
  String reminderMessage(String name, String shop, String amount) {
    return 'नमस्ते $name, $shop पर आपका बकाया $amount है। कृपया जल्द चुका दें। धन्यवाद।';
  }

  @override
  String get quickEntryHint => 'रकम → कौन → दिया या मिला';

  @override
  String toName(String name) {
    return '$name को';
  }

  @override
  String get recentCustomers => 'हाल के ग्राहक';

  @override
  String get recentSuppliers => 'हाल के सप्लायर';

  @override
  String get newParty => 'नया';

  @override
  String get findOrAdd => 'खोजें या जोड़ें';

  @override
  String get note => 'नोट';

  @override
  String get pickAName => 'पहले नाम चुनें';

  @override
  String addNamed(String name) {
    return '\"$name\" जोड़ें';
  }

  @override
  String amountUdhaar(String amount) {
    return '$amount · उधार';
  }

  @override
  String amountPayment(String amount) {
    return '$amount · भुगतान';
  }

  @override
  String amountPurchase(String amount) {
    return '$amount · खरीद';
  }

  @override
  String get purchaseSaved => 'खरीद सेव हुई';

  @override
  String get paymentReceived => 'भुगतान मिल गया!';

  @override
  String get paymentSaved => 'भुगतान सेव हुआ';

  @override
  String writtenInLedger(String amount, String name) {
    return '$amount $name के खाते में लिखा';
  }

  @override
  String partyPaidAmount(String name, String amount) {
    return '$name ने $amount दिए';
  }

  @override
  String youPaidAmount(String name, String amount) {
    return 'आपने $name को $amount दिए';
  }

  @override
  String get balanceLeft => 'बाकी बैलेंस';

  @override
  String get pleasePayBy => 'चुकाने की तारीख़';

  @override
  String get addedTo => 'जमा हुआ';

  @override
  String get takenFrom => 'यहाँ से दिया';

  @override
  String sendSlipTo(String name) {
    return '$name को व्हाट्सऐप पर पर्ची भेजें';
  }

  @override
  String get sendThankYouSlip => 'धन्यवाद पर्ची भेजें';

  @override
  String get addAnother => 'एक और';

  @override
  String get closesByItself =>
      '3 सेकंड में अपने आप बंद होगा · आगे बढ़ने के लिए कहीं भी दबाएँ';

  @override
  String amountSaved(String amount) {
    return '✓ $amount सेव';
  }

  @override
  String get entryRemoved => 'एंट्री हटा दी';

  @override
  String slipText(String shop, String what, String amount, String balance) {
    return '$shop: $what $amount। बैलेंस: $balance।';
  }

  @override
  String get creditCaps => 'उधार';

  @override
  String get paymentCaps => 'भुगतान';

  @override
  String get openingCaps => 'शुरुआती बैलेंस';

  @override
  String get items => 'सामान';

  @override
  String get date => 'तारीख़';

  @override
  String get dueBy => 'देय तारीख़';

  @override
  String get billPhoto => 'बिल की फ़ोटो';

  @override
  String get photoAttached => '1 फ़ोटो लगी है';

  @override
  String get account => 'खाता';

  @override
  String editedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बार बदला',
      one: 'एक बार बदला',
    );
    return '$_temp0';
  }

  @override
  String amountWas(String amount) {
    return 'रकम $amount थी';
  }

  @override
  String get history => 'हिस्ट्री';

  @override
  String get shareSlip => 'पर्ची भेजें';

  @override
  String get move => 'बदलें';

  @override
  String movedTo(String name) {
    return '$name में बदला';
  }

  @override
  String get editEntry => 'एंट्री बदलें';

  @override
  String get was => 'पहले';

  @override
  String partysBalance(String name) {
    return '$name का बैलेंस';
  }

  @override
  String sendUpdatedSlip(String name) {
    return '$name को नई पर्ची भेजें';
  }

  @override
  String get saveChanges => 'बदलाव सेव करें';

  @override
  String get changesSaved => 'बदलाव सेव हुए';

  @override
  String get deleteEntryTitle => 'यह एंट्री हटाएँ?';

  @override
  String balanceNowOf(String name) {
    return '$name का अभी का बैलेंस';
  }

  @override
  String get afterDelete => 'हटाने के बाद';

  @override
  String get goesToTrash =>
      'यह 30 दिन के लिए ट्रैश में जाएगी। कभी भी वापस ला सकते हैं।';

  @override
  String get pinNeededToDelete => 'हटाने के लिए PIN चाहिए (ऐप लॉक चालू है)।';

  @override
  String entryDeletedBalance(String name, String amount) {
    return 'एंट्री हटी · $name का बैलेंस अब $amount';
  }

  @override
  String get entryDeleted => 'एंट्री हटी';

  @override
  String get trash => 'ट्रैश';

  @override
  String get trashSub => '30 दिन रखा जाता है, फिर हमेशा के लिए हट जाता है';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन बाकी',
      one: '1 दिन बाकी',
      zero: 'आज हटेगा',
    );
    return '$_temp0';
  }

  @override
  String get restore => 'वापस लाएँ';

  @override
  String get entryRestored => 'एंट्री वापस आ गई';

  @override
  String get trashEmpty => 'ट्रैश खाली है';

  @override
  String get editHistory => 'बदलाव की हिस्ट्री';

  @override
  String get currentAmount => 'अभी की रकम';

  @override
  String changedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बार बदला · हर बदलाव रखा जाता है',
      one: 'एक बार बदला · हर बदलाव रखा जाता है',
      zero: 'कोई बदलाव नहीं · हर बदलाव रखा जाता है',
    );
    return '$_temp0';
  }

  @override
  String get logCaps => 'रिकॉर्ड';

  @override
  String get amountChanged => 'रकम बदली';

  @override
  String get noteChanged => 'नोट बदला';

  @override
  String get dateChanged => 'तारीख़ बदली';

  @override
  String get typeChanged => 'प्रकार बदला';

  @override
  String get dueChanged => 'देय तारीख़ बदली';

  @override
  String get partyChanged => 'दूसरे नाम में बदला';

  @override
  String get accountChanged => 'खाता बदला';

  @override
  String get photoAdded => 'बिल की फ़ोटो लगी';

  @override
  String get detailsChanged => 'विवरण बदला';

  @override
  String get movedToTrashLog => 'ट्रैश में गया';

  @override
  String get restoredLog => 'ट्रैश से वापस आया';

  @override
  String get entryCreated => 'एंट्री बनी';

  @override
  String get onThisPhone => 'इस फ़ोन पर';

  @override
  String editLogInStatement(String name) {
    return 'यह रिकॉर्ड $name के स्टेटमेंट PDF के आख़िर में भी छपता है।';
  }

  @override
  String restoreAmount(String amount) {
    return '$amount वापस लाएँ';
  }

  @override
  String get sourceQuick => 'क्विक एंट्री';

  @override
  String get sourceVoice => 'आवाज़ से एंट्री';

  @override
  String get sourceScan => 'स्कैन बिल';

  @override
  String get sourceManual => 'हाथ से लिखा';

  @override
  String get sourceImport => 'इम्पोर्ट';

  @override
  String get sourceList => 'सामान की सूची';

  @override
  String get bankAndWallets => 'बैंक और वॉलेट';

  @override
  String get whereMoneyIs => 'आपका पैसा अभी कहाँ है';

  @override
  String get totalMoney => 'कुल पैसा';

  @override
  String get cashBankWallets => 'नकद + बैंक + वॉलेट';

  @override
  String get todaysMoves => 'आज का लेन-देन';

  @override
  String get noMovesToday => 'आज कोई लेन-देन नहीं';

  @override
  String get addAccount => 'खाता जोड़ें';

  @override
  String get moveMoney => 'पैसा भेजें';

  @override
  String get cashBankWalletSub => 'नकद, बैंक या मोबाइल वॉलेट';

  @override
  String get typeCash => 'नकद';

  @override
  String get typeBank => 'बैंक';

  @override
  String get typeWallet => 'मोबाइल वॉलेट';

  @override
  String get typeOther => 'अन्य';

  @override
  String get wallet => 'वॉलेट';

  @override
  String get moreBanks => 'और बैंक';

  @override
  String get typeBankName => 'बैंक का नाम लिखें';

  @override
  String get accountName => 'खाते का नाम';

  @override
  String get last4 => 'आख़िरी 4 अंक';

  @override
  String get moneyInItNow => 'इसमें अभी कितना पैसा है';

  @override
  String asOf(String date) {
    return '$date तक';
  }

  @override
  String get showOnSlips => 'भुगतान के लिए पर्ची पर दिखाएँ';

  @override
  String slipPreview(String text) {
    return 'ग्राहक देखेंगे \"$text पर भुगतान करें\"';
  }

  @override
  String get openingNotIncome =>
      'शुरुआती बैलेंस आमदनी या मुनाफ़े में नहीं गिना जाता।';

  @override
  String get saveAccount => 'खाता सेव करें';

  @override
  String get currentAccount => 'चालू खाता';

  @override
  String get cashInGallaSub => 'आपके गल्ले में नकद';

  @override
  String get balance => 'बैलेंस';

  @override
  String get inThisMonth => 'इस महीने आया';

  @override
  String get outThisMonth => 'इस महीने गया';

  @override
  String get deposit => 'जमा';

  @override
  String get withdraw => 'निकालें';

  @override
  String get transfer => 'ट्रांसफ़र';

  @override
  String get thisMonthCaps => 'इस महीने';

  @override
  String get earlierCaps => 'पहले';

  @override
  String movedFromAccount(String name) {
    return '$name से आया';
  }

  @override
  String movedToAccount(String name) {
    return '$name में गया';
  }

  @override
  String partyPaid(String name) {
    return '$name ने दिए';
  }

  @override
  String paidParty(String name) {
    return '$name को दिए';
  }

  @override
  String get cashIn => 'नकद आया';

  @override
  String get cashOut => 'नकद गया';

  @override
  String get cashSale => 'नकद बिक्री';

  @override
  String get expense => 'ख़र्च';

  @override
  String feeAmount(String amount) {
    return 'फ़ीस $amount';
  }

  @override
  String get noAccountEntries => 'अभी कोई लेन-देन नहीं';

  @override
  String get moveMoneySub => 'नकद, बैंक और वॉलेट के बीच';

  @override
  String get cashToBank => 'नकद → बैंक';

  @override
  String get bankToCash => 'बैंक → नकद';

  @override
  String get bankToBank => 'बैंक → बैंक / वॉलेट';

  @override
  String get fromCaps => 'से';

  @override
  String get toCaps => 'में';

  @override
  String get bankFeeOptional => 'बैंक फ़ीस (वैकल्पिक)';

  @override
  String totalStays(String amount) {
    return 'कुल पैसा $amount ही रहेगा। पैसा भेजना आमदनी या ख़र्च नहीं है।';
  }

  @override
  String feeIsExpense(String amount) {
    return 'फ़ीस $amount दुकान के ख़र्च (बैंक चार्ज) में जाएगी। पैसा भेजना ख़ुद आमदनी या ख़र्च नहीं है।';
  }

  @override
  String moveAmount(String amount) {
    return '$amount भेजें';
  }

  @override
  String get chooseAccount => 'खाता चुनें';

  @override
  String get addBankFirst => 'पहले बैंक या वॉलेट जोड़ें';

  @override
  String get moneyMoved => 'पैसा भेज दिया';

  @override
  String get pickTwoAccounts => 'दो अलग खाते चुनें';

  @override
  String onlyHas(String name, String amount) {
    return '$name में सिर्फ़ $amount हैं';
  }

  @override
  String get dailyCash => 'रोज़ का नकद';

  @override
  String get shopExpenses => 'दुकान के ख़र्च';

  @override
  String get cashInHand => 'हाथ में नकद';

  @override
  String get cashAtDayEnd => 'दिन के अंत में नकद';

  @override
  String get inToday => 'आज आया';

  @override
  String get outToday => 'आज गया';

  @override
  String get inThatDay => 'आया';

  @override
  String get outThatDay => 'गया';

  @override
  String entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एंट्री',
      one: '1 एंट्री',
      zero: 'कोई एंट्री नहीं',
    );
    return '$_temp0';
  }

  @override
  String openingAmount(String amount) {
    return 'शुरुआत $amount';
  }

  @override
  String get noCashToday =>
      'इस दिन कोई नकद लेन-देन नहीं। बिक्री के बाद \"नकद आया\" दबाएँ।';

  @override
  String get cashInSaved => 'नकद आया सेव हुआ';

  @override
  String get cashOutSaved => 'नकद गया सेव हुआ';

  @override
  String get saleSaved => 'बिक्री सेव हुई';

  @override
  String get expenseSaved => 'ख़र्च सेव हुआ';

  @override
  String cashAmountIn(String amount, String account) {
    return '$amount $account में';
  }

  @override
  String cashAmountOut(String amount, String account) {
    return '$amount $account से';
  }

  @override
  String get whatFor => 'किस लिए? (वैकल्पिक)';

  @override
  String get cashSaleSub => 'बिक्री और मुनाफ़े में गिना जाएगा';

  @override
  String get cashInHint => 'जैसे मालिक ने पैसा डाला';

  @override
  String get cashOutHint => 'जैसे स्टाफ़ की चाय';

  @override
  String get cashInHandNow => 'अब हाथ में नकद';

  @override
  String get expensesComing => 'दुकान के ख़र्च अगले अपडेट में।';

  @override
  String get catRent => 'किराया';

  @override
  String get catElectricity => 'बिजली';

  @override
  String get catGas => 'गैस';

  @override
  String get catSalary => 'स्टाफ़ वेतन';

  @override
  String get catTransport => 'भाड़ा';

  @override
  String get catSupplies => 'दुकान का सामान';

  @override
  String get catTea => 'चाय और खाना';

  @override
  String get catBankCharges => 'बैंक चार्ज';

  @override
  String get catOther => 'अन्य';

  @override
  String get spentThisMonth => 'इस महीने ख़र्च';

  @override
  String spentIn(String month) {
    return '$month में ख़र्च';
  }

  @override
  String monthAmount(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String get category => 'श्रेणी';

  @override
  String get newCategory => 'नई श्रेणी';

  @override
  String get categoryNameHint => 'जैसे मरम्मत';

  @override
  String get billsComingUp => 'आने वाले बिल';

  @override
  String get noBills => 'कोई बिल नहीं। किराया, बिजली या इंटरनेट का बिल जोड़ें।';

  @override
  String get addBill => 'बिल जोड़ें';

  @override
  String get billName => 'बिल का नाम';

  @override
  String get billNameHint => 'जैसे बिजली का बिल';

  @override
  String get everyMonth => 'हर महीने';

  @override
  String get addExpense => 'ख़र्च जोड़ें';

  @override
  String get noExpensesMonth => 'इस महीने कोई ख़र्च नहीं';

  @override
  String get billSaved => 'बिल सेव हुआ';

  @override
  String billOverdue(String date) {
    return '$date को देय था';
  }

  @override
  String get removeBill => 'बिल हटाएँ';

  @override
  String get chooseCategory => 'श्रेणी चुनें';

  @override
  String get slipCreditEntry => 'उधार एंट्री';

  @override
  String get slipPaymentReceived => 'भुगतान मिला';

  @override
  String get slipPurchase => 'ख़रीद';

  @override
  String get slipPaymentMade => 'भुगतान किया';

  @override
  String get slipOpening => 'पुराना बैलेंस';

  @override
  String get previousBalance => 'पिछला बैलेंस';

  @override
  String get totalDueNow => 'अब कुल बकाया';

  @override
  String get balanceNow => 'अब बैलेंस';

  @override
  String get advanceNow => 'हमारे पास एडवांस';

  @override
  String get allSettled => 'हिसाब बराबर';

  @override
  String get scanToPay => 'भुगतान के लिए स्कैन करें';

  @override
  String payVia(String accounts) {
    return 'भुगतान: $accounts';
  }

  @override
  String entryNo(String no) {
    return 'एंट्री #$no';
  }

  @override
  String get shareThisEntry => 'यह एंट्री भेजें';

  @override
  String whatsappDirect(String name) {
    return '$name को सीधे WhatsApp';
  }

  @override
  String whatsappDirectSub(String name) {
    return '$name की चैट में यह पर्ची खुलेगी';
  }

  @override
  String get whatsappNoPhoneSub =>
      'सीधे चैट में भेजने के लिए मोबाइल नंबर जोड़ें';

  @override
  String get otherApps => 'दूसरे ऐप';

  @override
  String get saveImage => 'इमेज सेव करें';

  @override
  String get pdf => 'PDF';

  @override
  String get smsText => 'SMS संदेश';

  @override
  String get savedCopy => 'सेव हो गया';

  @override
  String get sendSlipOnWhatsapp => 'WhatsApp पर पर्ची भेजें';

  @override
  String get sentToOtherApps => 'WhatsApp नहीं मिला। भेजने के लिए ऐप चुनें।';

  @override
  String get statementPdf => 'स्टेटमेंट PDF';

  @override
  String get thisMonth => 'इस महीने';

  @override
  String get last3Months => 'पिछले 3 महीने';

  @override
  String get customRange => 'अपनी तारीखें';

  @override
  String get accountStatement => 'खाते का स्टेटमेंट';

  @override
  String get openingCol => 'शुरुआती';

  @override
  String get gaveGotCol => 'दिया / लिया';

  @override
  String get boughtPaidCol => 'ख़रीदा / चुकाया';

  @override
  String get dueNow => 'अब बकाया';

  @override
  String get youOweNow => 'आपको देने हैं';

  @override
  String get detailsCol => 'विवरण';

  @override
  String get gaveCol => 'दिया';

  @override
  String get gotCol => 'लिया';

  @override
  String get openingBalanceRow => 'शुरुआती बैलेंस';

  @override
  String payNoteDateVia(String amount, String date, String accounts) {
    return 'कृपया $amount $date तक $accounts से या दुकान पर चुकाएँ।';
  }

  @override
  String payNoteDate(String amount, String date) {
    return 'कृपया $amount $date तक चुकाएँ।';
  }

  @override
  String payNoteVia(String amount, String accounts) {
    return 'कृपया $amount $accounts से या दुकान पर चुकाएँ।';
  }

  @override
  String payNote(String amount) {
    return 'कृपया $amount जल्दी चुकाएँ।';
  }

  @override
  String pageOf(int page, int pages) {
    return 'पेज $page / $pages · Galla से बनाया';
  }

  @override
  String get includeBillPhotos => 'बिल की फ़ोटो जोड़ें';

  @override
  String get savePdf => 'PDF सेव करें';

  @override
  String get shareOtherApps => 'दूसरे ऐप पर भेजें';

  @override
  String whatsappName(String name) {
    return '$name को WhatsApp';
  }

  @override
  String get billPhotos => 'बिल की फ़ोटो';

  @override
  String get editLog => 'सेव करने के बाद बदलाव';

  @override
  String get noEntriesInRange => 'इन तारीखों में कोई एंट्री नहीं';

  @override
  String statementMessage(String shop, String period, String balance) {
    return '$shop: आपका स्टेटमेंट, $period। बैलेंस: $balance।';
  }

  @override
  String get stmtBoughtCol => 'ख़रीदा';

  @override
  String get stmtPaidCol => 'चुकाया';

  @override
  String get paymentReminder => 'भुगतान रिमाइंडर';

  @override
  String reminderTo(String name, String amount) {
    return '$name को · $amount बकाया';
  }

  @override
  String get messagePreview => 'संदेश की झलक';

  @override
  String reminderGreeting(String name) {
    return 'नमस्ते $name जी,';
  }

  @override
  String reminderBalanceDue(String shop, String amount, String date) {
    return '$shop पर आपका बकाया $amount है, $date तक देना है।';
  }

  @override
  String reminderBalance(String shop, String amount) {
    return '$shop पर आपका बकाया $amount है।';
  }

  @override
  String reminderPayVia(String accounts) {
    return '$accounts से या दुकान पर भुगतान करें।';
  }

  @override
  String get reminderPayShop => 'कृपया जल्दी दुकान पर भुगतान करें।';

  @override
  String get statementAttached => 'स्टेटमेंट साथ में है (PDF)।';

  @override
  String get sentWithGalla => 'Galla से भेजा गया';

  @override
  String get setDate => 'तारीख़ चुनें';

  @override
  String get remindMeToCollect => 'वसूली याद दिलाएँ';

  @override
  String get everySaturdayUntilPaid => 'भुगतान होने तक हर शनिवार';

  @override
  String get attachPdfStatement => 'PDF स्टेटमेंट जोड़ें';

  @override
  String get last30DaysEntries => 'पिछले 30 दिनों की एंट्री';

  @override
  String get sms => 'SMS';

  @override
  String get sendOnWhatsapp => 'WhatsApp पर भेजें';

  @override
  String get nothingDue => 'अभी कुछ बकाया नहीं';

  @override
  String get remindersTitle => 'रिमाइंडर';

  @override
  String phoneAlertAt(String time) {
    return 'रोज़ $time बजे फ़ोन अलर्ट';
  }

  @override
  String get phoneAlertOff => 'फ़ोन अलर्ट बंद हैं';

  @override
  String get reminderSettings => 'रिमाइंडर सेटिंग';

  @override
  String get filterCollect => 'वसूली';

  @override
  String get filterPay => 'भुगतान';

  @override
  String get filterBills => 'बिल';

  @override
  String get filterTodo => 'काम';

  @override
  String todaySection(String date) {
    return 'आज · $date';
  }

  @override
  String get thisWeek => 'इस हफ़्ते';

  @override
  String get laterSection => 'बाद में';

  @override
  String collectFrom(String name) {
    return '$name से वसूलें';
  }

  @override
  String payTo(String name) {
    return '$name को चुकाएँ';
  }

  @override
  String get promisedToday => 'आज का वादा';

  @override
  String promisedOn(String date) {
    return 'वादा $date';
  }

  @override
  String overdueSince(String date) {
    return 'देर · $date';
  }

  @override
  String get everyDay => 'हर दिन';

  @override
  String get everyWeek => 'हर हफ़्ते';

  @override
  String get markDone => 'हो गया';

  @override
  String get markedDone => 'पूरा हुआ';

  @override
  String get addReminder => 'रिमाइंडर जोड़ें';

  @override
  String get noReminders =>
      'अभी कोई रिमाइंडर नहीं। नया जोड़ें या ग्राहक पर वसूली की तारीख़ रखें।';

  @override
  String get reminderWho => 'कौन';

  @override
  String get chooseParty => 'चुनें';

  @override
  String get whatToDo => 'क्या करना है';

  @override
  String get whatToDoHint => 'जैसे कनोला तेल मँगाना';

  @override
  String get repeatLabel => 'दोहराएँ';

  @override
  String get noRepeat => 'एक बार';

  @override
  String get reminderSaved => 'रिमाइंडर जुड़ गया';

  @override
  String get dailyAlert => 'रोज़ फ़ोन अलर्ट';

  @override
  String get dailyAlertSub => 'उस दिन के बकाया का एक सारांश';

  @override
  String get alertTime => 'अलर्ट का समय';

  @override
  String filterAllCount(int count) {
    return 'सभी $count';
  }

  @override
  String get notifTodayTitle => 'आज के रिमाइंडर';

  @override
  String notifCollect(String amount, int count) {
    return '$count ग्राहकों से $amount वसूलें';
  }

  @override
  String notifPay(String amount, int count) {
    return '$count सप्लायर को $amount चुकाएँ';
  }

  @override
  String notifBills(int count) {
    return '$count बिल बकाया';
  }

  @override
  String notifTodos(int count) {
    return '$count काम';
  }

  @override
  String get notifChannel => 'रिमाइंडर';

  @override
  String get notifChannelDesc => 'वसूली, बिल और काम';

  @override
  String get reportPdfExcel => 'PDF / Excel';

  @override
  String get rangeWeek => 'इस हफ़्ते';

  @override
  String get rangeMonth => 'महीना';

  @override
  String get creditVsCollected => 'दिया गया उधार बनाम वसूली';

  @override
  String legendGave(String amount) {
    return 'दिया $amount';
  }

  @override
  String legendGot(String amount) {
    return 'लिया $amount';
  }

  @override
  String get duesByAge => 'बकाया की उम्र';

  @override
  String get age0to30 => '0–30 दिन';

  @override
  String get age31to60 => '31–60 दिन';

  @override
  String get age60plus => '60+ दिन';

  @override
  String get highestDues => 'सबसे ज़्यादा बकाया';

  @override
  String get noDues => 'अभी किसी पर बकाया नहीं';

  @override
  String get exportReport => 'रिपोर्ट भेजें';

  @override
  String get exportPdfSub => 'सारांश, बकाया की उम्र और सभी बकायादार';

  @override
  String get excel => 'Excel';

  @override
  String get exportExcelSub => 'एंट्री और बैलेंस, Excel या Sheets में खोलें';

  @override
  String get reportTitle => 'रिपोर्ट';

  @override
  String get everyoneWhoOwes => 'सभी बकायादार';

  @override
  String get sheetEntries => 'एंट्री';

  @override
  String get sheetBalances => 'बैलेंस';

  @override
  String get colType => 'प्रकार';

  @override
  String get colPhone => 'फ़ोन';

  @override
  String get colWho => 'ग्राहक / सप्लायर';

  @override
  String weekOf(String start, String end) {
    return '$start–$end';
  }

  @override
  String get profit => 'मुनाफ़ा';

  @override
  String profitSub(String month) {
    return '$month · बिक्री में से लागत और ख़र्च';
  }

  @override
  String get sales => 'बिक्री';

  @override
  String get cogs => 'बेचे गए माल की लागत';

  @override
  String get grossProfit => 'कुल मुनाफ़ा';

  @override
  String get netProfit => 'शुद्ध मुनाफ़ा';

  @override
  String get profitByWeek => 'हफ़्तेवार मुनाफ़ा';

  @override
  String weekN(int n) {
    return 'हफ़्ता $n';
  }

  @override
  String get mostProfitableItems => 'सबसे ज़्यादा मुनाफ़े वाला सामान';

  @override
  String soldEach(String qty, String amount) {
    return '$qty बिके · $amount प्रति';
  }

  @override
  String noItemCost(String amount) {
    return '$amount की बिक्री में सामान की लागत नहीं है, इसलिए मुनाफ़ा ज़्यादा दिख सकता है। असली मुनाफ़े के लिए ख़रीद क़ीमत वाला सामान जोड़ें।';
  }

  @override
  String get noProfitItems =>
      'ख़रीद क़ीमत वाला सामान बेचें ताकि पता चले कौन सा ज़्यादा कमाता है';

  @override
  String get previousMonth => 'पिछला महीना';

  @override
  String get nextMonth => 'अगला महीना';

  @override
  String get profitThisMonth => 'इस महीने का मुनाफ़ा';

  @override
  String get products => 'सामान';

  @override
  String get productsSub => 'किसी भी एंट्री में चुनें, टाइप नहीं करना';

  @override
  String productsLearnedSub(int count, int voice) {
    return '$count सामान · $voice आवाज़ से सीखे';
  }

  @override
  String get listBuildsItself => 'आपकी सूची ख़ुद बनती है';

  @override
  String get listBuildsItselfSub =>
      'आप जो भी नया सामान बोलें, उसकी इकाई और आख़िरी क़ीमत सेव हो जाती है। अगली बार बस कहें “दाल आधा किलो”।';

  @override
  String get searchProducts => 'सामान खोजें';

  @override
  String allCount(int count) {
    return 'सभी · $count';
  }

  @override
  String lowStockCount(int count) {
    return 'कम स्टॉक · $count';
  }

  @override
  String get productCol => 'सामान';

  @override
  String get sellPriceCol => 'बिक्री क़ीमत';

  @override
  String buyAt(String amount) {
    return 'ख़रीद $amount';
  }

  @override
  String soldTimes(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बार बिका',
      one: 'एक बार बिका',
    );
    return '$_temp0 · $when';
  }

  @override
  String addedByYou(String date) {
    return 'आपने जोड़ा · $date';
  }

  @override
  String get voiceTag => 'आवाज़';

  @override
  String get noPrice => 'क़ीमत नहीं';

  @override
  String perUnit(String amount, String unit) {
    return '$amount / $unit';
  }

  @override
  String stockLeft(String qty) {
    return '$qty बचे';
  }

  @override
  String get outOfStock => 'स्टॉक ख़त्म';

  @override
  String get noProducts =>
      'अभी कोई सामान नहीं। जो बेचते हैं जोड़ें, या बिल बनाते हुए ख़ुद भर जाएँगे।';

  @override
  String get noProductsMatch => 'कुछ नहीं मिला';

  @override
  String get addProduct => 'सामान जोड़ें';

  @override
  String get newProduct => 'नया सामान';

  @override
  String get editProduct => 'सामान बदलें';

  @override
  String get productName => 'सामान का नाम';

  @override
  String get productNameHint => 'जैसे चीनी 1 किलो';

  @override
  String get size => 'साइज़';

  @override
  String get sizeHint => 'जैसे 3 लीटर';

  @override
  String get sellPrice => 'बिक्री क़ीमत';

  @override
  String get buyPrice => 'ख़रीद क़ीमत';

  @override
  String sellPricePer(String unit) {
    return 'बिक्री क़ीमत / $unit';
  }

  @override
  String buyPricePer(String unit) {
    return 'ख़रीद क़ीमत / $unit';
  }

  @override
  String profitEach(String amount) {
    return 'मुनाफ़ा $amount प्रति';
  }

  @override
  String lossEach(String amount) {
    return 'नुक़सान $amount प्रति: ख़रीद क़ीमत बिक्री से ज़्यादा है';
  }

  @override
  String get unitLabel => 'किस हिसाब से बिकता है';

  @override
  String get stockNow => 'अभी स्टॉक';

  @override
  String get stockHint => 'गिनती नहीं';

  @override
  String get lowStockAt => 'कम स्टॉक की सीमा';

  @override
  String get barcode => 'बारकोड';

  @override
  String barcodeUsed(String name) {
    return '$name का यही बारकोड है';
  }

  @override
  String get expiry => 'एक्सपायरी';

  @override
  String get pickMonth => 'महीना चुनें';

  @override
  String get otherNames => 'दूसरे नाम';

  @override
  String get otherNamesSub => 'टाइप करने या बोलने पर गल्ला इन्हें पहचानता है';

  @override
  String get addName => 'नाम जोड़ें';

  @override
  String get mergeWith => 'मिला दें…';

  @override
  String get mergeWithSub =>
      'एक ही सामान दो बार सेव है? दूसरे को इसमें मिला दें।';

  @override
  String mergeTitle(String other, String keep) {
    return '$other को $keep में मिलाएँ?';
  }

  @override
  String mergeBody(String other, String keep) {
    return 'इसकी बिक्री, स्टॉक और नाम $keep में चले जाएँगे। “$other” इसका दूसरा नाम बन जाएगा।';
  }

  @override
  String get merge => 'मिलाएँ';

  @override
  String get merged => 'मिला दिया';

  @override
  String get deleteProduct => 'सामान हटाएँ';

  @override
  String deleteProductTitle(String name) {
    return '$name हटाएँ?';
  }

  @override
  String get deleteProductBody =>
      'यह सूची से हट जाएगा। पुराने बिलों में लाइनें रहेंगी।';

  @override
  String productDeleted(String name) {
    return '$name हटा दिया';
  }

  @override
  String get saveProduct => 'सामान सेव करें';

  @override
  String soldStats(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बार बिका',
      one: 'एक बार बिका',
    );
    return '$_temp0 · आख़िरी $when';
  }

  @override
  String get unitPiece => 'पीस';

  @override
  String get unitKg => 'किलो';

  @override
  String get unitG => 'ग्राम';

  @override
  String get unitLitre => 'लीटर';

  @override
  String get unitMl => 'मि.ली.';

  @override
  String get unitDozen => 'दर्जन';

  @override
  String get unitPack => 'पैकेट';

  @override
  String get unitBottle => 'बोतल';

  @override
  String get unitBag => 'बोरी';

  @override
  String get unitTin => 'डब्बा';

  @override
  String get unitBundle => 'गड्डी';

  @override
  String get unitMetre => 'मीटर';

  @override
  String get catOilGhee => 'तेल और घी';

  @override
  String get catFlourRice => 'आटा और चावल';

  @override
  String get catDaal => 'दालें';

  @override
  String get catSugarTea => 'चीनी और चाय';

  @override
  String get catSpices => 'मसाले';

  @override
  String get catSoap => 'साबुन और सर्फ़';

  @override
  String get catDrinks => 'पेय';

  @override
  String get catSnacks => 'नमकीन और बिस्किट';

  @override
  String get catDairy => 'दूध और अंडे';

  @override
  String get catTablets => 'गोलियाँ';

  @override
  String get catSyrups => 'सिरप';

  @override
  String get catInjections => 'इंजेक्शन';

  @override
  String get catBabyCare => 'बेबी केयर';

  @override
  String get catFirstAid => 'फ़र्स्ट एड';

  @override
  String get catPhones => 'फ़ोन';

  @override
  String get catChargers => 'चार्जर और केबल';

  @override
  String get catCovers => 'कवर';

  @override
  String get catLoad => 'कार्ड और रिचार्ज';

  @override
  String get catBread => 'ब्रेड';

  @override
  String get catCakes => 'केक और मिठाई';

  @override
  String get catMen => 'पुरुष';

  @override
  String get catWomen => 'महिला';

  @override
  String get catKids => 'बच्चे';

  @override
  String get catUnstitched => 'बिना सिला';

  @override
  String get catTools => 'औज़ार';

  @override
  String get catPaint => 'पेंट';

  @override
  String get catElectric => 'बिजली का सामान';

  @override
  String get catPlumbing => 'प्लंबिंग';

  @override
  String restock(String names) {
    return '$names फिर से मँगाएँ';
  }

  @override
  String lowOnStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सामान का स्टॉक कम',
      one: '1 सामान का स्टॉक कम',
    );
    return '$_temp0';
  }

  @override
  String andMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String get newBill => 'नया बिल';

  @override
  String get newBillSub => 'सामान चुनें, फिर उधार या नक़द बिक्री में सेव करें';

  @override
  String get walkIn => 'आम ग्राहक';

  @override
  String get pickCustomer => 'ग्राहक चुनें';

  @override
  String inThisBill(int count) {
    return 'इस बिल में · $count';
  }

  @override
  String get amountCol => 'रक़म';

  @override
  String eachPrice(String amount) {
    return '$amount प्रति';
  }

  @override
  String get total => 'कुल';

  @override
  String addToKhata(String amount) {
    return '$amount खाते में डालें';
  }

  @override
  String get paidNow => 'अभी चुकाया';

  @override
  String addItemNamed(String name) {
    return '$name जोड़ें';
  }

  @override
  String get less => 'कम';

  @override
  String onlyLeft(String qty) {
    return 'सिर्फ़ $qty बचे';
  }

  @override
  String get editLine => 'लाइन बदलें';

  @override
  String get quantity => 'मात्रा';

  @override
  String pricePer(String unit) {
    return 'क़ीमत / $unit';
  }

  @override
  String get removeLine => 'हटाएँ';

  @override
  String get noProductsYetBill =>
      'अभी कोई सामान नहीं। पहले जो बेचते हैं जोड़ें।';

  @override
  String get pickFromProducts => 'सामान से चुनें';

  @override
  String get moreQty => 'ज़्यादा';

  @override
  String get supplierBill => 'सप्लायर का बिल';

  @override
  String get customerBill => 'ग्राहक का बिल';

  @override
  String get flash => 'फ़्लैश';

  @override
  String get pickFromGallery => 'गैलरी से चुनें';

  @override
  String get takePhoto => 'फ़ोटो लें';

  @override
  String get typeInstead => 'टाइप करके डालें';

  @override
  String get fitBillHint => 'बिल को कोनों के अंदर रखें';

  @override
  String get cameraDenied => 'बिल स्कैन करने के लिए कैमरे की अनुमति दें';

  @override
  String get cameraMissing => 'कैमरा उपलब्ध नहीं। फ़ोटो चुनें या टाइप करें।';

  @override
  String get tryAgain => 'फिर कोशिश करें';

  @override
  String get photoNotRead => 'यह फ़ोटो नहीं खुली';

  @override
  String get removePhoto => 'फ़ोटो हटाएँ';

  @override
  String get zoom => 'बड़ा करें';

  @override
  String get handwrittenBill => 'हाथ से लिखा बिल';

  @override
  String get handBillSub => 'फ़ोटो सेव · बस कुल रक़म लिखें';

  @override
  String get handBillSubNoPhoto => 'बिल की कुल रक़म लिखें';

  @override
  String get cashSaleCaps => 'नक़द बिक्री';

  @override
  String get couldNotRead =>
      'लिखावट नहीं पढ़ी जा सकी। फ़ोटो इस एंट्री के साथ रहेगी।';

  @override
  String get pickSupplier => 'सप्लायर चुनें';

  @override
  String get billTotal => 'बिल की कुल रक़म';

  @override
  String get addItemsNow => 'अभी सामान जोड़ें';

  @override
  String get orLaterFromBills => 'या बाद में \"पूरे करने वाले बिल\" से';

  @override
  String boughtAmount(String amount) {
    return 'ख़रीदा $amount';
  }

  @override
  String creditAmount(String amount) {
    return 'उधार $amount';
  }

  @override
  String cashSaleAmount(String amount) {
    return 'नक़द बिक्री $amount';
  }

  @override
  String get paidForBill => 'बिल का भुगतान';

  @override
  String get billsToComplete => 'पूरे करने वाले बिल';

  @override
  String billsToCompleteCount(int count) {
    return 'पूरे करने वाले बिल · $count';
  }

  @override
  String get billsToCompleteSub =>
      'कुल रक़म + फ़ोटो के साथ सेव। फ़ुर्सत में सामान जोड़ें।';

  @override
  String get balancesAlreadyRight =>
      'बैलेंस पहले से सही हैं। सामान जोड़ने से बस जानकारी बढ़ती है।';

  @override
  String get addDetails => 'जानकारी जोड़ें';

  @override
  String get remindAt9 => 'बिल बाक़ी हों तो गल्ला रात 9 बजे याद दिलाता है';

  @override
  String get noBillsWaiting =>
      'कोई बिल बाक़ी नहीं। सिर्फ़ कुल रक़म और फ़ोटो वाले बिल यहाँ दिखते हैं।';

  @override
  String get addBillDetails => 'बिल की जानकारी';

  @override
  String itemsOfTotal(String items, String total) {
    return 'सामान $items, बिल कुल $total';
  }

  @override
  String amountLeft(String amount) {
    return '$amount बाक़ी';
  }

  @override
  String amountOver(String amount) {
    return '$amount ज़्यादा';
  }

  @override
  String get addItemSearch => 'सामान जोड़ें: खोजें या बारकोड स्कैन करें';

  @override
  String itemsCaps(int count) {
    return 'सामान · $count';
  }

  @override
  String get later => 'बाद में';

  @override
  String get saveDetails => 'जानकारी सेव करें';

  @override
  String get detailsSaved => 'बिल की जानकारी सेव';

  @override
  String notifBillsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिल सामान का इंतज़ार कर रहे हैं',
      one: '1 बिल सामान का इंतज़ार कर रहा है',
    );
    return '$_temp0';
  }

  @override
  String newProductNamed(String name) {
    return 'नया सामान: $name';
  }

  @override
  String billTotalStays(String amount) {
    return 'सामान मेल नहीं खाते? बिल की कुल रक़म $amount ही रहेगी।';
  }

  @override
  String get checkBillDetails => 'बिल की जानकारी जाँचें';

  @override
  String get readFromPhoto => 'फ़ोटो से पढ़ा · ठीक करने के लिए टैप करें';

  @override
  String get readingBill => 'बिल पढ़ा जा रहा है…';

  @override
  String get newSupplierWillSave => 'नया सप्लायर · आपकी सूची में सेव होगा';

  @override
  String get newCustomerWillSave => 'नया ग्राहक · आपकी सूची में सेव होगा';

  @override
  String invoiceNo(String no) {
    return 'इनवॉइस # $no';
  }

  @override
  String get netValueCaps => 'कुल क़ीमत';

  @override
  String qtyTimesRate(String qty, String rate) {
    return '$qty × $rate';
  }

  @override
  String get itemsMatch => 'सामान मेल खाते हैं';

  @override
  String itemsComeTo(String amount) {
    return 'सामान $amount बनते हैं';
  }

  @override
  String get handwrittenCheck => 'हाथ से लिखा, कृपया जाँचें';

  @override
  String addToNamesKhata(String name) {
    return '$name के खाते में डालें';
  }

  @override
  String get payByReminderSet => 'भुगतान की तारीख़ बिल से · रिमाइंडर लगा';

  @override
  String productsAddedRates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सामान रेट के साथ आपकी सूची में जुड़े',
      one: '1 सामान रेट के साथ आपकी सूची में जुड़ा',
    );
    return '$_temp0';
  }

  @override
  String skippedBuyer(String name) {
    return '\"Sale To: $name\" छोड़ा (आपकी अपनी दुकान)';
  }

  @override
  String get retake => 'फिर से लें';

  @override
  String saveAmount(String amount) {
    return '$amount सेव करें';
  }

  @override
  String get changeItem => 'सामान बदलें';

  @override
  String get itemName => 'सामान का नाम';

  @override
  String get labelAndBarcode => 'लेबल + बारकोड';

  @override
  String get fitLabelHint => 'लेबल को कोनों के अंदर रखें';

  @override
  String get pointAtBarcode => 'बारकोड की ओर कैमरा करें';

  @override
  String get barcodeFoundTakeLabel => 'बारकोड मिल गया · लेबल की फ़ोटो लें';

  @override
  String get noBarcodeFound => 'बारकोड नहीं मिला। पास से फिर कोशिश करें।';

  @override
  String get scanProduct => 'सामान स्कैन करें';

  @override
  String get scanBarcode => 'बारकोड स्कैन करें';

  @override
  String get filledFromLabel => 'लेबल से भरा · जाँचकर सेव करें';

  @override
  String barcodeSavedNote(String code) {
    return 'बारकोड $code सेव। अगली बार बिल में जोड़ने के लिए स्कैन करें।';
  }

  @override
  String get fromLabel => 'लेबल से';

  @override
  String get labelMrp => 'लेबल MRP';

  @override
  String get lastBill => 'पिछला बिल';

  @override
  String get checkTag => 'जाँचें';

  @override
  String buyPriceFromBill(String name, String no) {
    return 'ख़रीद क़ीमत $name के बिल #$no से मिली';
  }

  @override
  String buyPriceFromLastBill(String name) {
    return 'ख़रीद क़ीमत $name के पिछले बिल से मिली';
  }

  @override
  String expiryAlertNote(String month) {
    return '$month से 30 दिन पहले एक्सपायरी अलर्ट';
  }

  @override
  String checkExpiry(String names) {
    return 'एक्सपायरी देखें: $names';
  }

  @override
  String expiringSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सामान 30 दिन में एक्सपायर',
      one: '1 सामान 30 दिन में एक्सपायर',
    );
    return '$_temp0';
  }

  @override
  String get speakEntrySub => 'उर्दू, हिंदी या अंग्रेज़ी';

  @override
  String get listening => 'सुन रहा है…';

  @override
  String get tapMicToSpeak => 'माइक दबाकर बोलें';

  @override
  String get gallaUnderstood => 'गल्ला ने समझा';

  @override
  String noteAndDay(String note, String day) {
    return 'नोट: $note · $day';
  }

  @override
  String savingInEdit(int seconds) {
    return '$seconds सेकंड में सेव · बदलने के लिए Edit दबाएँ';
  }

  @override
  String get youCanAlsoSay => 'आप यह भी कह सकते हैं';

  @override
  String get voiceExampleGot => '“सना ने 5000 दिए” → आपको मिले';

  @override
  String get voiceExampleGave => '“हमज़ा 650 उधार” → आपने दिए';

  @override
  String get voiceExamplePaid =>
      '“उस्मान ट्रेडर्स को 3500 दिए” → सप्लायर को भुगतान';

  @override
  String get saveNow => 'अभी सेव करें';

  @override
  String get didntCatch => 'समझ नहीं आया। माइक दबाकर फिर बोलें।';

  @override
  String get whoIsIt => 'कौन है?';

  @override
  String get someoneElse => 'कोई और';

  @override
  String get sayTheAmount => 'रक़म सुनाई नहीं दी। फिर बोलें या Edit दबाएँ।';

  @override
  String get gaveOrGot => 'पैसे किस तरफ़ गए?';

  @override
  String get micDenied => 'बोलकर एंट्री के लिए माइक की अनुमति दें।';

  @override
  String get voiceOnlineNotice =>
      'आपकी आवाज़ को Google टेक्स्ट में बदलता है। इसे फ़ोन पर ही रखने के लिए ऑफ़लाइन आवाज़ डाउनलोड करें।';

  @override
  String get speak => 'बोलें';

  @override
  String get voiceBill => 'बोलकर बिल';

  @override
  String get voiceBillSub => 'हर चीज़ बोलें: नाम · मात्रा · दाम';

  @override
  String get voiceBillMoreSub => 'चीज़ें बोलें, गल्ला बिल लिख देगा';

  @override
  String billSoFar(int count) {
    return 'अब तक बिल · $count';
  }

  @override
  String get holdMicToSpeak => 'माइक दबाए रखें और बोलें';

  @override
  String get tapMicToStart => 'शुरू करने के लिए माइक दबाएँ';

  @override
  String get listeningLift => 'सुन रहा है… हो जाए तो उंगली हटा लें';

  @override
  String get listeningTapStop => 'सुन रहा है… रोकने के लिए दबाएँ';

  @override
  String get worksOfflineLangs =>
      'बिना इंटरनेट चलता है · उर्दू, हिंदी या अंग्रेज़ी';

  @override
  String get needsInternetLangs =>
      'इस फ़ोन पर इंटरनेट चाहिए · उर्दू, हिंदी या अंग्रेज़ी';

  @override
  String get voiceBillTip => 'माइक दबाए रखें और कहें: दाल आधा किलो 150';

  @override
  String get checkAndSave => 'देखें और सेव करें';

  @override
  String get discardThisBill => 'यह बिल हटा दें?';

  @override
  String get discardBillBody => 'बोली गई लाइनें हट जाएँगी।';

  @override
  String get keep => 'रखें';

  @override
  String voiceBillToday(String time) {
    return 'बोलकर बिल · आज $time';
  }

  @override
  String linesNeedPrice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लाइनों का दाम चाहिए। ठीक करने के लिए दबाएँ।',
      one: '1 लाइन का दाम चाहिए। ठीक करने के लिए दबाएँ।',
    );
    return '$_temp0';
  }

  @override
  String linesNeedCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लाइनें देखनी हैं। ठीक करने के लिए दबाएँ।',
      one: '1 लाइन देखनी है। ठीक करने के लिए दबाएँ।',
    );
    return '$_temp0';
  }

  @override
  String get priceNotHeard => 'दाम सुनाई नहीं दिया';

  @override
  String useAmount(String amount) {
    return '$amount लगाएँ';
  }

  @override
  String lastTimeAmount(String amount) {
    return 'पिछली बार $amount';
  }

  @override
  String get whichItem => 'कौन सी चीज़?';

  @override
  String get newItem => 'नई चीज़';

  @override
  String get newItemTag => 'नई';

  @override
  String get addByVoice => 'बोलकर जोड़ें';

  @override
  String get typeAnItem => 'चीज़ लिखें';

  @override
  String whenPriced(String names) {
    return '+ $names दाम लगने पर';
  }

  @override
  String get fixThisLine => 'यह लाइन ठीक करें';

  @override
  String heardText(String text) {
    return 'सुना: “$text”';
  }

  @override
  String priceIn(String symbol) {
    return 'दाम ($symbol)';
  }

  @override
  String lastSoldFor(String amount, String date) {
    return 'पिछली बार $amount में बिका · $date';
  }

  @override
  String lastPriceFor(String amount) {
    return 'पिछला दाम $amount';
  }

  @override
  String get saveLine => 'लाइन सेव करें';

  @override
  String get voiceSettings => 'आवाज़';

  @override
  String get voiceSettingsSub => 'भाषा, माइक का तरीका, दाम जाँच';

  @override
  String get voiceLanguage => 'भाषा';

  @override
  String get langAuto => 'अपने आप';

  @override
  String get langUrdu => 'उर्दू';

  @override
  String get langHindi => 'हिंदी';

  @override
  String get langEnglish => 'अंग्रेज़ी';

  @override
  String get micStyle => 'माइक का तरीका';

  @override
  String get holdToTalk => 'दबाकर बोलें';

  @override
  String get tapStartStop => 'शुरू के लिए दबाएँ / रोकने के लिए दबाएँ';

  @override
  String get offlineVoice => 'बिना इंटरनेट आवाज़';

  @override
  String get offlineVoiceSub =>
      'गल्ला फ़ोन की अपनी वॉइस टाइपिंग इस्तेमाल करता है। फ़ोन की आवाज़ सेटिंग में उर्दू या हिंदी ऑफ़लाइन जोड़ें।';

  @override
  String get priceCheckWarning => 'दाम जाँच चेतावनी';

  @override
  String get priceCheckSub => 'दाम पिछले से बहुत अलग हो तो पीला';

  @override
  String get sayAgain => 'फिर बोलें';

  @override
  String get myShopCaps => 'मेरी दुकान';

  @override
  String get appCaps => 'ऐप';

  @override
  String get helpCaps => 'मदद';

  @override
  String get businessProfile => 'व्यापार की जानकारी';

  @override
  String get addShopDetails => 'दुकान का नाम और फ़ोन लिखें';

  @override
  String get paymentQrOnSlips => 'पर्ची पर भुगतान QR';

  @override
  String qrOnEverySlip(String name) {
    return '$name · हर पर्ची और PDF पर';
  }

  @override
  String get qrOnSlipsOn => 'हर पर्ची और PDF पर';

  @override
  String get addQrHint => 'अपना UPI या बैंक QR लगाएँ';

  @override
  String productsCountLow(int count, int low) {
    return '$count चीज़ें · $low कम स्टॉक';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चीज़ें',
      zero: 'अभी कोई चीज़ नहीं',
    );
    return '$_temp0';
  }

  @override
  String get languageAndCurrency => 'भाषा और मुद्रा';

  @override
  String languageCurrencySub(String language, String currency) {
    return '$language · $currency';
  }

  @override
  String get pinAndFingerprint => 'PIN + फ़िंगरप्रिंट';

  @override
  String get backupTitle => 'बैकअप';

  @override
  String get backupSubOff => 'अपनी Google Drive पर कॉपी रखें';

  @override
  String get importFromContacts => 'कॉन्टैक्ट या Excel से लाएँ';

  @override
  String get soundsTitle => 'आवाज़ें';

  @override
  String get soundsSub => 'पैसे आने पर हल्की आवाज़';

  @override
  String get sendFeedback => 'सुझाव भेजें';

  @override
  String get sendFeedbackSub => 'बताएँ क्या ठीक करें या क्या जोड़ें';

  @override
  String get feedbackHint => 'हम क्या ठीक करें या क्या जोड़ें?';

  @override
  String get feedbackSend => 'भेजें';

  @override
  String get feedbackSubject => 'गल्ला के बारे में सुझाव';

  @override
  String get noEmailApp => 'ईमेल ऐप नहीं मिला';

  @override
  String get rateGalla => 'Play Store पर गल्ला को रेट करें';

  @override
  String get shareGalla => 'किसी दुकानदार को गल्ला भेजें';

  @override
  String get shareGallaSub => 'WhatsApp पर ऐप का लिंक भेजें';

  @override
  String shareGallaText(String link) {
    return 'मैं अपनी दुकान का खाता गल्ला पर रखता हूँ। मुफ़्त, बिना इंटरनेट चलता है: $link';
  }

  @override
  String get toolsCaps => 'और टूल';

  @override
  String get deleteAllData => 'सारा डेटा मिटाएँ';

  @override
  String get deleteAllDataSub => 'इस फ़ोन से हर खाता, बिल और फ़ोटो हटा देता है';

  @override
  String get deleteAllTitle => 'सब कुछ मिटा दें?';

  @override
  String get deleteAllBody =>
      'इस फ़ोन पर सारे ग्राहक, सप्लायर, एंट्री, बिल, चीज़ें और फ़ोटो हट जाएँगे। यह वापस नहीं हो सकता।';

  @override
  String get typeDeleteToConfirm => 'पुष्टि के लिए DELETE लिखें';

  @override
  String get deleteEverything => 'सब मिटा दें';

  @override
  String get address => 'पता (वैकल्पिक)';

  @override
  String get printedOnSlipsShort => 'पर्ची और PDF पर दिखता है';

  @override
  String get pickQrImage => 'QR फ़ोटो चुनें';

  @override
  String get changeQr => 'बदलें';

  @override
  String get removeQr => 'हटाएँ';

  @override
  String get qrLabel => 'QR पर नाम (जैसे PhonePe)';

  @override
  String get qrSaved => 'QR सेव हो गया। यह हर पर्ची पर दिखेगा।';

  @override
  String get saved => 'सेव हो गया';

  @override
  String get comingNext => 'जल्द आ रहा है';

  @override
  String get enterYourPin => 'अपना 4 अंकों का PIN डालें';

  @override
  String get wrongPin => 'गलत PIN। फिर कोशिश करें।';

  @override
  String pinPaused(String time) {
    return 'बहुत ज़्यादा कोशिशें। $time बाद फिर कोशिश करें';
  }

  @override
  String get forgotPinGoogle => 'PIN भूल गए? Google खाते से रीसेट करें';

  @override
  String get forgotPinPhone => 'PIN भूल गए? फ़ोन का स्क्रीन लॉक इस्तेमाल करें';

  @override
  String get unlockReason => 'गल्ला खोलें';

  @override
  String get resetPinReason => 'PIN रीसेट करने के लिए पुष्टि करें कि यह आप हैं';

  @override
  String get lockTurnedOff =>
      'ऐप लॉक बंद हो गया। More → App lock में नया PIN लगाएँ।';

  @override
  String get setPinTitle => '4 अंकों का PIN बनाएँ';

  @override
  String get setPinSub => 'गल्ला खोलते समय यह डालना होगा';

  @override
  String get confirmPinTitle => 'PIN फिर से डालें';

  @override
  String get pinsDontMatch => 'PIN मेल नहीं खाते। फिर से शुरू करें।';

  @override
  String get appLockOnToast => 'ऐप लॉक चालू है';

  @override
  String get unlockWithFingerprint => 'फ़िंगरप्रिंट से खोलें';

  @override
  String get noFingerprintOnPhone => 'इस फ़ोन पर फ़िंगरप्रिंट सेट नहीं है';

  @override
  String get fingerprintReason => 'अपना फ़िंगरप्रिंट पुष्टि करें';

  @override
  String get lockAfterTitle => 'कब लॉक हो';

  @override
  String get lockRightAway => 'तुरंत';

  @override
  String lockAfterSeconds(int count) {
    return '$count सेकंड बाद';
  }

  @override
  String lockAfterMinutes(int count) {
    return '$count मिनट बाद';
  }

  @override
  String get changePin => 'PIN बदलें';

  @override
  String get enterCurrentPin => 'मौजूदा PIN डालें';

  @override
  String get enterPinToContinue => 'आगे बढ़ने के लिए PIN डालें';

  @override
  String get appLockAbout =>
      'गल्ला खुलते समय और कुछ मिटाने से पहले PIN माँगता है।';

  @override
  String get appLockOff => 'बंद';

  @override
  String get backupRestoreTitle => 'बैकअप और रीस्टोर';

  @override
  String get backupRestoreSub => 'फ़ोन खो जाए तब भी आपका खाता सुरक्षित है';

  @override
  String backedUpAt(String when) {
    return 'बैकअप हुआ $when';
  }

  @override
  String get notBackedUpYet => 'अभी बैकअप नहीं हुआ';

  @override
  String noBackupForDays(int count) {
    return '$count दिन से बैकअप नहीं';
  }

  @override
  String googleDriveAccount(String email) {
    return 'Google Drive · $email';
  }

  @override
  String get backUpNow => 'अभी बैकअप करें';

  @override
  String get backingUp => 'बैकअप हो रहा है…';

  @override
  String get backupDone => 'Google Drive पर बैकअप हो गया';

  @override
  String get backupFailed =>
      'बैकअप पूरा नहीं हुआ। इंटरनेट देखकर फिर कोशिश करें।';

  @override
  String get backupNotSetUp =>
      'गल्ला के इस वर्ज़न में Google Drive बैकअप सेट नहीं है। आपका खाता इसी फ़ोन पर है।';

  @override
  String get connectFailed => 'Google से जुड़ नहीं सके। फिर कोशिश करें।';

  @override
  String get settingsCaps => 'सेटिंग्स';

  @override
  String get autoBackupNightly => 'हर रात अपने-आप बैकअप';

  @override
  String get autoBackupNightlySub => 'रात 9 बजे, Wi-Fi या मोबाइल डेटा पर';

  @override
  String get warnNoBackup => '3 दिन बैकअप न हो तो बताएँ';

  @override
  String get recentBackupsCaps => 'हाल के बैकअप';

  @override
  String backupEntriesSize(String entries, String size) {
    return '$entries एंट्री · $size';
  }

  @override
  String get backupsLoadFailed => 'बैकअप लोड नहीं हुए। इंटरनेट देखें।';

  @override
  String get noBackupsYet => 'इस Google खाते में अभी कोई बैकअप नहीं';

  @override
  String get restoreFromBackup => 'बैकअप से वापस लाएँ';

  @override
  String get chooseBackup => 'बैकअप चुनें';

  @override
  String get restoreConfirmTitle => 'यह बैकअप वापस लाएँ?';

  @override
  String restoreConfirmBody(String when) {
    return 'इस फ़ोन का खाता $when वाले बैकअप से बदल जाएगा।';
  }

  @override
  String get restoreAction => 'वापस लाएँ';

  @override
  String get restoreDownloading => 'बैकअप डाउनलोड हो रहा है…';

  @override
  String get restoreChecking => 'बैकअप जाँच रहे हैं…';

  @override
  String get restoreRestoring => 'आपका खाता वापस आ रहा है…';

  @override
  String get restoreDone => 'बैकअप वापस आ गया';

  @override
  String get restoreFailedTitle => 'वापस नहीं आ सका';

  @override
  String get restoreFailedSafe => 'इस फ़ोन पर कुछ नहीं बदला।';

  @override
  String get restoreFailedNetwork =>
      'बैकअप डाउनलोड नहीं हो सका। इंटरनेट देखकर फिर कोशिश करें।';

  @override
  String get restoreFailedDamaged => 'यह बैकअप खराब है।';

  @override
  String get restoreFailedNewer =>
      'यह बैकअप गल्ला के नए वर्ज़न का है। पहले Play Store से गल्ला अपडेट करें।';

  @override
  String get disconnectGoogle => 'Google खाता हटाएँ';

  @override
  String lastBackupAt(String when) {
    return 'पिछला: $when';
  }

  @override
  String dayAtTime(String day, String time) {
    return '$day, $time';
  }

  @override
  String get backupToKeepSafe => 'खाता सुरक्षित रखने के लिए अभी बैकअप करें';

  @override
  String get deleteAllDriveToo => 'आपके Google Drive बैकअप भी मिट जाएँगे।';

  @override
  String connectedAs(String email) {
    return 'जुड़ गया · $email';
  }

  @override
  String get wrongGoogleAccount =>
      'यह वह Google खाता नहीं जो बैकअप के लिए इस्तेमाल हुआ।';

  @override
  String get backupIncludePhotos => 'बिल की फ़ोटो भी';

  @override
  String get backupIncludePhotosSub => 'Drive में ज़्यादा जगह लेता है';

  @override
  String get importTitle => 'ग्राहक इम्पोर्ट करें';

  @override
  String get importFromContactsTitle => 'अपने कॉन्टैक्ट से';

  @override
  String get importFromContactsSub =>
      'एक-एक करके चुनें। गल्ला आपकी पूरी कॉन्टैक्ट सूची नहीं पढ़ता।';

  @override
  String get pickAContact => 'कॉन्टैक्ट चुनें';

  @override
  String get importFromFileTitle => 'Excel या CSV से';

  @override
  String get importFromFileSub =>
      'कॉलम: नाम, फ़ोन, बकाया, प्रकार (ग्राहक या सप्लायर)। बकाया यानी आज कितना बाकी है; एडवांस के लिए − लगाएँ।';

  @override
  String get chooseFile => 'फ़ाइल चुनें';

  @override
  String get importAddAs => 'इस रूप में जोड़ें';

  @override
  String importToAdd(int count) {
    return 'जुड़ेंगे · $count';
  }

  @override
  String get importAlreadyIn => 'पहले से गल्ला में है';

  @override
  String importAddCount(int count) {
    return '$count जोड़ें';
  }

  @override
  String importDone(int count) {
    return '$count आपके खाते में जुड़े';
  }

  @override
  String importSkippedRows(int count) {
    return 'बिना नाम की $count पंक्तियाँ छोड़ दी गईं';
  }

  @override
  String get importBadFile =>
      'यह फ़ाइल पढ़ी नहीं जा सकी। इसे .xlsx या .csv में सेव करके फिर कोशिश करें।';

  @override
  String get importNothing => 'इस फ़ाइल में कोई ग्राहक नहीं मिला';

  @override
  String advanceAmount(String amount) {
    return 'एडवांस $amount';
  }

  @override
  String get removeRow => 'हटाएँ';
}
