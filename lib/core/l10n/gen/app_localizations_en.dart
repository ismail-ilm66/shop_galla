// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Shop Galla';

  @override
  String get splashTagline => 'Shop ledger & credit book';

  @override
  String get ledgerTab => 'Ledger';

  @override
  String get cashBookTab => 'Cash book';

  @override
  String get reportsTab => 'Reports';

  @override
  String get moreTab => 'More';

  @override
  String get credit => 'Credit';

  @override
  String get creditSaved => 'Credit saved';

  @override
  String get creditLimit => 'Credit limit';

  @override
  String get overCreditLimit => 'Over credit limit';

  @override
  String get onCreditButton => 'On credit';

  @override
  String addToLedger(String name) {
    return 'Add to $name\'s account';
  }

  @override
  String ledgerClear(String name) {
    return '$name\'s account is clear!';
  }

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get discardEntryTitle => 'Discard this entry?';

  @override
  String get discardEntryBody => 'The amount you typed will be lost.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get done => 'Done';

  @override
  String get undo => 'Undo';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get change => 'Change';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get customer => 'Customer';

  @override
  String get supplier => 'Supplier';

  @override
  String get customers => 'Customers';

  @override
  String get suppliers => 'Suppliers';

  @override
  String get customerLabel => 'CUSTOMER';

  @override
  String get supplierLabel => 'SUPPLIER';

  @override
  String get youGave => 'You gave';

  @override
  String get youGot => 'You got';

  @override
  String get boughtGoods => 'Bought goods';

  @override
  String get paid => 'Paid';

  @override
  String get madeWithGalla => 'Made with Galla';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get welcomeHeadline => 'Your shop\'s ledger,\nsafe in your pocket';

  @override
  String get welcomeFeature1 => '3-tap credit entry';

  @override
  String get welcomeFeature1Sub => 'Or just speak it';

  @override
  String get welcomeFeature2 => 'WhatsApp reminders and slips';

  @override
  String get welcomeFeature2Sub => 'Get paid faster';

  @override
  String get welcomeFeature3 => 'Works without internet';

  @override
  String get welcomeFeature3Sub => 'No signup, no OTP';

  @override
  String get getStarted => 'Get started';

  @override
  String get haveBackupRestore => 'I have a backup · Restore';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get changeLaterInSettings => 'You can change it later in Settings';

  @override
  String get countryFoundFromPhone => 'Country · found from your phone';

  @override
  String get country => 'Country';

  @override
  String get currency => 'Currency';

  @override
  String get currencyFromCountry => 'Set from your country · you can change it';

  @override
  String get more => 'More';

  @override
  String get searchCountry => 'Search country';

  @override
  String get aboutYourShop => 'About your shop';

  @override
  String get printedOnSlips => 'Printed on your slips and PDFs';

  @override
  String get shopName => 'Shop name';

  @override
  String get shopPhoneOptional => 'Shop phone (optional)';

  @override
  String get whatDoYouSell => 'What do you sell?';

  @override
  String get shopTypeHint =>
      'We\'ll add ready-made product categories for your shop type';

  @override
  String get shopTypeGeneral => 'General';

  @override
  String get shopTypeWholesale => 'Wholesale';

  @override
  String get shopTypeMedical => 'Medical';

  @override
  String get shopTypeMobile => 'Mobile shop';

  @override
  String get shopTypeBakery => 'Bakery';

  @override
  String get shopTypeClothes => 'Clothes';

  @override
  String get shopTypeHardware => 'Hardware';

  @override
  String get shopTypeOther => 'Other';

  @override
  String get defaultShopName => 'My shop';

  @override
  String get keepLedgerSafe => 'Keep your ledger safe';

  @override
  String get bothOptional => 'Both are optional. You can turn them on later.';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockSub => 'PIN or fingerprint to open Galla';

  @override
  String get pinSet => 'PIN set';

  @override
  String get driveBackup => 'Google Drive backup';

  @override
  String get driveBackupSub => 'If your phone is lost, your ledger isn\'t';

  @override
  String get connectGoogle => 'Connect Google account';

  @override
  String get backupOwnDrive =>
      'Backup goes to your own Drive. Galla never sees it.';

  @override
  String get connected => 'Connected';

  @override
  String get addFirstCustomer => 'Add your first customer';

  @override
  String get addFirstCustomerSub =>
      'The person who buys on credit from you most often';

  @override
  String get pickFromContacts => 'Pick from phone contacts';

  @override
  String get fastestWay => 'Fastest way to start';

  @override
  String get typeAName => 'Type a name';

  @override
  String get nameAndNumber => 'Name and number';

  @override
  String get importFromExcel => 'Import from Excel or another ledger app';

  @override
  String get bringOldRecord => 'Bring your old record';

  @override
  String get scanPaperPage => 'Scan a page of your paper ledger';

  @override
  String get suppliersToo =>
      'Suppliers too? Add them from the Suppliers tab on Home.';

  @override
  String get doItLater => 'I\'ll do it later';

  @override
  String get name => 'Name';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get optional => 'optional';

  @override
  String get add => 'Add';

  @override
  String get myBusiness => 'My business';

  @override
  String get addBusiness => 'Add another business';

  @override
  String remindersToday(int count) {
    return 'Reminders, $count today';
  }

  @override
  String get youWillGet => 'You\'ll get';

  @override
  String get youWillGive => 'You\'ll give';

  @override
  String fromCustomers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'from $count customers',
      one: 'from 1 customer',
    );
    return '$_temp0';
  }

  @override
  String toSuppliers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'to $count suppliers',
      one: 'to 1 supplier',
    );
    return '$_temp0';
  }

  @override
  String overdue30(String amount) {
    return '$amount overdue for 30+ days';
  }

  @override
  String customersCount(int count) {
    return 'Customers · $count';
  }

  @override
  String suppliersCount(int count) {
    return 'Suppliers · $count';
  }

  @override
  String get searchCustomer => 'Search customer or phone';

  @override
  String get searchSupplier => 'Search supplier or phone';

  @override
  String get filterAndSort => 'Filter and sort';

  @override
  String get sortRecent => 'Most recent';

  @override
  String get sortHighest => 'Highest amount';

  @override
  String get sortName => 'Name A–Z';

  @override
  String get sortOldestDue => 'Oldest due date';

  @override
  String get filterAll => 'All';

  @override
  String get filterAdvance => 'Advance';

  @override
  String get filterSettled => 'Clear';

  @override
  String get sortBy => 'Sort by';

  @override
  String get show => 'Show';

  @override
  String get due => 'Due';

  @override
  String get toPay => 'To pay';

  @override
  String get advance => 'Advance';

  @override
  String get settled => 'Clear';

  @override
  String lastGave(String amount) {
    return 'Gave $amount';
  }

  @override
  String lastGot(String amount) {
    return 'Got $amount';
  }

  @override
  String lastBought(String amount) {
    return 'Bought $amount';
  }

  @override
  String lastPaid(String amount) {
    return 'Paid $amount';
  }

  @override
  String get openingBalance => 'Opening balance';

  @override
  String get noEntriesYet => 'No entries yet';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get quickEntry => 'Quick entry';

  @override
  String get speakAnEntry => 'Speak an entry';

  @override
  String get addCustomer => 'Add customer';

  @override
  String get addSupplier => 'Add supplier';

  @override
  String get noCustomersYet => 'No customers yet';

  @override
  String get noSuppliersYet => 'No suppliers yet';

  @override
  String get noMatches => 'Nothing matches your search';

  @override
  String get addFirstPartyHint => 'Tap + to add one, or use Quick entry.';

  @override
  String partyAdded(String name) {
    return '$name is added';
  }

  @override
  String get homeTipBody =>
      'Now write the first credit entry. It takes 3 taps.';

  @override
  String get homeTipSteps =>
      'Tap Quick entry → type the amount → tap the name → tap You gave';

  @override
  String get homeTipNoParty => 'Your ledger is ready';

  @override
  String get gotIt => 'Got it';

  @override
  String get editCustomer => 'Edit customer';

  @override
  String get editSupplier => 'Edit supplier';

  @override
  String get nameFillsItself => 'Name and number fill in by themselves';

  @override
  String get oldBalanceOptional => 'Old balance (optional)';

  @override
  String get theyOweYou => 'They owe you';

  @override
  String get youOweThem => 'You owe them';

  @override
  String get none => 'None';

  @override
  String get other => 'Other';

  @override
  String get limitWarnHint => 'Galla warns you before giving more than this';

  @override
  String get tag => 'Tag';

  @override
  String get tagRegular => 'Regular';

  @override
  String get tagGoodPayer => 'Good payer';

  @override
  String get tagLatePayer => 'Late payer';

  @override
  String get saveCustomer => 'Save customer';

  @override
  String get saveSupplier => 'Save supplier';

  @override
  String get enterName => 'Enter a name';

  @override
  String get amount => 'Amount';

  @override
  String get contactNoNumber => 'This contact has no phone number';

  @override
  String nameAlreadyExists(String name) {
    return '$name is already in your list';
  }

  @override
  String get addAnyway => 'Add anyway';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesBody => 'What you typed will be lost.';

  @override
  String partyWillGiveYou(String name) {
    return '$name will give you';
  }

  @override
  String youWillGiveParty(String name) {
    return 'You\'ll give $name';
  }

  @override
  String advanceFromParty(String name) {
    return 'Advance from $name';
  }

  @override
  String advancePaidToParty(String name) {
    return 'Advance paid to $name';
  }

  @override
  String collectBy(String date) {
    return 'Collect by $date';
  }

  @override
  String payBy(String date) {
    return 'Pay by $date';
  }

  @override
  String get setCollectDate => 'Set a collect-by date';

  @override
  String get setPayDate => 'Set a pay-by date';

  @override
  String get remind => 'Remind';

  @override
  String get statement => 'Statement';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get call => 'Call';

  @override
  String get payLater => 'Pay later';

  @override
  String get scanBill => 'Scan bill';

  @override
  String get entriesCol => 'ENTRIES';

  @override
  String get youGaveCol => 'YOU GAVE';

  @override
  String get youGotCol => 'YOU GOT';

  @override
  String get boughtCol => 'BOUGHT';

  @override
  String get paidCol => 'PAID';

  @override
  String balanceShort(String amount) {
    return 'Bal. $amount';
  }

  @override
  String paymentVia(String account) {
    return 'Payment · $account';
  }

  @override
  String paidVia(String account) {
    return 'Paid · $account';
  }

  @override
  String get payment => 'Payment';

  @override
  String get billTag => 'Bill';

  @override
  String get detailsPending => 'Details pending';

  @override
  String get moreOptions => 'More options';

  @override
  String deletePartyTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deletePartyBody =>
      'They leave your list. Their entries stay in your reports and history.';

  @override
  String get noPhoneNumber => 'No phone number saved';

  @override
  String get addPhone => 'Add number';

  @override
  String get noEntriesHint =>
      'Tap You gave or You got below to write the first entry.';

  @override
  String get removeDate => 'Remove date';

  @override
  String get whatsappNotInstalled => 'WhatsApp is not installed';

  @override
  String get boughtMaal => 'Bought goods';

  @override
  String get boughtThisMonth => 'Bought this month';

  @override
  String get gaveThisMonth => 'Given this month';

  @override
  String get showOlder => 'Show older entries';

  @override
  String youGaveTo(String name) {
    return 'You gave to $name';
  }

  @override
  String youGotFrom(String name) {
    return 'You got from $name';
  }

  @override
  String boughtFrom(String name) {
    return 'Bought from $name';
  }

  @override
  String paidTo(String name) {
    return 'Paid to $name';
  }

  @override
  String get addsToTheirDue => 'Adds to what they owe you';

  @override
  String get lowersTheirDue => 'Lowers what they owe you';

  @override
  String get addsToYourDue => 'Adds to what you owe';

  @override
  String get lowersYourDue => 'Lowers what you owe';

  @override
  String newBalanceDue(String amount) {
    return 'New balance: $amount due';
  }

  @override
  String newBalanceToPay(String amount) {
    return 'New balance: $amount to pay';
  }

  @override
  String newBalanceAdvance(String amount) {
    return 'New balance: $amount advance';
  }

  @override
  String get newBalanceSettled => 'New balance: settled';

  @override
  String get itemsOrNote => 'Items or note';

  @override
  String todayWithDate(String date) {
    return 'Today, $date';
  }

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String get dueDate => 'Due date';

  @override
  String viaAccount(String account) {
    return 'Via $account';
  }

  @override
  String get paidViaTitle => 'Paid via';

  @override
  String get saveEntry => 'Save entry';

  @override
  String get entrySaved => 'Entry saved';

  @override
  String get enterAmount => 'Enter an amount';

  @override
  String get alreadyDue => 'Already due';

  @override
  String get thisEntry => 'This entry';

  @override
  String get newBalance => 'New balance';

  @override
  String get theirLimit => 'Their limit';

  @override
  String get giveAnyway => 'Give anyway';

  @override
  String get askToPayFirst => 'Ask to pay first';

  @override
  String giveOnlyUpTo(String amount) {
    return 'Give only $amount (up to limit)';
  }

  @override
  String lastPaymentDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last payment $days days ago.',
      one: 'Last payment yesterday.',
      zero: 'Last payment today.',
    );
    return '$_temp0';
  }

  @override
  String get noPaymentYet => 'No payment from them yet.';

  @override
  String reminderMessage(String name, String shop, String amount) {
    return 'Hello $name, your balance at $shop is $amount. Please pay when you can. Thank you.';
  }

  @override
  String get quickEntryHint => 'Amount → who → Gave or Got';

  @override
  String toName(String name) {
    return 'to $name';
  }

  @override
  String get recentCustomers => 'RECENT CUSTOMERS';

  @override
  String get recentSuppliers => 'RECENT SUPPLIERS';

  @override
  String get newParty => 'New';

  @override
  String get findOrAdd => 'Find or add';

  @override
  String get note => 'Note';

  @override
  String get pickAName => 'Tap a name first';

  @override
  String addNamed(String name) {
    return 'Add \"$name\"';
  }

  @override
  String amountUdhaar(String amount) {
    return '$amount · credit';
  }

  @override
  String amountPayment(String amount) {
    return '$amount · payment';
  }

  @override
  String amountPurchase(String amount) {
    return '$amount · purchase';
  }

  @override
  String get purchaseSaved => 'Purchase saved';

  @override
  String get paymentReceived => 'Payment received!';

  @override
  String get paymentSaved => 'Payment saved';

  @override
  String writtenInLedger(String amount, String name) {
    return '$amount written in $name\'s ledger';
  }

  @override
  String partyPaidAmount(String name, String amount) {
    return '$name paid $amount';
  }

  @override
  String youPaidAmount(String name, String amount) {
    return 'You paid $amount to $name';
  }

  @override
  String get balanceLeft => 'Balance left';

  @override
  String get pleasePayBy => 'Please pay by';

  @override
  String get addedTo => 'Added to';

  @override
  String get takenFrom => 'Paid from';

  @override
  String sendSlipTo(String name) {
    return 'Send slip to $name on WhatsApp';
  }

  @override
  String get sendThankYouSlip => 'Send thank-you slip';

  @override
  String get addAnother => 'Add another';

  @override
  String get closesByItself =>
      'Closes by itself in 3 s · tap anywhere to continue';

  @override
  String amountSaved(String amount) {
    return '✓ $amount saved';
  }

  @override
  String get entryRemoved => 'Entry removed';

  @override
  String slipText(String shop, String what, String amount, String balance) {
    return '$shop: $what $amount. Balance: $balance.';
  }

  @override
  String get creditCaps => 'CREDIT';

  @override
  String get paymentCaps => 'PAYMENT';

  @override
  String get openingCaps => 'OPENING BALANCE';

  @override
  String get items => 'Items';

  @override
  String get date => 'Date';

  @override
  String get dueBy => 'Due by';

  @override
  String get billPhoto => 'Bill photo';

  @override
  String get photoAttached => '1 photo attached';

  @override
  String get account => 'Account';

  @override
  String editedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Edited $count times',
      one: 'Edited once',
    );
    return '$_temp0';
  }

  @override
  String amountWas(String amount) {
    return 'amount was $amount';
  }

  @override
  String get history => 'History';

  @override
  String get shareSlip => 'Share slip';

  @override
  String get move => 'Move';

  @override
  String movedTo(String name) {
    return 'Moved to $name';
  }

  @override
  String get editEntry => 'Edit entry';

  @override
  String get was => 'was';

  @override
  String partysBalance(String name) {
    return '$name\'s balance';
  }

  @override
  String sendUpdatedSlip(String name) {
    return 'Send updated slip to $name';
  }

  @override
  String get saveChanges => 'Save changes';

  @override
  String get changesSaved => 'Changes saved';

  @override
  String get deleteEntryTitle => 'Delete this entry?';

  @override
  String balanceNowOf(String name) {
    return '$name\'s balance now';
  }

  @override
  String get afterDelete => 'After delete';

  @override
  String get goesToTrash => 'It goes to Trash for 30 days. Undo any time.';

  @override
  String get pinNeededToDelete =>
      'Your PIN is needed to delete (App lock is on).';

  @override
  String entryDeletedBalance(String name, String amount) {
    return 'Entry deleted · $name\'s balance is now $amount';
  }

  @override
  String get entryDeleted => 'Entry deleted';

  @override
  String get trash => 'Trash';

  @override
  String get trashSub => 'Kept for 30 days, then removed for good';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'removed today',
    );
    return '$_temp0';
  }

  @override
  String get restore => 'Restore';

  @override
  String get entryRestored => 'Entry restored';

  @override
  String get trashEmpty => 'Trash is empty';

  @override
  String get editHistory => 'Edit history';

  @override
  String get currentAmount => 'Current amount';

  @override
  String changedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Changed $count times · every change is kept',
      one: 'Changed once · every change is kept',
      zero: 'Not changed · every change is kept',
    );
    return '$_temp0';
  }

  @override
  String get logCaps => 'LOG';

  @override
  String get amountChanged => 'Amount changed';

  @override
  String get noteChanged => 'Note changed';

  @override
  String get dateChanged => 'Date changed';

  @override
  String get typeChanged => 'Type changed';

  @override
  String get dueChanged => 'Due date changed';

  @override
  String get partyChanged => 'Moved to another name';

  @override
  String get accountChanged => 'Account changed';

  @override
  String get photoAdded => 'Bill photo added';

  @override
  String get detailsChanged => 'Details updated';

  @override
  String get movedToTrashLog => 'Moved to Trash';

  @override
  String get restoredLog => 'Restored from Trash';

  @override
  String get entryCreated => 'Entry created';

  @override
  String get onThisPhone => 'on this phone';

  @override
  String editLogInStatement(String name) {
    return 'The edit log is also printed at the end of $name\'s statement PDF.';
  }

  @override
  String restoreAmount(String amount) {
    return 'Restore $amount';
  }

  @override
  String get sourceQuick => 'Quick entry';

  @override
  String get sourceVoice => 'Voice entry';

  @override
  String get sourceScan => 'Scanned bill';

  @override
  String get sourceManual => 'Added by hand';

  @override
  String get sourceImport => 'Imported';

  @override
  String get sourceList => 'Product list';

  @override
  String get bankAndWallets => 'Bank & wallets';

  @override
  String get whereMoneyIs => 'Where your money is right now';

  @override
  String get totalMoney => 'Total money';

  @override
  String get cashBankWallets => 'Cash + bank + wallets';

  @override
  String get todaysMoves => 'TODAY\'S MOVES';

  @override
  String get noMovesToday => 'No money moved today';

  @override
  String get addAccount => 'Add account';

  @override
  String get moveMoney => 'Move money';

  @override
  String get cashBankWalletSub => 'Cash, bank or mobile wallet';

  @override
  String get typeCash => 'Cash';

  @override
  String get typeBank => 'Bank';

  @override
  String get typeWallet => 'Mobile wallet';

  @override
  String get typeOther => 'Other';

  @override
  String get wallet => 'Wallet';

  @override
  String get moreBanks => 'More banks';

  @override
  String get typeBankName => 'Type the bank name';

  @override
  String get accountName => 'Account name';

  @override
  String get last4 => 'Last 4 digits';

  @override
  String get moneyInItNow => 'Money in it right now';

  @override
  String asOf(String date) {
    return 'As of $date';
  }

  @override
  String get showOnSlips => 'Show on slips for payment';

  @override
  String slipPreview(String text) {
    return 'Customers see \"Pay to $text\"';
  }

  @override
  String get openingNotIncome =>
      'Opening balance is not counted as income or profit.';

  @override
  String get saveAccount => 'Save account';

  @override
  String get currentAccount => 'Current account';

  @override
  String get cashInGallaSub => 'Cash in your galla';

  @override
  String get balance => 'Balance';

  @override
  String get inThisMonth => 'In this month';

  @override
  String get outThisMonth => 'Out this month';

  @override
  String get deposit => 'Deposit';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get transfer => 'Transfer';

  @override
  String get thisMonthCaps => 'THIS MONTH';

  @override
  String get earlierCaps => 'EARLIER';

  @override
  String movedFromAccount(String name) {
    return 'Moved from $name';
  }

  @override
  String movedToAccount(String name) {
    return 'Moved to $name';
  }

  @override
  String partyPaid(String name) {
    return '$name paid';
  }

  @override
  String paidParty(String name) {
    return 'Paid $name';
  }

  @override
  String get cashIn => 'Cash in';

  @override
  String get cashOut => 'Cash out';

  @override
  String get cashSale => 'Cash sale';

  @override
  String get expense => 'Expense';

  @override
  String feeAmount(String amount) {
    return 'fee $amount';
  }

  @override
  String get noAccountEntries => 'No money in or out yet';

  @override
  String get moveMoneySub => 'Between your cash, banks and wallets';

  @override
  String get cashToBank => 'Cash → Bank';

  @override
  String get bankToCash => 'Bank → Cash';

  @override
  String get bankToBank => 'Bank → Bank / Wallet';

  @override
  String get fromCaps => 'FROM';

  @override
  String get toCaps => 'TO';

  @override
  String get bankFeeOptional => 'Bank fee (optional)';

  @override
  String totalStays(String amount) {
    return 'Total money stays $amount. A move is not income or expense.';
  }

  @override
  String feeIsExpense(String amount) {
    return 'The fee $amount is saved as a shop expense (Bank charges). The move itself is not income or expense.';
  }

  @override
  String moveAmount(String amount) {
    return 'Move $amount';
  }

  @override
  String get chooseAccount => 'Choose account';

  @override
  String get addBankFirst => 'Add a bank or wallet first';

  @override
  String get moneyMoved => 'Money moved';

  @override
  String get pickTwoAccounts => 'Pick two different accounts';

  @override
  String onlyHas(String name, String amount) {
    return '$name has only $amount';
  }

  @override
  String get dailyCash => 'Daily cash';

  @override
  String get shopExpenses => 'Shop expenses';

  @override
  String get cashInHand => 'Cash in hand';

  @override
  String get cashAtDayEnd => 'Cash at day end';

  @override
  String get inToday => 'In today';

  @override
  String get outToday => 'Out today';

  @override
  String get inThatDay => 'In';

  @override
  String get outThatDay => 'Out';

  @override
  String entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'No entries',
    );
    return '$_temp0';
  }

  @override
  String openingAmount(String amount) {
    return 'Opening $amount';
  }

  @override
  String get noCashToday =>
      'No cash in or out on this day. Tap Cash in after a sale.';

  @override
  String get cashInSaved => 'Cash in saved';

  @override
  String get cashOutSaved => 'Cash out saved';

  @override
  String get saleSaved => 'Sale saved';

  @override
  String get expenseSaved => 'Expense saved';

  @override
  String cashAmountIn(String amount, String account) {
    return '$amount into $account';
  }

  @override
  String cashAmountOut(String amount, String account) {
    return '$amount from $account';
  }

  @override
  String get whatFor => 'What for? (optional)';

  @override
  String get cashSaleSub => 'Counts in sales and profit';

  @override
  String get cashInHint => 'e.g. Owner put money in';

  @override
  String get cashOutHint => 'e.g. Tea for staff';

  @override
  String get cashInHandNow => 'Cash in hand now';

  @override
  String get expensesComing => 'Shop expenses arrive in the next update.';

  @override
  String get catRent => 'Rent';

  @override
  String get catElectricity => 'Electricity';

  @override
  String get catGas => 'Gas';

  @override
  String get catSalary => 'Staff salary';

  @override
  String get catTransport => 'Transport';

  @override
  String get catSupplies => 'Shop supplies';

  @override
  String get catTea => 'Tea & food';

  @override
  String get catBankCharges => 'Bank charges';

  @override
  String get catOther => 'Other';

  @override
  String get spentThisMonth => 'Spent this month';

  @override
  String spentIn(String month) {
    return 'Spent in $month';
  }

  @override
  String monthAmount(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String get category => 'Category';

  @override
  String get newCategory => 'New category';

  @override
  String get categoryNameHint => 'e.g. Repairs';

  @override
  String get billsComingUp => 'BILLS COMING UP';

  @override
  String get noBills =>
      'No bills coming up. Add rent, electricity or internet to be reminded.';

  @override
  String get addBill => 'Add bill';

  @override
  String get billName => 'Bill name';

  @override
  String get billNameHint => 'e.g. Electricity bill';

  @override
  String get everyMonth => 'Every month';

  @override
  String get addExpense => 'Add expense';

  @override
  String get noExpensesMonth => 'No expenses in this month';

  @override
  String get billSaved => 'Bill saved';

  @override
  String billOverdue(String date) {
    return 'Was due $date';
  }

  @override
  String get removeBill => 'Remove bill';

  @override
  String get chooseCategory => 'Choose a category';

  @override
  String get slipCreditEntry => 'CREDIT ENTRY';

  @override
  String get slipPaymentReceived => 'PAYMENT RECEIVED';

  @override
  String get slipPurchase => 'PURCHASE';

  @override
  String get slipPaymentMade => 'PAYMENT MADE';

  @override
  String get slipOpening => 'OLD BALANCE';

  @override
  String get previousBalance => 'Previous balance';

  @override
  String get totalDueNow => 'Total due now';

  @override
  String get balanceNow => 'Balance now';

  @override
  String get advanceNow => 'Advance with us';

  @override
  String get allSettled => 'All settled';

  @override
  String get scanToPay => 'Scan to pay';

  @override
  String payVia(String accounts) {
    return 'Pay via $accounts';
  }

  @override
  String entryNo(String no) {
    return 'Entry #$no';
  }

  @override
  String get shareThisEntry => 'Share this entry';

  @override
  String whatsappDirect(String name) {
    return 'WhatsApp $name directly';
  }

  @override
  String whatsappDirectSub(String name) {
    return 'Opens $name\'s chat with this slip attached';
  }

  @override
  String get whatsappNoPhoneSub =>
      'Add a mobile number to send it straight to their chat';

  @override
  String get otherApps => 'Other apps';

  @override
  String get saveImage => 'Save image';

  @override
  String get pdf => 'PDF';

  @override
  String get smsText => 'SMS text';

  @override
  String get savedCopy => 'Saved';

  @override
  String get sendSlipOnWhatsapp => 'Send slip on WhatsApp';

  @override
  String get sentToOtherApps => 'WhatsApp not found. Choose an app to send it.';

  @override
  String get statementPdf => 'Statement PDF';

  @override
  String get thisMonth => 'This month';

  @override
  String get last3Months => 'Last 3 months';

  @override
  String get customRange => 'Custom';

  @override
  String get accountStatement => 'Account statement';

  @override
  String get openingCol => 'Opening';

  @override
  String get gaveGotCol => 'Gave / Got';

  @override
  String get boughtPaidCol => 'Bought / Paid';

  @override
  String get dueNow => 'Due now';

  @override
  String get youOweNow => 'You owe now';

  @override
  String get detailsCol => 'Details';

  @override
  String get gaveCol => 'Gave';

  @override
  String get gotCol => 'Got';

  @override
  String get openingBalanceRow => 'Opening balance';

  @override
  String payNoteDateVia(String amount, String date, String accounts) {
    return 'Please pay $amount by $date via $accounts or at the shop.';
  }

  @override
  String payNoteDate(String amount, String date) {
    return 'Please pay $amount by $date.';
  }

  @override
  String payNoteVia(String amount, String accounts) {
    return 'Please pay $amount via $accounts or at the shop.';
  }

  @override
  String payNote(String amount) {
    return 'Please pay $amount at your earliest.';
  }

  @override
  String pageOf(int page, int pages) {
    return 'Page $page of $pages · Made with Galla';
  }

  @override
  String get includeBillPhotos => 'Include bill photos';

  @override
  String get savePdf => 'Save PDF';

  @override
  String get shareOtherApps => 'Share to other apps';

  @override
  String whatsappName(String name) {
    return 'WhatsApp $name';
  }

  @override
  String get billPhotos => 'Bill photos';

  @override
  String get editLog => 'Changes after saving';

  @override
  String get noEntriesInRange => 'No entries in these dates';

  @override
  String statementMessage(String shop, String period, String balance) {
    return '$shop: your statement, $period. Balance: $balance.';
  }

  @override
  String get stmtBoughtCol => 'Bought';

  @override
  String get stmtPaidCol => 'Paid';

  @override
  String get paymentReminder => 'Payment reminder';

  @override
  String reminderTo(String name, String amount) {
    return 'To $name · $amount due';
  }

  @override
  String get messagePreview => 'Message preview';

  @override
  String reminderGreeting(String name) {
    return 'Hello $name,';
  }

  @override
  String reminderBalanceDue(String shop, String amount, String date) {
    return 'Your balance at $shop is $amount, due on $date.';
  }

  @override
  String reminderBalance(String shop, String amount) {
    return 'Your balance at $shop is $amount.';
  }

  @override
  String reminderPayVia(String accounts) {
    return 'Pay by $accounts, or at the shop.';
  }

  @override
  String get reminderPayShop => 'Please pay at the shop when you can.';

  @override
  String get statementAttached => 'Statement attached (PDF).';

  @override
  String get sentWithGalla => 'Sent with Galla';

  @override
  String get setDate => 'Set date';

  @override
  String get remindMeToCollect => 'Remind me to collect';

  @override
  String get everySaturdayUntilPaid => 'Every Saturday until paid';

  @override
  String get attachPdfStatement => 'Attach PDF statement';

  @override
  String get last30DaysEntries => 'Last 30 days of entries';

  @override
  String get sms => 'SMS';

  @override
  String get sendOnWhatsapp => 'Send on WhatsApp';

  @override
  String get nothingDue => 'Nothing due right now';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String phoneAlertAt(String time) {
    return 'Phone alert at $time each day';
  }

  @override
  String get phoneAlertOff => 'Phone alerts are off';

  @override
  String get reminderSettings => 'Reminder settings';

  @override
  String get filterCollect => 'Collect';

  @override
  String get filterPay => 'Pay';

  @override
  String get filterBills => 'Bills';

  @override
  String get filterTodo => 'To-do';

  @override
  String todaySection(String date) {
    return 'Today · $date';
  }

  @override
  String get thisWeek => 'This week';

  @override
  String get laterSection => 'Later';

  @override
  String collectFrom(String name) {
    return 'Collect from $name';
  }

  @override
  String payTo(String name) {
    return 'Pay $name';
  }

  @override
  String get promisedToday => 'Promised today';

  @override
  String promisedOn(String date) {
    return 'Promised $date';
  }

  @override
  String overdueSince(String date) {
    return 'Overdue · $date';
  }

  @override
  String get everyDay => 'Every day';

  @override
  String get everyWeek => 'Every week';

  @override
  String get markDone => 'Mark done';

  @override
  String get markedDone => 'Marked done';

  @override
  String get addReminder => 'Add reminder';

  @override
  String get noReminders =>
      'Nothing to remind you about. Add a reminder, or set a collect-by date on a customer.';

  @override
  String get reminderWho => 'Who';

  @override
  String get chooseParty => 'Choose';

  @override
  String get whatToDo => 'What to do';

  @override
  String get whatToDoHint => 'e.g. Order canola oil';

  @override
  String get repeatLabel => 'Repeat';

  @override
  String get noRepeat => 'Once';

  @override
  String get reminderSaved => 'Reminder added';

  @override
  String get dailyAlert => 'Daily phone alert';

  @override
  String get dailyAlertSub => 'One summary of what is due that day';

  @override
  String get alertTime => 'Alert time';

  @override
  String filterAllCount(int count) {
    return 'All $count';
  }

  @override
  String get notifTodayTitle => 'Today\'s reminders';

  @override
  String notifCollect(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers',
      one: '1 customer',
    );
    return 'Collect $amount from $_temp0';
  }

  @override
  String notifPay(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suppliers',
      one: '1 supplier',
    );
    return 'Pay $amount to $_temp0';
  }

  @override
  String notifBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills due',
      one: '1 bill due',
    );
    return '$_temp0';
  }

  @override
  String notifTodos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to-dos',
      one: '1 to-do',
    );
    return '$_temp0';
  }

  @override
  String get notifChannel => 'Reminders';

  @override
  String get notifChannelDesc => 'Money to collect, bills to pay and to-dos';

  @override
  String get reportPdfExcel => 'PDF / Excel';

  @override
  String get rangeWeek => 'This week';

  @override
  String get rangeMonth => 'Month';

  @override
  String get creditVsCollected => 'Credit given vs collected';

  @override
  String legendGave(String amount) {
    return 'Gave $amount';
  }

  @override
  String legendGot(String amount) {
    return 'Got $amount';
  }

  @override
  String get duesByAge => 'Dues by age';

  @override
  String get age0to30 => '0–30 days';

  @override
  String get age31to60 => '31–60 days';

  @override
  String get age60plus => '60+ days';

  @override
  String get highestDues => 'Highest dues';

  @override
  String get noDues => 'No one owes you right now';

  @override
  String get exportReport => 'Export report';

  @override
  String get exportPdfSub => 'Summary, dues by age and everyone who owes';

  @override
  String get excel => 'Excel';

  @override
  String get exportExcelSub =>
      'Entries and balances, to open in Excel or Sheets';

  @override
  String get reportTitle => 'Report';

  @override
  String get everyoneWhoOwes => 'Everyone who owes';

  @override
  String get sheetEntries => 'Entries';

  @override
  String get sheetBalances => 'Balances';

  @override
  String get colType => 'Type';

  @override
  String get colPhone => 'Phone';

  @override
  String get colWho => 'Customer / supplier';

  @override
  String weekOf(String start, String end) {
    return '$start–$end';
  }

  @override
  String get profit => 'Profit';

  @override
  String profitSub(String month) {
    return '$month · sales minus costs and expenses';
  }

  @override
  String get sales => 'Sales';

  @override
  String get cogs => 'Cost of goods sold';

  @override
  String get grossProfit => 'Gross profit';

  @override
  String get netProfit => 'Net profit';

  @override
  String get profitByWeek => 'Profit by week';

  @override
  String weekN(int n) {
    return 'Week $n';
  }

  @override
  String get mostProfitableItems => 'Most profitable items';

  @override
  String soldEach(String qty, String amount) {
    return '$qty sold · $amount each';
  }

  @override
  String noItemCost(String amount) {
    return '$amount of sales have no item cost, so profit may look higher than it is. Add items with a buy price to see the real profit.';
  }

  @override
  String get noProfitItems =>
      'Sell products with a buy price to see which ones earn the most';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get profitThisMonth => 'Profit this month';

  @override
  String get products => 'Products';

  @override
  String get productsSub => 'Pick these in any entry, no typing';

  @override
  String productsLearnedSub(int count, int voice) {
    return '$count items · $voice learned from voice';
  }

  @override
  String get listBuildsItself => 'Your list builds itself';

  @override
  String get listBuildsItselfSub =>
      'Every new item you say is saved with its unit and last price. Next time, just say the name.';

  @override
  String get searchProducts => 'Search products';

  @override
  String allCount(int count) {
    return 'All · $count';
  }

  @override
  String lowStockCount(int count) {
    return 'Low stock · $count';
  }

  @override
  String get productCol => 'PRODUCT';

  @override
  String get sellPriceCol => 'SELL PRICE';

  @override
  String buyAt(String amount) {
    return 'Buy $amount';
  }

  @override
  String soldTimes(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sold $count times',
      one: 'Sold once',
    );
    return '$_temp0 · $when';
  }

  @override
  String addedByYou(String date) {
    return 'Added by you · $date';
  }

  @override
  String get voiceTag => 'voice';

  @override
  String get noPrice => 'No price';

  @override
  String perUnit(String amount, String unit) {
    return '$amount / $unit';
  }

  @override
  String stockLeft(String qty) {
    return '$qty left';
  }

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get noProducts =>
      'No products yet. Add what you sell, or they fill in by themselves as you make bills.';

  @override
  String get noProductsMatch => 'Nothing matches';

  @override
  String get addProduct => 'Add product';

  @override
  String get newProduct => 'New product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get productName => 'Product name';

  @override
  String get productNameHint => 'e.g. Sugar 1kg';

  @override
  String get size => 'Size';

  @override
  String get sizeHint => 'e.g. 3 Litre';

  @override
  String get sellPrice => 'Sell price';

  @override
  String get buyPrice => 'Buy price';

  @override
  String sellPricePer(String unit) {
    return 'Sell price / $unit';
  }

  @override
  String buyPricePer(String unit) {
    return 'Buy price / $unit';
  }

  @override
  String profitEach(String amount) {
    return 'Profit $amount each';
  }

  @override
  String lossEach(String amount) {
    return 'Loss $amount each: the buy price is higher than the sell price';
  }

  @override
  String get unitLabel => 'Sold by';

  @override
  String get stockNow => 'Stock now';

  @override
  String get stockHint => 'Not counted';

  @override
  String get lowStockAt => 'Low stock at';

  @override
  String get barcode => 'Barcode';

  @override
  String barcodeUsed(String name) {
    return '$name already has this barcode';
  }

  @override
  String get expiry => 'Expiry';

  @override
  String get pickMonth => 'Pick month';

  @override
  String get otherNames => 'Other names';

  @override
  String get otherNamesSub => 'Galla matches these when you type or say them';

  @override
  String get addName => 'Add name';

  @override
  String get mergeWith => 'Merge with…';

  @override
  String get mergeWithSub =>
      'Same item saved twice? Fold the other one into this.';

  @override
  String mergeTitle(String other, String keep) {
    return 'Merge $other into $keep?';
  }

  @override
  String mergeBody(String other, String keep) {
    return 'Its sales, stock and names move to $keep. “$other” becomes another name for it.';
  }

  @override
  String get merge => 'Merge';

  @override
  String get merged => 'Merged';

  @override
  String get deleteProduct => 'Delete product';

  @override
  String deleteProductTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteProductBody =>
      'It leaves your product list. Old bills keep their lines.';

  @override
  String productDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get saveProduct => 'Save product';

  @override
  String soldStats(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sold $count times',
      one: 'Sold once',
    );
    return '$_temp0 · last $when';
  }

  @override
  String get unitPiece => 'piece';

  @override
  String get unitKg => 'kg';

  @override
  String get unitG => 'g';

  @override
  String get unitLitre => 'litre';

  @override
  String get unitMl => 'ml';

  @override
  String get unitDozen => 'dozen';

  @override
  String get unitPack => 'pack';

  @override
  String get unitBottle => 'bottle';

  @override
  String get unitBag => 'bag';

  @override
  String get unitTin => 'tin';

  @override
  String get unitBundle => 'bundle';

  @override
  String get unitMetre => 'metre';

  @override
  String get catOilGhee => 'Oil & ghee';

  @override
  String get catFlourRice => 'Flour & rice';

  @override
  String get catDaal => 'Daal & beans';

  @override
  String get catSugarTea => 'Sugar & tea';

  @override
  String get catSpices => 'Spices';

  @override
  String get catSoap => 'Soap & detergent';

  @override
  String get catDrinks => 'Drinks';

  @override
  String get catSnacks => 'Snacks & biscuits';

  @override
  String get catDairy => 'Milk & eggs';

  @override
  String get catTablets => 'Tablets';

  @override
  String get catSyrups => 'Syrups';

  @override
  String get catInjections => 'Injections';

  @override
  String get catBabyCare => 'Baby care';

  @override
  String get catFirstAid => 'First aid';

  @override
  String get catPhones => 'Phones';

  @override
  String get catChargers => 'Chargers & cables';

  @override
  String get catCovers => 'Covers';

  @override
  String get catLoad => 'Cards & load';

  @override
  String get catBread => 'Bread';

  @override
  String get catCakes => 'Cakes & sweets';

  @override
  String get catMen => 'Men';

  @override
  String get catWomen => 'Women';

  @override
  String get catKids => 'Kids';

  @override
  String get catUnstitched => 'Unstitched';

  @override
  String get catTools => 'Tools';

  @override
  String get catPaint => 'Paint';

  @override
  String get catElectric => 'Electric';

  @override
  String get catPlumbing => 'Plumbing';

  @override
  String restock(String names) {
    return 'Restock $names';
  }

  @override
  String lowOnStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items low on stock',
      one: '1 item low on stock',
    );
    return '$_temp0';
  }

  @override
  String andMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String get newBill => 'New bill';

  @override
  String get newBillSub => 'Pick products, then save as credit or cash sale';

  @override
  String get walkIn => 'Walk-in';

  @override
  String get pickCustomer => 'Pick customer';

  @override
  String inThisBill(int count) {
    return 'IN THIS BILL · $count';
  }

  @override
  String get amountCol => 'AMOUNT';

  @override
  String eachPrice(String amount) {
    return '$amount each';
  }

  @override
  String get total => 'Total';

  @override
  String addToKhata(String amount) {
    return 'Add $amount to khata';
  }

  @override
  String get paidNow => 'Paid now';

  @override
  String addItemNamed(String name) {
    return 'Add $name';
  }

  @override
  String get less => 'Less';

  @override
  String onlyLeft(String qty) {
    return 'only $qty left';
  }

  @override
  String get editLine => 'Change line';

  @override
  String get quantity => 'Quantity';

  @override
  String pricePer(String unit) {
    return 'Price / $unit';
  }

  @override
  String get removeLine => 'Remove';

  @override
  String get noProductsYetBill =>
      'No products yet. Add the things you sell first.';

  @override
  String get pickFromProducts => 'Pick from products';

  @override
  String get moreQty => 'More';

  @override
  String get supplierBill => 'Supplier bill';

  @override
  String get customerBill => 'Customer bill';

  @override
  String get flash => 'Flash';

  @override
  String get pickFromGallery => 'Pick from gallery';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get typeInstead => 'Type it instead';

  @override
  String get fitBillHint => 'Fit the bill inside the corners';

  @override
  String get cameraDenied => 'Allow the camera to scan bills';

  @override
  String get cameraMissing =>
      'Camera not available. Pick a photo or type it instead.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get photoNotRead => 'Couldn\'t open that photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get zoom => 'Zoom';

  @override
  String get handwrittenBill => 'Handwritten bill';

  @override
  String get handBillSub => 'Photo saved · just type the total';

  @override
  String get handBillSubNoPhoto => 'Type the bill total';

  @override
  String get cashSaleCaps => 'CASH SALE';

  @override
  String get couldNotRead =>
      'Couldn\'t read the handwriting. The photo stays attached to this entry.';

  @override
  String get pickSupplier => 'Pick supplier';

  @override
  String get billTotal => 'Bill total';

  @override
  String get addItemsNow => 'Add items now';

  @override
  String get orLaterFromBills => 'or later from \"Bills to complete\"';

  @override
  String boughtAmount(String amount) {
    return 'Bought $amount';
  }

  @override
  String creditAmount(String amount) {
    return 'On credit $amount';
  }

  @override
  String cashSaleAmount(String amount) {
    return 'Cash sale $amount';
  }

  @override
  String get paidForBill => 'Paid for the bill';

  @override
  String get billsToComplete => 'Bills to complete';

  @override
  String billsToCompleteCount(int count) {
    return 'Bills to complete · $count';
  }

  @override
  String get billsToCompleteSub =>
      'Saved with total + photo. Add items when free.';

  @override
  String get balancesAlreadyRight =>
      'Balances are already right. Adding items only adds detail.';

  @override
  String get addDetails => 'Add details';

  @override
  String get remindAt9 => 'Galla reminds you at 9 PM if bills are waiting';

  @override
  String get noBillsWaiting =>
      'No bills waiting. Bills saved with just a total and photo show here.';

  @override
  String get addBillDetails => 'Add bill details';

  @override
  String itemsOfTotal(String items, String total) {
    return 'Items $items of bill total $total';
  }

  @override
  String amountLeft(String amount) {
    return '$amount left';
  }

  @override
  String amountOver(String amount) {
    return '$amount over';
  }

  @override
  String get addItemSearch => 'Add item: search or scan barcode';

  @override
  String itemsCaps(int count) {
    return 'ITEMS · $count';
  }

  @override
  String get later => 'Later';

  @override
  String get saveDetails => 'Save details';

  @override
  String get detailsSaved => 'Bill details saved';

  @override
  String notifBillsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills are waiting for their items',
      one: '1 bill is waiting for its items',
    );
    return '$_temp0';
  }

  @override
  String newProductNamed(String name) {
    return 'New product: $name';
  }

  @override
  String billTotalStays(String amount) {
    return 'Items don\'t match? The bill total stays $amount.';
  }

  @override
  String get checkBillDetails => 'Check bill details';

  @override
  String get readFromPhoto => 'Read from photo · tap any field to fix';

  @override
  String get readingBill => 'Reading the bill…';

  @override
  String get newSupplierWillSave => 'New supplier · will be saved to your list';

  @override
  String get newCustomerWillSave => 'New customer · will be saved to your list';

  @override
  String invoiceNo(String no) {
    return 'Invoice # $no';
  }

  @override
  String get netValueCaps => 'NET VALUE';

  @override
  String qtyTimesRate(String qty, String rate) {
    return '$qty × $rate';
  }

  @override
  String get itemsMatch => 'items match';

  @override
  String itemsComeTo(String amount) {
    return 'items come to $amount';
  }

  @override
  String get handwrittenCheck => 'handwritten, please check';

  @override
  String addToNamesKhata(String name) {
    return 'Add to $name\'s khata';
  }

  @override
  String get payByReminderSet => 'Pay-by date from the bill · reminder set';

  @override
  String productsAddedRates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products added to your list with their rates',
      one: '1 product added to your list with its rate',
    );
    return '$_temp0';
  }

  @override
  String skippedBuyer(String name) {
    return 'Skipped \"Sale To: $name\" (your own shop)';
  }

  @override
  String get retake => 'Retake';

  @override
  String saveAmount(String amount) {
    return 'Save $amount';
  }

  @override
  String get changeItem => 'Change item';

  @override
  String get itemName => 'Item name';

  @override
  String get labelAndBarcode => 'Label + barcode';

  @override
  String get fitLabelHint => 'Fit the label inside the corners';

  @override
  String get pointAtBarcode => 'Point at the barcode';

  @override
  String get barcodeFoundTakeLabel => 'Barcode found · take the label photo';

  @override
  String get noBarcodeFound => 'No barcode found. Try again closer.';

  @override
  String get scanProduct => 'Scan product';

  @override
  String get scanBarcode => 'Scan barcode';

  @override
  String get filledFromLabel => 'Filled from the label · check and save';

  @override
  String barcodeSavedNote(String code) {
    return 'Barcode $code saved. Scan it next time to add to a bill.';
  }

  @override
  String get fromLabel => 'from label';

  @override
  String get labelMrp => 'label MRP';

  @override
  String get lastBill => 'last bill';

  @override
  String get checkTag => 'check';

  @override
  String buyPriceFromBill(String name, String no) {
    return 'Buy price matched from $name bill #$no';
  }

  @override
  String buyPriceFromLastBill(String name) {
    return 'Buy price matched from $name\'s last bill';
  }

  @override
  String expiryAlertNote(String month) {
    return 'Expiry alert 30 days before $month';
  }

  @override
  String checkExpiry(String names) {
    return 'Check expiry: $names';
  }

  @override
  String expiringSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items expiring within 30 days',
      one: '1 item expiring within 30 days',
    );
    return '$_temp0';
  }

  @override
  String get speakEntrySub => 'Urdu, Hindi or English';

  @override
  String get listening => 'Listening…';

  @override
  String get tapMicToSpeak => 'Tap the mic and speak';

  @override
  String get gallaUnderstood => 'GALLA UNDERSTOOD';

  @override
  String noteAndDay(String note, String day) {
    return 'Note: $note · $day';
  }

  @override
  String savingInEdit(int seconds) {
    return 'Saving in $seconds s · tap Edit to change';
  }

  @override
  String get youCanAlsoSay => 'You can also say';

  @override
  String get voiceExampleGot => '“Sana ne 5000 diye” → You got';

  @override
  String get voiceExampleGave => '“Hamza 650 udhaar” → You gave';

  @override
  String get voiceExamplePaid => '“Paid Usman Traders 3500” → Supplier payment';

  @override
  String get saveNow => 'Save now';

  @override
  String get didntCatch => 'Didn\'t catch that. Tap the mic and say it again.';

  @override
  String get whoIsIt => 'Who is it?';

  @override
  String get someoneElse => 'Someone else';

  @override
  String get sayTheAmount => 'No amount heard. Say it again or tap Edit.';

  @override
  String get gaveOrGot => 'Which way did the money go?';

  @override
  String get micDenied => 'Allow the microphone to speak entries.';

  @override
  String get voiceOnlineNotice =>
      'Your voice is turned into text by Google. Download offline voice to keep it on your phone.';

  @override
  String get speak => 'Speak';

  @override
  String get voiceBill => 'Voice bill';

  @override
  String get voiceBillSub => 'Say each item: name · quantity · price';

  @override
  String get voiceBillMoreSub => 'Say the items, Galla writes the bill';

  @override
  String billSoFar(int count) {
    return 'BILL SO FAR · $count';
  }

  @override
  String get holdMicToSpeak => 'Hold the mic and speak';

  @override
  String get tapMicToStart => 'Tap the mic to start';

  @override
  String get listeningLift => 'Listening… lift your finger when done';

  @override
  String get listeningTapStop => 'Listening… tap to stop';

  @override
  String get worksOfflineLangs => 'Works offline · Urdu, Hindi or English';

  @override
  String get needsInternetLangs =>
      'Needs internet on this phone · Urdu, Hindi or English';

  @override
  String get voiceBillTip => 'Hold the mic and say: daal aadha kilo 150';

  @override
  String get checkAndSave => 'Check & save';

  @override
  String get discardThisBill => 'Discard this bill?';

  @override
  String get discardBillBody => 'The lines you said will be lost.';

  @override
  String get keep => 'Keep';

  @override
  String voiceBillToday(String time) {
    return 'Voice bill · today $time';
  }

  @override
  String linesNeedPrice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines need a price. Tap to fix.',
      one: '1 line needs a price. Tap it to fix.',
    );
    return '$_temp0';
  }

  @override
  String linesNeedCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines need a check. Tap to fix.',
      one: '1 line needs a check. Tap it to fix.',
    );
    return '$_temp0';
  }

  @override
  String get priceNotHeard => 'price not heard';

  @override
  String useAmount(String amount) {
    return 'Use $amount';
  }

  @override
  String lastTimeAmount(String amount) {
    return 'Last time $amount';
  }

  @override
  String get whichItem => 'Which item?';

  @override
  String get newItem => 'New item';

  @override
  String get newItemTag => 'new';

  @override
  String get addByVoice => 'Add by voice';

  @override
  String get typeAnItem => 'Type an item';

  @override
  String whenPriced(String names) {
    return '+ $names when priced';
  }

  @override
  String get fixThisLine => 'Fix this line';

  @override
  String heardText(String text) {
    return 'Heard: “$text”';
  }

  @override
  String priceIn(String symbol) {
    return 'Price ($symbol)';
  }

  @override
  String lastSoldFor(String amount, String date) {
    return 'Last sold for $amount · $date';
  }

  @override
  String lastPriceFor(String amount) {
    return 'Last price $amount';
  }

  @override
  String get saveLine => 'Save line';

  @override
  String get voiceSettings => 'Voice';

  @override
  String get voiceSettingsSub => 'Language, mic style, price check';

  @override
  String get voiceLanguage => 'Language';

  @override
  String get langAuto => 'Auto';

  @override
  String get langUrdu => 'Urdu';

  @override
  String get langHindi => 'Hindi';

  @override
  String get langEnglish => 'English';

  @override
  String get micStyle => 'Mic style';

  @override
  String get holdToTalk => 'Hold to talk';

  @override
  String get tapStartStop => 'Tap to start / tap to stop';

  @override
  String get offlineVoice => 'Offline voice';

  @override
  String get offlineVoiceSub =>
      'Galla uses your phone\'s own voice typing. Add Urdu or Hindi offline in the phone\'s voice settings.';

  @override
  String get priceCheckWarning => 'Price check warning';

  @override
  String get priceCheckSub => 'Amber when a price is far from the last one';

  @override
  String get sayAgain => 'Say again';

  @override
  String get myShopCaps => 'MY SHOP';

  @override
  String get appCaps => 'APP';

  @override
  String get helpCaps => 'HELP';

  @override
  String get businessProfile => 'Business profile';

  @override
  String get addShopDetails => 'Add your shop name and phone';

  @override
  String get paymentQrOnSlips => 'Payment QR on slips';

  @override
  String qrOnEverySlip(String name) {
    return '$name · on every slip and PDF';
  }

  @override
  String get qrOnSlipsOn => 'On every slip and PDF';

  @override
  String get addQrHint => 'Add your Easypaisa, JazzCash or bank QR';

  @override
  String productsCountLow(int count, int low) {
    return '$count items · $low low on stock';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items yet',
    );
    return '$_temp0';
  }

  @override
  String get languageAndCurrency => 'Language & currency';

  @override
  String languageCurrencySub(String language, String currency) {
    return '$language · $currency';
  }

  @override
  String get pinAndFingerprint => 'PIN + fingerprint';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupSubOff => 'Keep a copy on your Google Drive';

  @override
  String get importFromContacts => 'Import from contacts or Excel';

  @override
  String get soundsTitle => 'Sounds';

  @override
  String get soundsSub => 'A soft sound when money comes in';

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get sendFeedbackSub => 'Tell us what to fix or add';

  @override
  String get feedbackHint => 'What should we fix or add?';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSubject => 'Galla feedback';

  @override
  String get noEmailApp => 'No email app found';

  @override
  String get rateGalla => 'Rate Galla on Play Store';

  @override
  String get shareGalla => 'Share Galla with a shopkeeper';

  @override
  String get shareGallaSub => 'Send the app link on WhatsApp';

  @override
  String shareGallaText(String link) {
    return 'I keep my shop\'s khata on Galla. Free, works without internet: $link';
  }

  @override
  String get toolsCaps => 'MORE TOOLS';

  @override
  String get deleteAllData => 'Delete all data';

  @override
  String get deleteAllDataSub =>
      'Removes every khata, bill and photo from this phone';

  @override
  String get deleteAllTitle => 'Delete everything?';

  @override
  String get deleteAllBody =>
      'All customers, suppliers, entries, bills, products and photos on this phone are removed. This cannot be undone.';

  @override
  String get typeDeleteToConfirm => 'Type DELETE to confirm';

  @override
  String get deleteEverything => 'Delete everything';

  @override
  String get address => 'Address (optional)';

  @override
  String get printedOnSlipsShort => 'Shown on slips and PDFs';

  @override
  String get pickQrImage => 'Pick QR picture';

  @override
  String get changeQr => 'Change';

  @override
  String get removeQr => 'Remove';

  @override
  String get qrLabel => 'Name on the QR (e.g. Easypaisa)';

  @override
  String get qrSaved => 'QR saved. It shows on every slip.';

  @override
  String get saved => 'Saved';

  @override
  String get comingNext => 'Coming next';

  @override
  String get enterYourPin => 'Enter your 4-digit PIN';

  @override
  String get wrongPin => 'Wrong PIN. Try again.';

  @override
  String pinPaused(String time) {
    return 'Too many tries. Try again in $time';
  }

  @override
  String get forgotPinGoogle => 'Forgot PIN? Reset with Google account';

  @override
  String get forgotPinPhone => 'Forgot PIN? Use your phone\'s screen lock';

  @override
  String get unlockReason => 'Unlock Galla';

  @override
  String get resetPinReason => 'Confirm it\'s you to reset the PIN';

  @override
  String get lockTurnedOff =>
      'App lock is off. Set a new PIN in More → App lock.';

  @override
  String get setPinTitle => 'Set a 4-digit PIN';

  @override
  String get setPinSub => 'You\'ll enter it when you open Galla';

  @override
  String get confirmPinTitle => 'Enter the PIN again';

  @override
  String get pinsDontMatch => 'The PINs don\'t match. Start again.';

  @override
  String get appLockOnToast => 'App lock is on';

  @override
  String get unlockWithFingerprint => 'Unlock with fingerprint';

  @override
  String get noFingerprintOnPhone => 'No fingerprint is set up on this phone';

  @override
  String get fingerprintReason => 'Confirm your fingerprint';

  @override
  String get lockAfterTitle => 'Lock after';

  @override
  String get lockRightAway => 'Right away';

  @override
  String lockAfterSeconds(int count) {
    return 'After $count seconds';
  }

  @override
  String lockAfterMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'After $count minutes',
      one: 'After 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get changePin => 'Change PIN';

  @override
  String get enterCurrentPin => 'Enter your current PIN';

  @override
  String get enterPinToContinue => 'Enter your PIN to continue';

  @override
  String get appLockAbout =>
      'Galla asks for the PIN when it opens, and before deleting.';

  @override
  String get appLockOff => 'Off';

  @override
  String get backupRestoreTitle => 'Backup & restore';

  @override
  String get backupRestoreSub => 'Your khata is safe if the phone is lost';

  @override
  String backedUpAt(String when) {
    return 'Backed up $when';
  }

  @override
  String get notBackedUpYet => 'Not backed up yet';

  @override
  String noBackupForDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No backup for $count days',
      one: 'No backup for 1 day',
    );
    return '$_temp0';
  }

  @override
  String googleDriveAccount(String email) {
    return 'Google Drive · $email';
  }

  @override
  String get backUpNow => 'Back up now';

  @override
  String get backingUp => 'Backing up…';

  @override
  String get backupDone => 'Backed up to Google Drive';

  @override
  String get backupFailed =>
      'Backup didn\'t finish. Check the internet and try again.';

  @override
  String get backupNotSetUp =>
      'Google Drive backup isn\'t set up in this version of Galla. Your khata stays on this phone.';

  @override
  String get connectFailed => 'Couldn\'t connect to Google. Try again.';

  @override
  String get settingsCaps => 'SETTINGS';

  @override
  String get autoBackupNightly => 'Auto backup every night';

  @override
  String get autoBackupNightlySub => 'At 9 PM, on Wi-Fi or mobile data';

  @override
  String get warnNoBackup => 'Warn me if no backup for 3 days';

  @override
  String get recentBackupsCaps => 'RECENT BACKUPS';

  @override
  String backupEntriesSize(String entries, String size) {
    return '$entries entries · $size';
  }

  @override
  String get backupsLoadFailed => 'Couldn\'t load backups. Check the internet.';

  @override
  String get noBackupsYet => 'No backups in this Google account yet';

  @override
  String get restoreFromBackup => 'Restore from backup';

  @override
  String get chooseBackup => 'Choose a backup';

  @override
  String get restoreConfirmTitle => 'Restore this backup?';

  @override
  String restoreConfirmBody(String when) {
    return 'The khata on this phone will be replaced by the backup from $when.';
  }

  @override
  String get restoreAction => 'Restore';

  @override
  String get restoreDownloading => 'Downloading backup…';

  @override
  String get restoreChecking => 'Checking backup…';

  @override
  String get restoreRestoring => 'Restoring your khata…';

  @override
  String get restoreDone => 'Backup restored';

  @override
  String get restoreFailedTitle => 'Couldn\'t restore';

  @override
  String get restoreFailedSafe => 'Nothing on this phone was changed.';

  @override
  String get restoreFailedNetwork =>
      'The backup couldn\'t be downloaded. Check the internet and try again.';

  @override
  String get restoreFailedDamaged => 'This backup is damaged.';

  @override
  String get restoreFailedNewer =>
      'This backup was made by a newer Galla. Update Galla from the Play Store first.';

  @override
  String get disconnectGoogle => 'Disconnect Google account';

  @override
  String lastBackupAt(String when) {
    return 'Last: $when';
  }

  @override
  String dayAtTime(String day, String time) {
    return '$day, $time';
  }

  @override
  String get backupToKeepSafe => 'Back up now to keep your khata safe';

  @override
  String get deleteAllDriveToo => 'Your Google Drive backups are deleted too.';

  @override
  String connectedAs(String email) {
    return 'Connected · $email';
  }

  @override
  String get wrongGoogleAccount =>
      'That isn\'t the Google account used for backup.';

  @override
  String get backupIncludePhotos => 'Include bill photos';

  @override
  String get backupIncludePhotosSub => 'Uses more Drive space';

  @override
  String get importTitle => 'Import customers';

  @override
  String get importFromContactsTitle => 'From your contacts';

  @override
  String get importFromContactsSub =>
      'Pick one at a time. Galla never reads your whole contact list.';

  @override
  String get pickAContact => 'Pick a contact';

  @override
  String get importFromFileTitle => 'From Excel or CSV';

  @override
  String get importFromFileSub =>
      'Columns: Name, Phone, Balance, Type (customer or supplier). Balance is what\'s due today; use − for an advance.';

  @override
  String get chooseFile => 'Choose file';

  @override
  String get importAddAs => 'Add as';

  @override
  String importToAdd(int count) {
    return 'TO ADD · $count';
  }

  @override
  String get importAlreadyIn => 'Already in Galla';

  @override
  String importAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count',
      one: 'Add 1',
    );
    return '$_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count added to your khata',
      one: '1 added to your khata',
    );
    return '$_temp0';
  }

  @override
  String importSkippedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows without a name were skipped',
      one: '1 row without a name was skipped',
    );
    return '$_temp0';
  }

  @override
  String get importBadFile =>
      'Couldn\'t read this file. Save it as .xlsx or .csv and try again.';

  @override
  String get importNothing => 'No customers found in this file';

  @override
  String advanceAmount(String amount) {
    return 'Advance $amount';
  }

  @override
  String get removeRow => 'Remove';
}

/// The translations for English, as used in Bangladesh (`en_BD`).
class AppLocalizationsEnBd extends AppLocalizationsEn {
  AppLocalizationsEnBd() : super('en_BD');

  @override
  String get splashTagline => 'Shop khata & udhaar book';

  @override
  String get ledgerTab => 'Khata';

  @override
  String get credit => 'Udhaar';

  @override
  String get creditSaved => 'Udhaar saved';

  @override
  String get creditLimit => 'Udhaar limit';

  @override
  String get overCreditLimit => 'Over udhaar limit';

  @override
  String get onCreditButton => 'Udhaar';

  @override
  String addToLedger(String name) {
    return 'Add to $name\'s khata';
  }

  @override
  String ledgerClear(String name) {
    return '$name\'s khata is clear!';
  }

  @override
  String get boughtGoods => 'Bought maal';

  @override
  String get welcomeHeadline => 'Your shop\'s khata,\nsafe in your pocket';

  @override
  String get welcomeFeature1 => '3-tap udhaar entry';

  @override
  String get keepLedgerSafe => 'Keep your khata safe';

  @override
  String get driveBackupSub => 'If your phone is lost, your khata isn\'t';

  @override
  String get addFirstCustomerSub =>
      'The person who takes udhaar from you most often';

  @override
  String get importFromExcel => 'Import from Excel or another khata app';

  @override
  String get scanPaperPage => 'Scan a page of your paper khata';

  @override
  String get homeTipBody => 'Now write the first udhaar. It takes 3 taps.';

  @override
  String get homeTipNoParty => 'Your khata is ready';

  @override
  String get boughtMaal => 'Bought maal';

  @override
  String amountUdhaar(String amount) {
    return '$amount · udhaar';
  }

  @override
  String writtenInLedger(String amount, String name) {
    return '$amount written in $name\'s khata';
  }

  @override
  String get creditCaps => 'UDHAAR';

  @override
  String get slipCreditEntry => 'UDHAAR ENTRY';

  @override
  String reminderGreeting(String name) {
    return 'Assalamu Alaikum $name bhai,';
  }

  @override
  String get creditVsCollected => 'Udhaar given vs collected';

  @override
  String get listBuildsItselfSub =>
      'Every new item you say is saved with its unit and last price. Next time, just say “daal aadha kilo”.';

  @override
  String get newBillSub => 'Pick products, then save as udhaar or cash sale';

  @override
  String creditAmount(String amount) {
    return 'Udhaar $amount';
  }
}

/// The translations for English, as used in India (`en_IN`).
class AppLocalizationsEnIn extends AppLocalizationsEn {
  AppLocalizationsEnIn() : super('en_IN');

  @override
  String get splashTagline => 'Shop khata & udhaar book';

  @override
  String get ledgerTab => 'Khata';

  @override
  String get credit => 'Udhaar';

  @override
  String get creditSaved => 'Udhaar saved';

  @override
  String get creditLimit => 'Udhaar limit';

  @override
  String get overCreditLimit => 'Over udhaar limit';

  @override
  String get onCreditButton => 'Udhaar';

  @override
  String addToLedger(String name) {
    return 'Add to $name\'s khata';
  }

  @override
  String ledgerClear(String name) {
    return '$name\'s khata is clear!';
  }

  @override
  String get boughtGoods => 'Bought maal';

  @override
  String get welcomeHeadline => 'Your shop\'s khata,\nsafe in your pocket';

  @override
  String get welcomeFeature1 => '3-tap udhaar entry';

  @override
  String get keepLedgerSafe => 'Keep your khata safe';

  @override
  String get driveBackupSub => 'If your phone is lost, your khata isn\'t';

  @override
  String get addFirstCustomerSub =>
      'The person who takes udhaar from you most often';

  @override
  String get importFromExcel => 'Import from Excel or another khata app';

  @override
  String get scanPaperPage => 'Scan a page of your paper khata';

  @override
  String get homeTipBody => 'Now write the first udhaar. It takes 3 taps.';

  @override
  String get homeTipNoParty => 'Your khata is ready';

  @override
  String get boughtMaal => 'Bought maal';

  @override
  String amountUdhaar(String amount) {
    return '$amount · udhaar';
  }

  @override
  String writtenInLedger(String amount, String name) {
    return '$amount written in $name\'s khata';
  }

  @override
  String get creditCaps => 'UDHAAR';

  @override
  String get slipCreditEntry => 'UDHAAR ENTRY';

  @override
  String reminderGreeting(String name) {
    return 'Namaste $name ji,';
  }

  @override
  String get creditVsCollected => 'Udhaar given vs collected';

  @override
  String get listBuildsItselfSub =>
      'Every new item you say is saved with its unit and last price. Next time, just say “daal aadha kilo”.';

  @override
  String get unitDozen => 'darjan';

  @override
  String get unitBag => 'bori';

  @override
  String get unitTin => 'dabba';

  @override
  String get unitBundle => 'gaddi';

  @override
  String get newBillSub => 'Pick products, then save as udhaar or cash sale';

  @override
  String creditAmount(String amount) {
    return 'Udhaar $amount';
  }
}

/// The translations for English, as used in Pakistan (`en_PK`).
class AppLocalizationsEnPk extends AppLocalizationsEn {
  AppLocalizationsEnPk() : super('en_PK');

  @override
  String get splashTagline => 'Shop khata & udhaar book';

  @override
  String get ledgerTab => 'Khata';

  @override
  String get credit => 'Udhaar';

  @override
  String get creditSaved => 'Udhaar saved';

  @override
  String get creditLimit => 'Udhaar limit';

  @override
  String get overCreditLimit => 'Over udhaar limit';

  @override
  String get onCreditButton => 'Udhaar';

  @override
  String addToLedger(String name) {
    return 'Add to $name\'s khata';
  }

  @override
  String ledgerClear(String name) {
    return '$name\'s khata is clear!';
  }

  @override
  String get boughtGoods => 'Bought maal';

  @override
  String get welcomeHeadline => 'Your shop\'s khata,\nsafe in your pocket';

  @override
  String get welcomeFeature1 => '3-tap udhaar entry';

  @override
  String get keepLedgerSafe => 'Keep your khata safe';

  @override
  String get driveBackupSub => 'If your phone is lost, your khata isn\'t';

  @override
  String get addFirstCustomerSub =>
      'The person who takes udhaar from you most often';

  @override
  String get importFromExcel => 'Import from Excel or another khata app';

  @override
  String get scanPaperPage => 'Scan a page of your paper khata';

  @override
  String get homeTipBody => 'Now write the first udhaar. It takes 3 taps.';

  @override
  String get homeTipNoParty => 'Your khata is ready';

  @override
  String get boughtMaal => 'Bought maal';

  @override
  String amountUdhaar(String amount) {
    return '$amount · udhaar';
  }

  @override
  String writtenInLedger(String amount, String name) {
    return '$amount written in $name\'s khata';
  }

  @override
  String get creditCaps => 'UDHAAR';

  @override
  String get slipCreditEntry => 'UDHAAR ENTRY';

  @override
  String reminderGreeting(String name) {
    return 'Assalam o Alaikum $name bhai,';
  }

  @override
  String get creditVsCollected => 'Udhaar given vs collected';

  @override
  String get listBuildsItselfSub =>
      'Every new item you say is saved with its unit and last price. Next time, just say “daal aadha kilo”.';

  @override
  String get unitDozen => 'darjan';

  @override
  String get unitBag => 'bori';

  @override
  String get unitTin => 'dabba';

  @override
  String get unitBundle => 'gaddi';

  @override
  String get newBillSub => 'Pick products, then save as udhaar or cash sale';

  @override
  String creditAmount(String amount) {
    return 'Udhaar $amount';
  }
}
