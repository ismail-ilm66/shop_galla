import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('en', 'BD'),
    Locale('en', 'IN'),
    Locale('en', 'PK'),
    Locale('hi'),
    Locale('ur'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Shop Galla'**
  String get appName;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Shop ledger & credit book'**
  String get splashTagline;

  /// No description provided for @ledgerTab.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get ledgerTab;

  /// No description provided for @cashBookTab.
  ///
  /// In en, this message translates to:
  /// **'Cash book'**
  String get cashBookTab;

  /// No description provided for @reportsTab.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTab;

  /// No description provided for @moreTab.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreTab;

  /// No description provided for @credit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get credit;

  /// No description provided for @creditSaved.
  ///
  /// In en, this message translates to:
  /// **'Credit saved'**
  String get creditSaved;

  /// No description provided for @creditLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get creditLimit;

  /// No description provided for @overCreditLimit.
  ///
  /// In en, this message translates to:
  /// **'Over credit limit'**
  String get overCreditLimit;

  /// No description provided for @onCreditButton.
  ///
  /// In en, this message translates to:
  /// **'On credit'**
  String get onCreditButton;

  /// No description provided for @addToLedger.
  ///
  /// In en, this message translates to:
  /// **'Add to {name}\'s account'**
  String addToLedger(String name);

  /// No description provided for @ledgerClear.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s account is clear!'**
  String ledgerClear(String name);

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// No description provided for @discardEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this entry?'**
  String get discardEntryTitle;

  /// No description provided for @discardEntryBody.
  ///
  /// In en, this message translates to:
  /// **'The amount you typed will be lost.'**
  String get discardEntryBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplier;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @suppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliers;

  /// No description provided for @customerLabel.
  ///
  /// In en, this message translates to:
  /// **'CUSTOMER'**
  String get customerLabel;

  /// No description provided for @supplierLabel.
  ///
  /// In en, this message translates to:
  /// **'SUPPLIER'**
  String get supplierLabel;

  /// No description provided for @youGave.
  ///
  /// In en, this message translates to:
  /// **'You gave'**
  String get youGave;

  /// No description provided for @youGot.
  ///
  /// In en, this message translates to:
  /// **'You got'**
  String get youGot;

  /// No description provided for @boughtGoods.
  ///
  /// In en, this message translates to:
  /// **'Bought goods'**
  String get boughtGoods;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @madeWithGalla.
  ///
  /// In en, this message translates to:
  /// **'Made with Galla'**
  String get madeWithGalla;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your shop\'s ledger,\nsafe in your pocket'**
  String get welcomeHeadline;

  /// No description provided for @welcomeFeature1.
  ///
  /// In en, this message translates to:
  /// **'3-tap credit entry'**
  String get welcomeFeature1;

  /// No description provided for @welcomeFeature1Sub.
  ///
  /// In en, this message translates to:
  /// **'Or just speak it'**
  String get welcomeFeature1Sub;

  /// No description provided for @welcomeFeature2.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp reminders and slips'**
  String get welcomeFeature2;

  /// No description provided for @welcomeFeature2Sub.
  ///
  /// In en, this message translates to:
  /// **'Get paid faster'**
  String get welcomeFeature2Sub;

  /// No description provided for @welcomeFeature3.
  ///
  /// In en, this message translates to:
  /// **'Works without internet'**
  String get welcomeFeature3;

  /// No description provided for @welcomeFeature3Sub.
  ///
  /// In en, this message translates to:
  /// **'No signup, no OTP'**
  String get welcomeFeature3Sub;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @haveBackupRestore.
  ///
  /// In en, this message translates to:
  /// **'I have a backup · Restore'**
  String get haveBackupRestore;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @changeLaterInSettings.
  ///
  /// In en, this message translates to:
  /// **'You can change it later in Settings'**
  String get changeLaterInSettings;

  /// No description provided for @countryFoundFromPhone.
  ///
  /// In en, this message translates to:
  /// **'Country · found from your phone'**
  String get countryFoundFromPhone;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @currencyFromCountry.
  ///
  /// In en, this message translates to:
  /// **'Set from your country · you can change it'**
  String get currencyFromCountry;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @searchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search country'**
  String get searchCountry;

  /// No description provided for @aboutYourShop.
  ///
  /// In en, this message translates to:
  /// **'About your shop'**
  String get aboutYourShop;

  /// No description provided for @printedOnSlips.
  ///
  /// In en, this message translates to:
  /// **'Printed on your slips and PDFs'**
  String get printedOnSlips;

  /// No description provided for @shopName.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopName;

  /// No description provided for @shopPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Shop phone (optional)'**
  String get shopPhoneOptional;

  /// No description provided for @whatDoYouSell.
  ///
  /// In en, this message translates to:
  /// **'What do you sell?'**
  String get whatDoYouSell;

  /// No description provided for @shopTypeHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll add ready-made product categories for your shop type'**
  String get shopTypeHint;

  /// No description provided for @shopTypeGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get shopTypeGeneral;

  /// No description provided for @shopTypeWholesale.
  ///
  /// In en, this message translates to:
  /// **'Wholesale'**
  String get shopTypeWholesale;

  /// No description provided for @shopTypeMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get shopTypeMedical;

  /// No description provided for @shopTypeMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile shop'**
  String get shopTypeMobile;

  /// No description provided for @shopTypeBakery.
  ///
  /// In en, this message translates to:
  /// **'Bakery'**
  String get shopTypeBakery;

  /// No description provided for @shopTypeClothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get shopTypeClothes;

  /// No description provided for @shopTypeHardware.
  ///
  /// In en, this message translates to:
  /// **'Hardware'**
  String get shopTypeHardware;

  /// No description provided for @shopTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get shopTypeOther;

  /// No description provided for @defaultShopName.
  ///
  /// In en, this message translates to:
  /// **'My shop'**
  String get defaultShopName;

  /// No description provided for @keepLedgerSafe.
  ///
  /// In en, this message translates to:
  /// **'Keep your ledger safe'**
  String get keepLedgerSafe;

  /// No description provided for @bothOptional.
  ///
  /// In en, this message translates to:
  /// **'Both are optional. You can turn them on later.'**
  String get bothOptional;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockSub.
  ///
  /// In en, this message translates to:
  /// **'PIN or fingerprint to open Galla'**
  String get appLockSub;

  /// No description provided for @pinSet.
  ///
  /// In en, this message translates to:
  /// **'PIN set'**
  String get pinSet;

  /// No description provided for @driveBackup.
  ///
  /// In en, this message translates to:
  /// **'Google Drive backup'**
  String get driveBackup;

  /// No description provided for @driveBackupSub.
  ///
  /// In en, this message translates to:
  /// **'If your phone is lost, your ledger isn\'t'**
  String get driveBackupSub;

  /// No description provided for @connectGoogle.
  ///
  /// In en, this message translates to:
  /// **'Connect Google account'**
  String get connectGoogle;

  /// No description provided for @backupOwnDrive.
  ///
  /// In en, this message translates to:
  /// **'Backup goes to your own Drive. Galla never sees it.'**
  String get backupOwnDrive;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @addFirstCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add your first customer'**
  String get addFirstCustomer;

  /// No description provided for @addFirstCustomerSub.
  ///
  /// In en, this message translates to:
  /// **'The person who buys on credit from you most often'**
  String get addFirstCustomerSub;

  /// No description provided for @pickFromContacts.
  ///
  /// In en, this message translates to:
  /// **'Pick from phone contacts'**
  String get pickFromContacts;

  /// No description provided for @fastestWay.
  ///
  /// In en, this message translates to:
  /// **'Fastest way to start'**
  String get fastestWay;

  /// No description provided for @typeAName.
  ///
  /// In en, this message translates to:
  /// **'Type a name'**
  String get typeAName;

  /// No description provided for @nameAndNumber.
  ///
  /// In en, this message translates to:
  /// **'Name and number'**
  String get nameAndNumber;

  /// No description provided for @importFromExcel.
  ///
  /// In en, this message translates to:
  /// **'Import from Excel or another ledger app'**
  String get importFromExcel;

  /// No description provided for @bringOldRecord.
  ///
  /// In en, this message translates to:
  /// **'Bring your old record'**
  String get bringOldRecord;

  /// No description provided for @scanPaperPage.
  ///
  /// In en, this message translates to:
  /// **'Scan a page of your paper ledger'**
  String get scanPaperPage;

  /// No description provided for @suppliersToo.
  ///
  /// In en, this message translates to:
  /// **'Suppliers too? Add them from the Suppliers tab on Home.'**
  String get suppliersToo;

  /// No description provided for @doItLater.
  ///
  /// In en, this message translates to:
  /// **'I\'ll do it later'**
  String get doItLater;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get optional;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @myBusiness.
  ///
  /// In en, this message translates to:
  /// **'My business'**
  String get myBusiness;

  /// No description provided for @addBusiness.
  ///
  /// In en, this message translates to:
  /// **'Add another business'**
  String get addBusiness;

  /// No description provided for @remindersToday.
  ///
  /// In en, this message translates to:
  /// **'Reminders, {count} today'**
  String remindersToday(int count);

  /// No description provided for @youWillGet.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get'**
  String get youWillGet;

  /// No description provided for @youWillGive.
  ///
  /// In en, this message translates to:
  /// **'You\'ll give'**
  String get youWillGive;

  /// No description provided for @fromCustomers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{from 1 customer} other{from {count} customers}}'**
  String fromCustomers(int count);

  /// No description provided for @toSuppliers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{to 1 supplier} other{to {count} suppliers}}'**
  String toSuppliers(int count);

  /// No description provided for @overdue30.
  ///
  /// In en, this message translates to:
  /// **'{amount} overdue for 30+ days'**
  String overdue30(String amount);

  /// No description provided for @customersCount.
  ///
  /// In en, this message translates to:
  /// **'Customers · {count}'**
  String customersCount(int count);

  /// No description provided for @suppliersCount.
  ///
  /// In en, this message translates to:
  /// **'Suppliers · {count}'**
  String suppliersCount(int count);

  /// No description provided for @searchCustomer.
  ///
  /// In en, this message translates to:
  /// **'Search customer or phone'**
  String get searchCustomer;

  /// No description provided for @searchSupplier.
  ///
  /// In en, this message translates to:
  /// **'Search supplier or phone'**
  String get searchSupplier;

  /// No description provided for @filterAndSort.
  ///
  /// In en, this message translates to:
  /// **'Filter and sort'**
  String get filterAndSort;

  /// No description provided for @sortRecent.
  ///
  /// In en, this message translates to:
  /// **'Most recent'**
  String get sortRecent;

  /// No description provided for @sortHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest amount'**
  String get sortHighest;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get sortName;

  /// No description provided for @sortOldestDue.
  ///
  /// In en, this message translates to:
  /// **'Oldest due date'**
  String get sortOldestDue;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get filterAdvance;

  /// No description provided for @filterSettled.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get filterSettled;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @due.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// No description provided for @toPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get toPay;

  /// No description provided for @advance.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get advance;

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settled;

  /// No description provided for @lastGave.
  ///
  /// In en, this message translates to:
  /// **'Gave {amount}'**
  String lastGave(String amount);

  /// No description provided for @lastGot.
  ///
  /// In en, this message translates to:
  /// **'Got {amount}'**
  String lastGot(String amount);

  /// No description provided for @lastBought.
  ///
  /// In en, this message translates to:
  /// **'Bought {amount}'**
  String lastBought(String amount);

  /// No description provided for @lastPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String lastPaid(String amount);

  /// No description provided for @openingBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get openingBalance;

  /// No description provided for @noEntriesYet.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get noEntriesYet;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String daysAgo(int count);

  /// No description provided for @quickEntry.
  ///
  /// In en, this message translates to:
  /// **'Quick entry'**
  String get quickEntry;

  /// No description provided for @speakAnEntry.
  ///
  /// In en, this message translates to:
  /// **'Speak an entry'**
  String get speakAnEntry;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get addCustomer;

  /// No description provided for @addSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add supplier'**
  String get addSupplier;

  /// No description provided for @noCustomersYet.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomersYet;

  /// No description provided for @noSuppliersYet.
  ///
  /// In en, this message translates to:
  /// **'No suppliers yet'**
  String get noSuppliersYet;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search'**
  String get noMatches;

  /// No description provided for @addFirstPartyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add one, or use Quick entry.'**
  String get addFirstPartyHint;

  /// No description provided for @partyAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} is added'**
  String partyAdded(String name);

  /// No description provided for @homeTipBody.
  ///
  /// In en, this message translates to:
  /// **'Now write the first credit entry. It takes 3 taps.'**
  String get homeTipBody;

  /// No description provided for @homeTipSteps.
  ///
  /// In en, this message translates to:
  /// **'Tap Quick entry → type the amount → tap the name → tap You gave'**
  String get homeTipSteps;

  /// No description provided for @homeTipNoParty.
  ///
  /// In en, this message translates to:
  /// **'Your ledger is ready'**
  String get homeTipNoParty;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomer;

  /// No description provided for @editSupplier.
  ///
  /// In en, this message translates to:
  /// **'Edit supplier'**
  String get editSupplier;

  /// No description provided for @nameFillsItself.
  ///
  /// In en, this message translates to:
  /// **'Name and number fill in by themselves'**
  String get nameFillsItself;

  /// No description provided for @oldBalanceOptional.
  ///
  /// In en, this message translates to:
  /// **'Old balance (optional)'**
  String get oldBalanceOptional;

  /// No description provided for @theyOweYou.
  ///
  /// In en, this message translates to:
  /// **'They owe you'**
  String get theyOweYou;

  /// No description provided for @youOweThem.
  ///
  /// In en, this message translates to:
  /// **'You owe them'**
  String get youOweThem;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @limitWarnHint.
  ///
  /// In en, this message translates to:
  /// **'Galla warns you before giving more than this'**
  String get limitWarnHint;

  /// No description provided for @tag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get tag;

  /// No description provided for @tagRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get tagRegular;

  /// No description provided for @tagGoodPayer.
  ///
  /// In en, this message translates to:
  /// **'Good payer'**
  String get tagGoodPayer;

  /// No description provided for @tagLatePayer.
  ///
  /// In en, this message translates to:
  /// **'Late payer'**
  String get tagLatePayer;

  /// No description provided for @saveCustomer.
  ///
  /// In en, this message translates to:
  /// **'Save customer'**
  String get saveCustomer;

  /// No description provided for @saveSupplier.
  ///
  /// In en, this message translates to:
  /// **'Save supplier'**
  String get saveSupplier;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get enterName;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @contactNoNumber.
  ///
  /// In en, this message translates to:
  /// **'This contact has no phone number'**
  String get contactNoNumber;

  /// No description provided for @nameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in your list'**
  String nameAlreadyExists(String name);

  /// No description provided for @addAnyway.
  ///
  /// In en, this message translates to:
  /// **'Add anyway'**
  String get addAnyway;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesBody.
  ///
  /// In en, this message translates to:
  /// **'What you typed will be lost.'**
  String get discardChangesBody;

  /// No description provided for @partyWillGiveYou.
  ///
  /// In en, this message translates to:
  /// **'{name} will give you'**
  String partyWillGiveYou(String name);

  /// No description provided for @youWillGiveParty.
  ///
  /// In en, this message translates to:
  /// **'You\'ll give {name}'**
  String youWillGiveParty(String name);

  /// No description provided for @advanceFromParty.
  ///
  /// In en, this message translates to:
  /// **'Advance from {name}'**
  String advanceFromParty(String name);

  /// No description provided for @advancePaidToParty.
  ///
  /// In en, this message translates to:
  /// **'Advance paid to {name}'**
  String advancePaidToParty(String name);

  /// No description provided for @collectBy.
  ///
  /// In en, this message translates to:
  /// **'Collect by {date}'**
  String collectBy(String date);

  /// No description provided for @payBy.
  ///
  /// In en, this message translates to:
  /// **'Pay by {date}'**
  String payBy(String date);

  /// No description provided for @setCollectDate.
  ///
  /// In en, this message translates to:
  /// **'Set a collect-by date'**
  String get setCollectDate;

  /// No description provided for @setPayDate.
  ///
  /// In en, this message translates to:
  /// **'Set a pay-by date'**
  String get setPayDate;

  /// No description provided for @remind.
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get remind;

  /// No description provided for @statement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get statement;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @payLater.
  ///
  /// In en, this message translates to:
  /// **'Pay later'**
  String get payLater;

  /// No description provided for @scanBill.
  ///
  /// In en, this message translates to:
  /// **'Scan bill'**
  String get scanBill;

  /// No description provided for @entriesCol.
  ///
  /// In en, this message translates to:
  /// **'ENTRIES'**
  String get entriesCol;

  /// No description provided for @youGaveCol.
  ///
  /// In en, this message translates to:
  /// **'YOU GAVE'**
  String get youGaveCol;

  /// No description provided for @youGotCol.
  ///
  /// In en, this message translates to:
  /// **'YOU GOT'**
  String get youGotCol;

  /// No description provided for @boughtCol.
  ///
  /// In en, this message translates to:
  /// **'BOUGHT'**
  String get boughtCol;

  /// No description provided for @paidCol.
  ///
  /// In en, this message translates to:
  /// **'PAID'**
  String get paidCol;

  /// No description provided for @balanceShort.
  ///
  /// In en, this message translates to:
  /// **'Bal. {amount}'**
  String balanceShort(String amount);

  /// No description provided for @paymentVia.
  ///
  /// In en, this message translates to:
  /// **'Payment · {account}'**
  String paymentVia(String account);

  /// No description provided for @paidVia.
  ///
  /// In en, this message translates to:
  /// **'Paid · {account}'**
  String paidVia(String account);

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @billTag.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get billTag;

  /// No description provided for @detailsPending.
  ///
  /// In en, this message translates to:
  /// **'Details pending'**
  String get detailsPending;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @deletePartyTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deletePartyTitle(String name);

  /// No description provided for @deletePartyBody.
  ///
  /// In en, this message translates to:
  /// **'They leave your list. Their entries stay in your reports and history.'**
  String get deletePartyBody;

  /// No description provided for @noPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'No phone number saved'**
  String get noPhoneNumber;

  /// No description provided for @addPhone.
  ///
  /// In en, this message translates to:
  /// **'Add number'**
  String get addPhone;

  /// No description provided for @noEntriesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap You gave or You got below to write the first entry.'**
  String get noEntriesHint;

  /// No description provided for @removeDate.
  ///
  /// In en, this message translates to:
  /// **'Remove date'**
  String get removeDate;

  /// No description provided for @whatsappNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp is not installed'**
  String get whatsappNotInstalled;

  /// No description provided for @boughtMaal.
  ///
  /// In en, this message translates to:
  /// **'Bought goods'**
  String get boughtMaal;

  /// No description provided for @boughtThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Bought this month'**
  String get boughtThisMonth;

  /// No description provided for @gaveThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Given this month'**
  String get gaveThisMonth;

  /// No description provided for @showOlder.
  ///
  /// In en, this message translates to:
  /// **'Show older entries'**
  String get showOlder;

  /// No description provided for @youGaveTo.
  ///
  /// In en, this message translates to:
  /// **'You gave to {name}'**
  String youGaveTo(String name);

  /// No description provided for @youGotFrom.
  ///
  /// In en, this message translates to:
  /// **'You got from {name}'**
  String youGotFrom(String name);

  /// No description provided for @boughtFrom.
  ///
  /// In en, this message translates to:
  /// **'Bought from {name}'**
  String boughtFrom(String name);

  /// No description provided for @paidTo.
  ///
  /// In en, this message translates to:
  /// **'Paid to {name}'**
  String paidTo(String name);

  /// No description provided for @addsToTheirDue.
  ///
  /// In en, this message translates to:
  /// **'Adds to what they owe you'**
  String get addsToTheirDue;

  /// No description provided for @lowersTheirDue.
  ///
  /// In en, this message translates to:
  /// **'Lowers what they owe you'**
  String get lowersTheirDue;

  /// No description provided for @addsToYourDue.
  ///
  /// In en, this message translates to:
  /// **'Adds to what you owe'**
  String get addsToYourDue;

  /// No description provided for @lowersYourDue.
  ///
  /// In en, this message translates to:
  /// **'Lowers what you owe'**
  String get lowersYourDue;

  /// No description provided for @newBalanceDue.
  ///
  /// In en, this message translates to:
  /// **'New balance: {amount} due'**
  String newBalanceDue(String amount);

  /// No description provided for @newBalanceToPay.
  ///
  /// In en, this message translates to:
  /// **'New balance: {amount} to pay'**
  String newBalanceToPay(String amount);

  /// No description provided for @newBalanceAdvance.
  ///
  /// In en, this message translates to:
  /// **'New balance: {amount} advance'**
  String newBalanceAdvance(String amount);

  /// No description provided for @newBalanceSettled.
  ///
  /// In en, this message translates to:
  /// **'New balance: settled'**
  String get newBalanceSettled;

  /// No description provided for @itemsOrNote.
  ///
  /// In en, this message translates to:
  /// **'Items or note'**
  String get itemsOrNote;

  /// No description provided for @todayWithDate.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String todayWithDate(String date);

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @viaAccount.
  ///
  /// In en, this message translates to:
  /// **'Via {account}'**
  String viaAccount(String account);

  /// No description provided for @paidViaTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid via'**
  String get paidViaTitle;

  /// No description provided for @saveEntry.
  ///
  /// In en, this message translates to:
  /// **'Save entry'**
  String get saveEntry;

  /// No description provided for @entrySaved.
  ///
  /// In en, this message translates to:
  /// **'Entry saved'**
  String get entrySaved;

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get enterAmount;

  /// No description provided for @alreadyDue.
  ///
  /// In en, this message translates to:
  /// **'Already due'**
  String get alreadyDue;

  /// No description provided for @thisEntry.
  ///
  /// In en, this message translates to:
  /// **'This entry'**
  String get thisEntry;

  /// No description provided for @newBalance.
  ///
  /// In en, this message translates to:
  /// **'New balance'**
  String get newBalance;

  /// No description provided for @theirLimit.
  ///
  /// In en, this message translates to:
  /// **'Their limit'**
  String get theirLimit;

  /// No description provided for @giveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Give anyway'**
  String get giveAnyway;

  /// No description provided for @askToPayFirst.
  ///
  /// In en, this message translates to:
  /// **'Ask to pay first'**
  String get askToPayFirst;

  /// No description provided for @giveOnlyUpTo.
  ///
  /// In en, this message translates to:
  /// **'Give only {amount} (up to limit)'**
  String giveOnlyUpTo(String amount);

  /// No description provided for @lastPaymentDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Last payment today.} =1{Last payment yesterday.} other{Last payment {days} days ago.}}'**
  String lastPaymentDaysAgo(int days);

  /// No description provided for @noPaymentYet.
  ///
  /// In en, this message translates to:
  /// **'No payment from them yet.'**
  String get noPaymentYet;

  /// No description provided for @reminderMessage.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, your balance at {shop} is {amount}. Please pay when you can. Thank you.'**
  String reminderMessage(String name, String shop, String amount);

  /// No description provided for @quickEntryHint.
  ///
  /// In en, this message translates to:
  /// **'Amount → who → Gave or Got'**
  String get quickEntryHint;

  /// No description provided for @toName.
  ///
  /// In en, this message translates to:
  /// **'to {name}'**
  String toName(String name);

  /// No description provided for @recentCustomers.
  ///
  /// In en, this message translates to:
  /// **'RECENT CUSTOMERS'**
  String get recentCustomers;

  /// No description provided for @recentSuppliers.
  ///
  /// In en, this message translates to:
  /// **'RECENT SUPPLIERS'**
  String get recentSuppliers;

  /// No description provided for @newParty.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newParty;

  /// No description provided for @findOrAdd.
  ///
  /// In en, this message translates to:
  /// **'Find or add'**
  String get findOrAdd;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @pickAName.
  ///
  /// In en, this message translates to:
  /// **'Tap a name first'**
  String get pickAName;

  /// No description provided for @addNamed.
  ///
  /// In en, this message translates to:
  /// **'Add \"{name}\"'**
  String addNamed(String name);

  /// No description provided for @amountUdhaar.
  ///
  /// In en, this message translates to:
  /// **'{amount} · credit'**
  String amountUdhaar(String amount);

  /// No description provided for @amountPayment.
  ///
  /// In en, this message translates to:
  /// **'{amount} · payment'**
  String amountPayment(String amount);

  /// No description provided for @amountPurchase.
  ///
  /// In en, this message translates to:
  /// **'{amount} · purchase'**
  String amountPurchase(String amount);

  /// No description provided for @purchaseSaved.
  ///
  /// In en, this message translates to:
  /// **'Purchase saved'**
  String get purchaseSaved;

  /// No description provided for @paymentReceived.
  ///
  /// In en, this message translates to:
  /// **'Payment received!'**
  String get paymentReceived;

  /// No description provided for @paymentSaved.
  ///
  /// In en, this message translates to:
  /// **'Payment saved'**
  String get paymentSaved;

  /// No description provided for @writtenInLedger.
  ///
  /// In en, this message translates to:
  /// **'{amount} written in {name}\'s ledger'**
  String writtenInLedger(String amount, String name);

  /// No description provided for @partyPaidAmount.
  ///
  /// In en, this message translates to:
  /// **'{name} paid {amount}'**
  String partyPaidAmount(String name, String amount);

  /// No description provided for @youPaidAmount.
  ///
  /// In en, this message translates to:
  /// **'You paid {amount} to {name}'**
  String youPaidAmount(String name, String amount);

  /// No description provided for @balanceLeft.
  ///
  /// In en, this message translates to:
  /// **'Balance left'**
  String get balanceLeft;

  /// No description provided for @pleasePayBy.
  ///
  /// In en, this message translates to:
  /// **'Please pay by'**
  String get pleasePayBy;

  /// No description provided for @addedTo.
  ///
  /// In en, this message translates to:
  /// **'Added to'**
  String get addedTo;

  /// No description provided for @takenFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get takenFrom;

  /// No description provided for @sendSlipTo.
  ///
  /// In en, this message translates to:
  /// **'Send slip to {name} on WhatsApp'**
  String sendSlipTo(String name);

  /// No description provided for @sendThankYouSlip.
  ///
  /// In en, this message translates to:
  /// **'Send thank-you slip'**
  String get sendThankYouSlip;

  /// No description provided for @addAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another'**
  String get addAnother;

  /// No description provided for @closesByItself.
  ///
  /// In en, this message translates to:
  /// **'Closes by itself in 3 s · tap anywhere to continue'**
  String get closesByItself;

  /// No description provided for @amountSaved.
  ///
  /// In en, this message translates to:
  /// **'✓ {amount} saved'**
  String amountSaved(String amount);

  /// No description provided for @entryRemoved.
  ///
  /// In en, this message translates to:
  /// **'Entry removed'**
  String get entryRemoved;

  /// No description provided for @slipText.
  ///
  /// In en, this message translates to:
  /// **'{shop}: {what} {amount}. Balance: {balance}.'**
  String slipText(String shop, String what, String amount, String balance);

  /// No description provided for @creditCaps.
  ///
  /// In en, this message translates to:
  /// **'CREDIT'**
  String get creditCaps;

  /// No description provided for @paymentCaps.
  ///
  /// In en, this message translates to:
  /// **'PAYMENT'**
  String get paymentCaps;

  /// No description provided for @openingCaps.
  ///
  /// In en, this message translates to:
  /// **'OPENING BALANCE'**
  String get openingCaps;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @dueBy.
  ///
  /// In en, this message translates to:
  /// **'Due by'**
  String get dueBy;

  /// No description provided for @billPhoto.
  ///
  /// In en, this message translates to:
  /// **'Bill photo'**
  String get billPhoto;

  /// No description provided for @photoAttached.
  ///
  /// In en, this message translates to:
  /// **'1 photo attached'**
  String get photoAttached;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @editedTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Edited once} other{Edited {count} times}}'**
  String editedTimes(int count);

  /// No description provided for @amountWas.
  ///
  /// In en, this message translates to:
  /// **'amount was {amount}'**
  String amountWas(String amount);

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @shareSlip.
  ///
  /// In en, this message translates to:
  /// **'Share slip'**
  String get shareSlip;

  /// No description provided for @move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {name}'**
  String movedTo(String name);

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @was.
  ///
  /// In en, this message translates to:
  /// **'was'**
  String get was;

  /// No description provided for @partysBalance.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s balance'**
  String partysBalance(String name);

  /// No description provided for @sendUpdatedSlip.
  ///
  /// In en, this message translates to:
  /// **'Send updated slip to {name}'**
  String sendUpdatedSlip(String name);

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get changesSaved;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteEntryTitle;

  /// No description provided for @balanceNowOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s balance now'**
  String balanceNowOf(String name);

  /// No description provided for @afterDelete.
  ///
  /// In en, this message translates to:
  /// **'After delete'**
  String get afterDelete;

  /// No description provided for @goesToTrash.
  ///
  /// In en, this message translates to:
  /// **'It goes to Trash for 30 days. Undo any time.'**
  String get goesToTrash;

  /// No description provided for @pinNeededToDelete.
  ///
  /// In en, this message translates to:
  /// **'Your PIN is needed to delete (App lock is on).'**
  String get pinNeededToDelete;

  /// No description provided for @entryDeletedBalance.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted · {name}\'s balance is now {amount}'**
  String entryDeletedBalance(String name, String amount);

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get entryDeleted;

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// No description provided for @trashSub.
  ///
  /// In en, this message translates to:
  /// **'Kept for 30 days, then removed for good'**
  String get trashSub;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{removed today} =1{1 day left} other{{count} days left}}'**
  String daysLeft(int count);

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @entryRestored.
  ///
  /// In en, this message translates to:
  /// **'Entry restored'**
  String get entryRestored;

  /// No description provided for @trashEmpty.
  ///
  /// In en, this message translates to:
  /// **'Trash is empty'**
  String get trashEmpty;

  /// No description provided for @editHistory.
  ///
  /// In en, this message translates to:
  /// **'Edit history'**
  String get editHistory;

  /// No description provided for @currentAmount.
  ///
  /// In en, this message translates to:
  /// **'Current amount'**
  String get currentAmount;

  /// No description provided for @changedTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not changed · every change is kept} =1{Changed once · every change is kept} other{Changed {count} times · every change is kept}}'**
  String changedTimes(int count);

  /// No description provided for @logCaps.
  ///
  /// In en, this message translates to:
  /// **'LOG'**
  String get logCaps;

  /// No description provided for @amountChanged.
  ///
  /// In en, this message translates to:
  /// **'Amount changed'**
  String get amountChanged;

  /// No description provided for @noteChanged.
  ///
  /// In en, this message translates to:
  /// **'Note changed'**
  String get noteChanged;

  /// No description provided for @dateChanged.
  ///
  /// In en, this message translates to:
  /// **'Date changed'**
  String get dateChanged;

  /// No description provided for @typeChanged.
  ///
  /// In en, this message translates to:
  /// **'Type changed'**
  String get typeChanged;

  /// No description provided for @dueChanged.
  ///
  /// In en, this message translates to:
  /// **'Due date changed'**
  String get dueChanged;

  /// No description provided for @partyChanged.
  ///
  /// In en, this message translates to:
  /// **'Moved to another name'**
  String get partyChanged;

  /// No description provided for @accountChanged.
  ///
  /// In en, this message translates to:
  /// **'Account changed'**
  String get accountChanged;

  /// No description provided for @photoAdded.
  ///
  /// In en, this message translates to:
  /// **'Bill photo added'**
  String get photoAdded;

  /// No description provided for @detailsChanged.
  ///
  /// In en, this message translates to:
  /// **'Details updated'**
  String get detailsChanged;

  /// No description provided for @movedToTrashLog.
  ///
  /// In en, this message translates to:
  /// **'Moved to Trash'**
  String get movedToTrashLog;

  /// No description provided for @restoredLog.
  ///
  /// In en, this message translates to:
  /// **'Restored from Trash'**
  String get restoredLog;

  /// No description provided for @entryCreated.
  ///
  /// In en, this message translates to:
  /// **'Entry created'**
  String get entryCreated;

  /// No description provided for @onThisPhone.
  ///
  /// In en, this message translates to:
  /// **'on this phone'**
  String get onThisPhone;

  /// No description provided for @editLogInStatement.
  ///
  /// In en, this message translates to:
  /// **'The edit log is also printed at the end of {name}\'s statement PDF.'**
  String editLogInStatement(String name);

  /// No description provided for @restoreAmount.
  ///
  /// In en, this message translates to:
  /// **'Restore {amount}'**
  String restoreAmount(String amount);

  /// No description provided for @sourceQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick entry'**
  String get sourceQuick;

  /// No description provided for @sourceVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice entry'**
  String get sourceVoice;

  /// No description provided for @sourceScan.
  ///
  /// In en, this message translates to:
  /// **'Scanned bill'**
  String get sourceScan;

  /// No description provided for @sourceManual.
  ///
  /// In en, this message translates to:
  /// **'Added by hand'**
  String get sourceManual;

  /// No description provided for @sourceImport.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get sourceImport;

  /// No description provided for @sourceList.
  ///
  /// In en, this message translates to:
  /// **'Product list'**
  String get sourceList;

  /// No description provided for @bankAndWallets.
  ///
  /// In en, this message translates to:
  /// **'Bank & wallets'**
  String get bankAndWallets;

  /// No description provided for @whereMoneyIs.
  ///
  /// In en, this message translates to:
  /// **'Where your money is right now'**
  String get whereMoneyIs;

  /// No description provided for @totalMoney.
  ///
  /// In en, this message translates to:
  /// **'Total money'**
  String get totalMoney;

  /// No description provided for @cashBankWallets.
  ///
  /// In en, this message translates to:
  /// **'Cash + bank + wallets'**
  String get cashBankWallets;

  /// No description provided for @todaysMoves.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S MOVES'**
  String get todaysMoves;

  /// No description provided for @noMovesToday.
  ///
  /// In en, this message translates to:
  /// **'No money moved today'**
  String get noMovesToday;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccount;

  /// No description provided for @moveMoney.
  ///
  /// In en, this message translates to:
  /// **'Move money'**
  String get moveMoney;

  /// No description provided for @cashBankWalletSub.
  ///
  /// In en, this message translates to:
  /// **'Cash, bank or mobile wallet'**
  String get cashBankWalletSub;

  /// No description provided for @typeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get typeCash;

  /// No description provided for @typeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get typeBank;

  /// No description provided for @typeWallet.
  ///
  /// In en, this message translates to:
  /// **'Mobile wallet'**
  String get typeWallet;

  /// No description provided for @typeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get typeOther;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @moreBanks.
  ///
  /// In en, this message translates to:
  /// **'More banks'**
  String get moreBanks;

  /// No description provided for @typeBankName.
  ///
  /// In en, this message translates to:
  /// **'Type the bank name'**
  String get typeBankName;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountName;

  /// No description provided for @last4.
  ///
  /// In en, this message translates to:
  /// **'Last 4 digits'**
  String get last4;

  /// No description provided for @moneyInItNow.
  ///
  /// In en, this message translates to:
  /// **'Money in it right now'**
  String get moneyInItNow;

  /// No description provided for @asOf.
  ///
  /// In en, this message translates to:
  /// **'As of {date}'**
  String asOf(String date);

  /// No description provided for @showOnSlips.
  ///
  /// In en, this message translates to:
  /// **'Show on slips for payment'**
  String get showOnSlips;

  /// No description provided for @slipPreview.
  ///
  /// In en, this message translates to:
  /// **'Customers see \"Pay to {text}\"'**
  String slipPreview(String text);

  /// No description provided for @openingNotIncome.
  ///
  /// In en, this message translates to:
  /// **'Opening balance is not counted as income or profit.'**
  String get openingNotIncome;

  /// No description provided for @saveAccount.
  ///
  /// In en, this message translates to:
  /// **'Save account'**
  String get saveAccount;

  /// No description provided for @currentAccount.
  ///
  /// In en, this message translates to:
  /// **'Current account'**
  String get currentAccount;

  /// No description provided for @cashInGallaSub.
  ///
  /// In en, this message translates to:
  /// **'Cash in your galla'**
  String get cashInGallaSub;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @inThisMonth.
  ///
  /// In en, this message translates to:
  /// **'In this month'**
  String get inThisMonth;

  /// No description provided for @outThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Out this month'**
  String get outThisMonth;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get deposit;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @thisMonthCaps.
  ///
  /// In en, this message translates to:
  /// **'THIS MONTH'**
  String get thisMonthCaps;

  /// No description provided for @earlierCaps.
  ///
  /// In en, this message translates to:
  /// **'EARLIER'**
  String get earlierCaps;

  /// No description provided for @movedFromAccount.
  ///
  /// In en, this message translates to:
  /// **'Moved from {name}'**
  String movedFromAccount(String name);

  /// No description provided for @movedToAccount.
  ///
  /// In en, this message translates to:
  /// **'Moved to {name}'**
  String movedToAccount(String name);

  /// No description provided for @partyPaid.
  ///
  /// In en, this message translates to:
  /// **'{name} paid'**
  String partyPaid(String name);

  /// No description provided for @paidParty.
  ///
  /// In en, this message translates to:
  /// **'Paid {name}'**
  String paidParty(String name);

  /// No description provided for @cashIn.
  ///
  /// In en, this message translates to:
  /// **'Cash in'**
  String get cashIn;

  /// No description provided for @cashOut.
  ///
  /// In en, this message translates to:
  /// **'Cash out'**
  String get cashOut;

  /// No description provided for @cashSale.
  ///
  /// In en, this message translates to:
  /// **'Cash sale'**
  String get cashSale;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @feeAmount.
  ///
  /// In en, this message translates to:
  /// **'fee {amount}'**
  String feeAmount(String amount);

  /// No description provided for @noAccountEntries.
  ///
  /// In en, this message translates to:
  /// **'No money in or out yet'**
  String get noAccountEntries;

  /// No description provided for @moveMoneySub.
  ///
  /// In en, this message translates to:
  /// **'Between your cash, banks and wallets'**
  String get moveMoneySub;

  /// No description provided for @cashToBank.
  ///
  /// In en, this message translates to:
  /// **'Cash → Bank'**
  String get cashToBank;

  /// No description provided for @bankToCash.
  ///
  /// In en, this message translates to:
  /// **'Bank → Cash'**
  String get bankToCash;

  /// No description provided for @bankToBank.
  ///
  /// In en, this message translates to:
  /// **'Bank → Bank / Wallet'**
  String get bankToBank;

  /// No description provided for @fromCaps.
  ///
  /// In en, this message translates to:
  /// **'FROM'**
  String get fromCaps;

  /// No description provided for @toCaps.
  ///
  /// In en, this message translates to:
  /// **'TO'**
  String get toCaps;

  /// No description provided for @bankFeeOptional.
  ///
  /// In en, this message translates to:
  /// **'Bank fee (optional)'**
  String get bankFeeOptional;

  /// No description provided for @totalStays.
  ///
  /// In en, this message translates to:
  /// **'Total money stays {amount}. A move is not income or expense.'**
  String totalStays(String amount);

  /// No description provided for @feeIsExpense.
  ///
  /// In en, this message translates to:
  /// **'The fee {amount} is saved as a shop expense (Bank charges). The move itself is not income or expense.'**
  String feeIsExpense(String amount);

  /// No description provided for @moveAmount.
  ///
  /// In en, this message translates to:
  /// **'Move {amount}'**
  String moveAmount(String amount);

  /// No description provided for @chooseAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose account'**
  String get chooseAccount;

  /// No description provided for @addBankFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a bank or wallet first'**
  String get addBankFirst;

  /// No description provided for @moneyMoved.
  ///
  /// In en, this message translates to:
  /// **'Money moved'**
  String get moneyMoved;

  /// No description provided for @pickTwoAccounts.
  ///
  /// In en, this message translates to:
  /// **'Pick two different accounts'**
  String get pickTwoAccounts;

  /// No description provided for @onlyHas.
  ///
  /// In en, this message translates to:
  /// **'{name} has only {amount}'**
  String onlyHas(String name, String amount);

  /// No description provided for @dailyCash.
  ///
  /// In en, this message translates to:
  /// **'Daily cash'**
  String get dailyCash;

  /// No description provided for @shopExpenses.
  ///
  /// In en, this message translates to:
  /// **'Shop expenses'**
  String get shopExpenses;

  /// No description provided for @cashInHand.
  ///
  /// In en, this message translates to:
  /// **'Cash in hand'**
  String get cashInHand;

  /// No description provided for @cashAtDayEnd.
  ///
  /// In en, this message translates to:
  /// **'Cash at day end'**
  String get cashAtDayEnd;

  /// No description provided for @inToday.
  ///
  /// In en, this message translates to:
  /// **'In today'**
  String get inToday;

  /// No description provided for @outToday.
  ///
  /// In en, this message translates to:
  /// **'Out today'**
  String get outToday;

  /// No description provided for @inThatDay.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get inThatDay;

  /// No description provided for @outThatDay.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get outThatDay;

  /// No description provided for @entriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries} =1{1 entry} other{{count} entries}}'**
  String entriesCount(int count);

  /// No description provided for @openingAmount.
  ///
  /// In en, this message translates to:
  /// **'Opening {amount}'**
  String openingAmount(String amount);

  /// No description provided for @noCashToday.
  ///
  /// In en, this message translates to:
  /// **'No cash in or out on this day. Tap Cash in after a sale.'**
  String get noCashToday;

  /// No description provided for @cashInSaved.
  ///
  /// In en, this message translates to:
  /// **'Cash in saved'**
  String get cashInSaved;

  /// No description provided for @cashOutSaved.
  ///
  /// In en, this message translates to:
  /// **'Cash out saved'**
  String get cashOutSaved;

  /// No description provided for @saleSaved.
  ///
  /// In en, this message translates to:
  /// **'Sale saved'**
  String get saleSaved;

  /// No description provided for @expenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get expenseSaved;

  /// No description provided for @cashAmountIn.
  ///
  /// In en, this message translates to:
  /// **'{amount} into {account}'**
  String cashAmountIn(String amount, String account);

  /// No description provided for @cashAmountOut.
  ///
  /// In en, this message translates to:
  /// **'{amount} from {account}'**
  String cashAmountOut(String amount, String account);

  /// No description provided for @whatFor.
  ///
  /// In en, this message translates to:
  /// **'What for? (optional)'**
  String get whatFor;

  /// No description provided for @cashSaleSub.
  ///
  /// In en, this message translates to:
  /// **'Counts in sales and profit'**
  String get cashSaleSub;

  /// No description provided for @cashInHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Owner put money in'**
  String get cashInHint;

  /// No description provided for @cashOutHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tea for staff'**
  String get cashOutHint;

  /// No description provided for @cashInHandNow.
  ///
  /// In en, this message translates to:
  /// **'Cash in hand now'**
  String get cashInHandNow;

  /// No description provided for @expensesComing.
  ///
  /// In en, this message translates to:
  /// **'Shop expenses arrive in the next update.'**
  String get expensesComing;

  /// No description provided for @catRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get catRent;

  /// No description provided for @catElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get catElectricity;

  /// No description provided for @catGas.
  ///
  /// In en, this message translates to:
  /// **'Gas'**
  String get catGas;

  /// No description provided for @catSalary.
  ///
  /// In en, this message translates to:
  /// **'Staff salary'**
  String get catSalary;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catSupplies.
  ///
  /// In en, this message translates to:
  /// **'Shop supplies'**
  String get catSupplies;

  /// No description provided for @catTea.
  ///
  /// In en, this message translates to:
  /// **'Tea & food'**
  String get catTea;

  /// No description provided for @catBankCharges.
  ///
  /// In en, this message translates to:
  /// **'Bank charges'**
  String get catBankCharges;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @spentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get spentThisMonth;

  /// No description provided for @spentIn.
  ///
  /// In en, this message translates to:
  /// **'Spent in {month}'**
  String spentIn(String month);

  /// No description provided for @monthAmount.
  ///
  /// In en, this message translates to:
  /// **'{month}: {amount}'**
  String monthAmount(String month, String amount);

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @categoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Repairs'**
  String get categoryNameHint;

  /// No description provided for @billsComingUp.
  ///
  /// In en, this message translates to:
  /// **'BILLS COMING UP'**
  String get billsComingUp;

  /// No description provided for @noBills.
  ///
  /// In en, this message translates to:
  /// **'No bills coming up. Add rent, electricity or internet to be reminded.'**
  String get noBills;

  /// No description provided for @addBill.
  ///
  /// In en, this message translates to:
  /// **'Add bill'**
  String get addBill;

  /// No description provided for @billName.
  ///
  /// In en, this message translates to:
  /// **'Bill name'**
  String get billName;

  /// No description provided for @billNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Electricity bill'**
  String get billNameHint;

  /// No description provided for @everyMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get everyMonth;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @noExpensesMonth.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this month'**
  String get noExpensesMonth;

  /// No description provided for @billSaved.
  ///
  /// In en, this message translates to:
  /// **'Bill saved'**
  String get billSaved;

  /// No description provided for @billOverdue.
  ///
  /// In en, this message translates to:
  /// **'Was due {date}'**
  String billOverdue(String date);

  /// No description provided for @removeBill.
  ///
  /// In en, this message translates to:
  /// **'Remove bill'**
  String get removeBill;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get chooseCategory;

  /// No description provided for @slipCreditEntry.
  ///
  /// In en, this message translates to:
  /// **'CREDIT ENTRY'**
  String get slipCreditEntry;

  /// No description provided for @slipPaymentReceived.
  ///
  /// In en, this message translates to:
  /// **'PAYMENT RECEIVED'**
  String get slipPaymentReceived;

  /// No description provided for @slipPurchase.
  ///
  /// In en, this message translates to:
  /// **'PURCHASE'**
  String get slipPurchase;

  /// No description provided for @slipPaymentMade.
  ///
  /// In en, this message translates to:
  /// **'PAYMENT MADE'**
  String get slipPaymentMade;

  /// No description provided for @slipOpening.
  ///
  /// In en, this message translates to:
  /// **'OLD BALANCE'**
  String get slipOpening;

  /// No description provided for @previousBalance.
  ///
  /// In en, this message translates to:
  /// **'Previous balance'**
  String get previousBalance;

  /// No description provided for @totalDueNow.
  ///
  /// In en, this message translates to:
  /// **'Total due now'**
  String get totalDueNow;

  /// No description provided for @balanceNow.
  ///
  /// In en, this message translates to:
  /// **'Balance now'**
  String get balanceNow;

  /// No description provided for @advanceNow.
  ///
  /// In en, this message translates to:
  /// **'Advance with us'**
  String get advanceNow;

  /// No description provided for @allSettled.
  ///
  /// In en, this message translates to:
  /// **'All settled'**
  String get allSettled;

  /// No description provided for @scanToPay.
  ///
  /// In en, this message translates to:
  /// **'Scan to pay'**
  String get scanToPay;

  /// No description provided for @payVia.
  ///
  /// In en, this message translates to:
  /// **'Pay via {accounts}'**
  String payVia(String accounts);

  /// No description provided for @entryNo.
  ///
  /// In en, this message translates to:
  /// **'Entry #{no}'**
  String entryNo(String no);

  /// No description provided for @shareThisEntry.
  ///
  /// In en, this message translates to:
  /// **'Share this entry'**
  String get shareThisEntry;

  /// No description provided for @whatsappDirect.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp {name} directly'**
  String whatsappDirect(String name);

  /// No description provided for @whatsappDirectSub.
  ///
  /// In en, this message translates to:
  /// **'Opens {name}\'s chat with this slip attached'**
  String whatsappDirectSub(String name);

  /// No description provided for @whatsappNoPhoneSub.
  ///
  /// In en, this message translates to:
  /// **'Add a mobile number to send it straight to their chat'**
  String get whatsappNoPhoneSub;

  /// No description provided for @otherApps.
  ///
  /// In en, this message translates to:
  /// **'Other apps'**
  String get otherApps;

  /// No description provided for @saveImage.
  ///
  /// In en, this message translates to:
  /// **'Save image'**
  String get saveImage;

  /// No description provided for @pdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get pdf;

  /// No description provided for @smsText.
  ///
  /// In en, this message translates to:
  /// **'SMS text'**
  String get smsText;

  /// No description provided for @savedCopy.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedCopy;

  /// No description provided for @sendSlipOnWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Send slip on WhatsApp'**
  String get sendSlipOnWhatsapp;

  /// No description provided for @sentToOtherApps.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp not found. Choose an app to send it.'**
  String get sentToOtherApps;

  /// No description provided for @statementPdf.
  ///
  /// In en, this message translates to:
  /// **'Statement PDF'**
  String get statementPdf;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @last3Months.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get last3Months;

  /// No description provided for @customRange.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customRange;

  /// No description provided for @accountStatement.
  ///
  /// In en, this message translates to:
  /// **'Account statement'**
  String get accountStatement;

  /// No description provided for @openingCol.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get openingCol;

  /// No description provided for @gaveGotCol.
  ///
  /// In en, this message translates to:
  /// **'Gave / Got'**
  String get gaveGotCol;

  /// No description provided for @boughtPaidCol.
  ///
  /// In en, this message translates to:
  /// **'Bought / Paid'**
  String get boughtPaidCol;

  /// No description provided for @dueNow.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get dueNow;

  /// No description provided for @youOweNow.
  ///
  /// In en, this message translates to:
  /// **'You owe now'**
  String get youOweNow;

  /// No description provided for @detailsCol.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsCol;

  /// No description provided for @gaveCol.
  ///
  /// In en, this message translates to:
  /// **'Gave'**
  String get gaveCol;

  /// No description provided for @gotCol.
  ///
  /// In en, this message translates to:
  /// **'Got'**
  String get gotCol;

  /// No description provided for @openingBalanceRow.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get openingBalanceRow;

  /// No description provided for @payNoteDateVia.
  ///
  /// In en, this message translates to:
  /// **'Please pay {amount} by {date} via {accounts} or at the shop.'**
  String payNoteDateVia(String amount, String date, String accounts);

  /// No description provided for @payNoteDate.
  ///
  /// In en, this message translates to:
  /// **'Please pay {amount} by {date}.'**
  String payNoteDate(String amount, String date);

  /// No description provided for @payNoteVia.
  ///
  /// In en, this message translates to:
  /// **'Please pay {amount} via {accounts} or at the shop.'**
  String payNoteVia(String amount, String accounts);

  /// No description provided for @payNote.
  ///
  /// In en, this message translates to:
  /// **'Please pay {amount} at your earliest.'**
  String payNote(String amount);

  /// No description provided for @pageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages} · Made with Galla'**
  String pageOf(int page, int pages);

  /// No description provided for @includeBillPhotos.
  ///
  /// In en, this message translates to:
  /// **'Include bill photos'**
  String get includeBillPhotos;

  /// No description provided for @savePdf.
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get savePdf;

  /// No description provided for @shareOtherApps.
  ///
  /// In en, this message translates to:
  /// **'Share to other apps'**
  String get shareOtherApps;

  /// No description provided for @whatsappName.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp {name}'**
  String whatsappName(String name);

  /// No description provided for @billPhotos.
  ///
  /// In en, this message translates to:
  /// **'Bill photos'**
  String get billPhotos;

  /// No description provided for @editLog.
  ///
  /// In en, this message translates to:
  /// **'Changes after saving'**
  String get editLog;

  /// No description provided for @noEntriesInRange.
  ///
  /// In en, this message translates to:
  /// **'No entries in these dates'**
  String get noEntriesInRange;

  /// No description provided for @statementMessage.
  ///
  /// In en, this message translates to:
  /// **'{shop}: your statement, {period}. Balance: {balance}.'**
  String statementMessage(String shop, String period, String balance);

  /// No description provided for @stmtBoughtCol.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get stmtBoughtCol;

  /// No description provided for @stmtPaidCol.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get stmtPaidCol;

  /// No description provided for @paymentReminder.
  ///
  /// In en, this message translates to:
  /// **'Payment reminder'**
  String get paymentReminder;

  /// No description provided for @reminderTo.
  ///
  /// In en, this message translates to:
  /// **'To {name} · {amount} due'**
  String reminderTo(String name, String amount);

  /// No description provided for @messagePreview.
  ///
  /// In en, this message translates to:
  /// **'Message preview'**
  String get messagePreview;

  /// No description provided for @reminderGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello {name},'**
  String reminderGreeting(String name);

  /// No description provided for @reminderBalanceDue.
  ///
  /// In en, this message translates to:
  /// **'Your balance at {shop} is {amount}, due on {date}.'**
  String reminderBalanceDue(String shop, String amount, String date);

  /// No description provided for @reminderBalance.
  ///
  /// In en, this message translates to:
  /// **'Your balance at {shop} is {amount}.'**
  String reminderBalance(String shop, String amount);

  /// No description provided for @reminderPayVia.
  ///
  /// In en, this message translates to:
  /// **'Pay by {accounts}, or at the shop.'**
  String reminderPayVia(String accounts);

  /// No description provided for @reminderPayShop.
  ///
  /// In en, this message translates to:
  /// **'Please pay at the shop when you can.'**
  String get reminderPayShop;

  /// No description provided for @statementAttached.
  ///
  /// In en, this message translates to:
  /// **'Statement attached (PDF).'**
  String get statementAttached;

  /// No description provided for @sentWithGalla.
  ///
  /// In en, this message translates to:
  /// **'Sent with Galla'**
  String get sentWithGalla;

  /// No description provided for @setDate.
  ///
  /// In en, this message translates to:
  /// **'Set date'**
  String get setDate;

  /// No description provided for @remindMeToCollect.
  ///
  /// In en, this message translates to:
  /// **'Remind me to collect'**
  String get remindMeToCollect;

  /// No description provided for @everySaturdayUntilPaid.
  ///
  /// In en, this message translates to:
  /// **'Every Saturday until paid'**
  String get everySaturdayUntilPaid;

  /// No description provided for @attachPdfStatement.
  ///
  /// In en, this message translates to:
  /// **'Attach PDF statement'**
  String get attachPdfStatement;

  /// No description provided for @last30DaysEntries.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days of entries'**
  String get last30DaysEntries;

  /// No description provided for @sms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get sms;

  /// No description provided for @sendOnWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get sendOnWhatsapp;

  /// No description provided for @nothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due right now'**
  String get nothingDue;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @phoneAlertAt.
  ///
  /// In en, this message translates to:
  /// **'Phone alert at {time} each day'**
  String phoneAlertAt(String time);

  /// No description provided for @phoneAlertOff.
  ///
  /// In en, this message translates to:
  /// **'Phone alerts are off'**
  String get phoneAlertOff;

  /// No description provided for @reminderSettings.
  ///
  /// In en, this message translates to:
  /// **'Reminder settings'**
  String get reminderSettings;

  /// No description provided for @filterCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get filterCollect;

  /// No description provided for @filterPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get filterPay;

  /// No description provided for @filterBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get filterBills;

  /// No description provided for @filterTodo.
  ///
  /// In en, this message translates to:
  /// **'To-do'**
  String get filterTodo;

  /// No description provided for @todaySection.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String todaySection(String date);

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @laterSection.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get laterSection;

  /// No description provided for @collectFrom.
  ///
  /// In en, this message translates to:
  /// **'Collect from {name}'**
  String collectFrom(String name);

  /// No description provided for @payTo.
  ///
  /// In en, this message translates to:
  /// **'Pay {name}'**
  String payTo(String name);

  /// No description provided for @promisedToday.
  ///
  /// In en, this message translates to:
  /// **'Promised today'**
  String get promisedToday;

  /// No description provided for @promisedOn.
  ///
  /// In en, this message translates to:
  /// **'Promised {date}'**
  String promisedOn(String date);

  /// No description provided for @overdueSince.
  ///
  /// In en, this message translates to:
  /// **'Overdue · {date}'**
  String overdueSince(String date);

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @everyWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get everyWeek;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get markDone;

  /// No description provided for @markedDone.
  ///
  /// In en, this message translates to:
  /// **'Marked done'**
  String get markedDone;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get addReminder;

  /// No description provided for @noReminders.
  ///
  /// In en, this message translates to:
  /// **'Nothing to remind you about. Add a reminder, or set a collect-by date on a customer.'**
  String get noReminders;

  /// No description provided for @reminderWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get reminderWho;

  /// No description provided for @chooseParty.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get chooseParty;

  /// No description provided for @whatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get whatToDo;

  /// No description provided for @whatToDoHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Order canola oil'**
  String get whatToDoHint;

  /// No description provided for @repeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeatLabel;

  /// No description provided for @noRepeat.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get noRepeat;

  /// No description provided for @reminderSaved.
  ///
  /// In en, this message translates to:
  /// **'Reminder added'**
  String get reminderSaved;

  /// No description provided for @dailyAlert.
  ///
  /// In en, this message translates to:
  /// **'Daily phone alert'**
  String get dailyAlert;

  /// No description provided for @dailyAlertSub.
  ///
  /// In en, this message translates to:
  /// **'One summary of what is due that day'**
  String get dailyAlertSub;

  /// No description provided for @alertTime.
  ///
  /// In en, this message translates to:
  /// **'Alert time'**
  String get alertTime;

  /// No description provided for @filterAllCount.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String filterAllCount(int count);

  /// No description provided for @notifTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s reminders'**
  String get notifTodayTitle;

  /// No description provided for @notifCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect {amount} from {count, plural, =1{1 customer} other{{count} customers}}'**
  String notifCollect(String amount, int count);

  /// No description provided for @notifPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} to {count, plural, =1{1 supplier} other{{count} suppliers}}'**
  String notifPay(String amount, int count);

  /// No description provided for @notifBills.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill due} other{{count} bills due}}'**
  String notifBills(int count);

  /// No description provided for @notifTodos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to-do} other{{count} to-dos}}'**
  String notifTodos(int count);

  /// No description provided for @notifChannel.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notifChannel;

  /// No description provided for @notifChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Money to collect, bills to pay and to-dos'**
  String get notifChannelDesc;

  /// No description provided for @reportPdfExcel.
  ///
  /// In en, this message translates to:
  /// **'PDF / Excel'**
  String get reportPdfExcel;

  /// No description provided for @rangeWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get rangeWeek;

  /// No description provided for @rangeMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get rangeMonth;

  /// No description provided for @creditVsCollected.
  ///
  /// In en, this message translates to:
  /// **'Credit given vs collected'**
  String get creditVsCollected;

  /// No description provided for @legendGave.
  ///
  /// In en, this message translates to:
  /// **'Gave {amount}'**
  String legendGave(String amount);

  /// No description provided for @legendGot.
  ///
  /// In en, this message translates to:
  /// **'Got {amount}'**
  String legendGot(String amount);

  /// No description provided for @duesByAge.
  ///
  /// In en, this message translates to:
  /// **'Dues by age'**
  String get duesByAge;

  /// No description provided for @age0to30.
  ///
  /// In en, this message translates to:
  /// **'0–30 days'**
  String get age0to30;

  /// No description provided for @age31to60.
  ///
  /// In en, this message translates to:
  /// **'31–60 days'**
  String get age31to60;

  /// No description provided for @age60plus.
  ///
  /// In en, this message translates to:
  /// **'60+ days'**
  String get age60plus;

  /// No description provided for @highestDues.
  ///
  /// In en, this message translates to:
  /// **'Highest dues'**
  String get highestDues;

  /// No description provided for @noDues.
  ///
  /// In en, this message translates to:
  /// **'No one owes you right now'**
  String get noDues;

  /// No description provided for @exportReport.
  ///
  /// In en, this message translates to:
  /// **'Export report'**
  String get exportReport;

  /// No description provided for @exportPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Summary, dues by age and everyone who owes'**
  String get exportPdfSub;

  /// No description provided for @excel.
  ///
  /// In en, this message translates to:
  /// **'Excel'**
  String get excel;

  /// No description provided for @exportExcelSub.
  ///
  /// In en, this message translates to:
  /// **'Entries and balances, to open in Excel or Sheets'**
  String get exportExcelSub;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportTitle;

  /// No description provided for @everyoneWhoOwes.
  ///
  /// In en, this message translates to:
  /// **'Everyone who owes'**
  String get everyoneWhoOwes;

  /// No description provided for @sheetEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get sheetEntries;

  /// No description provided for @sheetBalances.
  ///
  /// In en, this message translates to:
  /// **'Balances'**
  String get sheetBalances;

  /// No description provided for @colType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get colType;

  /// No description provided for @colPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get colPhone;

  /// No description provided for @colWho.
  ///
  /// In en, this message translates to:
  /// **'Customer / supplier'**
  String get colWho;

  /// No description provided for @weekOf.
  ///
  /// In en, this message translates to:
  /// **'{start}–{end}'**
  String weekOf(String start, String end);

  /// No description provided for @profit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit;

  /// No description provided for @profitSub.
  ///
  /// In en, this message translates to:
  /// **'{month} · sales minus costs and expenses'**
  String profitSub(String month);

  /// No description provided for @sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// No description provided for @cogs.
  ///
  /// In en, this message translates to:
  /// **'Cost of goods sold'**
  String get cogs;

  /// No description provided for @grossProfit.
  ///
  /// In en, this message translates to:
  /// **'Gross profit'**
  String get grossProfit;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'Net profit'**
  String get netProfit;

  /// No description provided for @profitByWeek.
  ///
  /// In en, this message translates to:
  /// **'Profit by week'**
  String get profitByWeek;

  /// No description provided for @weekN.
  ///
  /// In en, this message translates to:
  /// **'Week {n}'**
  String weekN(int n);

  /// No description provided for @mostProfitableItems.
  ///
  /// In en, this message translates to:
  /// **'Most profitable items'**
  String get mostProfitableItems;

  /// No description provided for @soldEach.
  ///
  /// In en, this message translates to:
  /// **'{qty} sold · {amount} each'**
  String soldEach(String qty, String amount);

  /// No description provided for @noItemCost.
  ///
  /// In en, this message translates to:
  /// **'{amount} of sales have no item cost, so profit may look higher than it is. Add items with a buy price to see the real profit.'**
  String noItemCost(String amount);

  /// No description provided for @noProfitItems.
  ///
  /// In en, this message translates to:
  /// **'Sell products with a buy price to see which ones earn the most'**
  String get noProfitItems;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @profitThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Profit this month'**
  String get profitThisMonth;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @productsSub.
  ///
  /// In en, this message translates to:
  /// **'Pick these in any entry, no typing'**
  String get productsSub;

  /// No description provided for @productsLearnedSub.
  ///
  /// In en, this message translates to:
  /// **'{count} items · {voice} learned from voice'**
  String productsLearnedSub(int count, int voice);

  /// No description provided for @listBuildsItself.
  ///
  /// In en, this message translates to:
  /// **'Your list builds itself'**
  String get listBuildsItself;

  /// No description provided for @listBuildsItselfSub.
  ///
  /// In en, this message translates to:
  /// **'Every new item you say is saved with its unit and last price. Next time, just say the name.'**
  String get listBuildsItselfSub;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get searchProducts;

  /// No description provided for @allCount.
  ///
  /// In en, this message translates to:
  /// **'All · {count}'**
  String allCount(int count);

  /// No description provided for @lowStockCount.
  ///
  /// In en, this message translates to:
  /// **'Low stock · {count}'**
  String lowStockCount(int count);

  /// No description provided for @productCol.
  ///
  /// In en, this message translates to:
  /// **'PRODUCT'**
  String get productCol;

  /// No description provided for @sellPriceCol.
  ///
  /// In en, this message translates to:
  /// **'SELL PRICE'**
  String get sellPriceCol;

  /// No description provided for @buyAt.
  ///
  /// In en, this message translates to:
  /// **'Buy {amount}'**
  String buyAt(String amount);

  /// No description provided for @soldTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sold once} other{Sold {count} times}} · {when}'**
  String soldTimes(int count, String when);

  /// No description provided for @addedByYou.
  ///
  /// In en, this message translates to:
  /// **'Added by you · {date}'**
  String addedByYou(String date);

  /// No description provided for @voiceTag.
  ///
  /// In en, this message translates to:
  /// **'voice'**
  String get voiceTag;

  /// No description provided for @noPrice.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get noPrice;

  /// No description provided for @perUnit.
  ///
  /// In en, this message translates to:
  /// **'{amount} / {unit}'**
  String perUnit(String amount, String unit);

  /// No description provided for @stockLeft.
  ///
  /// In en, this message translates to:
  /// **'{qty} left'**
  String stockLeft(String qty);

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No products yet. Add what you sell, or they fill in by themselves as you make bills.'**
  String get noProducts;

  /// No description provided for @noProductsMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get noProductsMatch;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @newProduct.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get newProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// No description provided for @productNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sugar 1kg'**
  String get productNameHint;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @sizeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 3 Litre'**
  String get sizeHint;

  /// No description provided for @sellPrice.
  ///
  /// In en, this message translates to:
  /// **'Sell price'**
  String get sellPrice;

  /// No description provided for @buyPrice.
  ///
  /// In en, this message translates to:
  /// **'Buy price'**
  String get buyPrice;

  /// No description provided for @sellPricePer.
  ///
  /// In en, this message translates to:
  /// **'Sell price / {unit}'**
  String sellPricePer(String unit);

  /// No description provided for @buyPricePer.
  ///
  /// In en, this message translates to:
  /// **'Buy price / {unit}'**
  String buyPricePer(String unit);

  /// No description provided for @profitEach.
  ///
  /// In en, this message translates to:
  /// **'Profit {amount} each'**
  String profitEach(String amount);

  /// No description provided for @lossEach.
  ///
  /// In en, this message translates to:
  /// **'Loss {amount} each: the buy price is higher than the sell price'**
  String lossEach(String amount);

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Sold by'**
  String get unitLabel;

  /// No description provided for @stockNow.
  ///
  /// In en, this message translates to:
  /// **'Stock now'**
  String get stockNow;

  /// No description provided for @stockHint.
  ///
  /// In en, this message translates to:
  /// **'Not counted'**
  String get stockHint;

  /// No description provided for @lowStockAt.
  ///
  /// In en, this message translates to:
  /// **'Low stock at'**
  String get lowStockAt;

  /// No description provided for @barcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcode;

  /// No description provided for @barcodeUsed.
  ///
  /// In en, this message translates to:
  /// **'{name} already has this barcode'**
  String barcodeUsed(String name);

  /// No description provided for @expiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get expiry;

  /// No description provided for @pickMonth.
  ///
  /// In en, this message translates to:
  /// **'Pick month'**
  String get pickMonth;

  /// No description provided for @otherNames.
  ///
  /// In en, this message translates to:
  /// **'Other names'**
  String get otherNames;

  /// No description provided for @otherNamesSub.
  ///
  /// In en, this message translates to:
  /// **'Galla matches these when you type or say them'**
  String get otherNamesSub;

  /// No description provided for @addName.
  ///
  /// In en, this message translates to:
  /// **'Add name'**
  String get addName;

  /// No description provided for @mergeWith.
  ///
  /// In en, this message translates to:
  /// **'Merge with…'**
  String get mergeWith;

  /// No description provided for @mergeWithSub.
  ///
  /// In en, this message translates to:
  /// **'Same item saved twice? Fold the other one into this.'**
  String get mergeWithSub;

  /// No description provided for @mergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge {other} into {keep}?'**
  String mergeTitle(String other, String keep);

  /// No description provided for @mergeBody.
  ///
  /// In en, this message translates to:
  /// **'Its sales, stock and names move to {keep}. “{other}” becomes another name for it.'**
  String mergeBody(String other, String keep);

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @merged.
  ///
  /// In en, this message translates to:
  /// **'Merged'**
  String get merged;

  /// No description provided for @deleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get deleteProduct;

  /// No description provided for @deleteProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteProductTitle(String name);

  /// No description provided for @deleteProductBody.
  ///
  /// In en, this message translates to:
  /// **'It leaves your product list. Old bills keep their lines.'**
  String get deleteProductBody;

  /// No description provided for @productDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String productDeleted(String name);

  /// No description provided for @saveProduct.
  ///
  /// In en, this message translates to:
  /// **'Save product'**
  String get saveProduct;

  /// No description provided for @soldStats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sold once} other{Sold {count} times}} · last {when}'**
  String soldStats(int count, String when);

  /// No description provided for @unitPiece.
  ///
  /// In en, this message translates to:
  /// **'piece'**
  String get unitPiece;

  /// No description provided for @unitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @unitG.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get unitG;

  /// No description provided for @unitLitre.
  ///
  /// In en, this message translates to:
  /// **'litre'**
  String get unitLitre;

  /// No description provided for @unitMl.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get unitMl;

  /// No description provided for @unitDozen.
  ///
  /// In en, this message translates to:
  /// **'dozen'**
  String get unitDozen;

  /// No description provided for @unitPack.
  ///
  /// In en, this message translates to:
  /// **'pack'**
  String get unitPack;

  /// No description provided for @unitBottle.
  ///
  /// In en, this message translates to:
  /// **'bottle'**
  String get unitBottle;

  /// No description provided for @unitBag.
  ///
  /// In en, this message translates to:
  /// **'bag'**
  String get unitBag;

  /// No description provided for @unitTin.
  ///
  /// In en, this message translates to:
  /// **'tin'**
  String get unitTin;

  /// No description provided for @unitBundle.
  ///
  /// In en, this message translates to:
  /// **'bundle'**
  String get unitBundle;

  /// No description provided for @unitMetre.
  ///
  /// In en, this message translates to:
  /// **'metre'**
  String get unitMetre;

  /// No description provided for @catOilGhee.
  ///
  /// In en, this message translates to:
  /// **'Oil & ghee'**
  String get catOilGhee;

  /// No description provided for @catFlourRice.
  ///
  /// In en, this message translates to:
  /// **'Flour & rice'**
  String get catFlourRice;

  /// No description provided for @catDaal.
  ///
  /// In en, this message translates to:
  /// **'Daal & beans'**
  String get catDaal;

  /// No description provided for @catSugarTea.
  ///
  /// In en, this message translates to:
  /// **'Sugar & tea'**
  String get catSugarTea;

  /// No description provided for @catSpices.
  ///
  /// In en, this message translates to:
  /// **'Spices'**
  String get catSpices;

  /// No description provided for @catSoap.
  ///
  /// In en, this message translates to:
  /// **'Soap & detergent'**
  String get catSoap;

  /// No description provided for @catDrinks.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get catDrinks;

  /// No description provided for @catSnacks.
  ///
  /// In en, this message translates to:
  /// **'Snacks & biscuits'**
  String get catSnacks;

  /// No description provided for @catDairy.
  ///
  /// In en, this message translates to:
  /// **'Milk & eggs'**
  String get catDairy;

  /// No description provided for @catTablets.
  ///
  /// In en, this message translates to:
  /// **'Tablets'**
  String get catTablets;

  /// No description provided for @catSyrups.
  ///
  /// In en, this message translates to:
  /// **'Syrups'**
  String get catSyrups;

  /// No description provided for @catInjections.
  ///
  /// In en, this message translates to:
  /// **'Injections'**
  String get catInjections;

  /// No description provided for @catBabyCare.
  ///
  /// In en, this message translates to:
  /// **'Baby care'**
  String get catBabyCare;

  /// No description provided for @catFirstAid.
  ///
  /// In en, this message translates to:
  /// **'First aid'**
  String get catFirstAid;

  /// No description provided for @catPhones.
  ///
  /// In en, this message translates to:
  /// **'Phones'**
  String get catPhones;

  /// No description provided for @catChargers.
  ///
  /// In en, this message translates to:
  /// **'Chargers & cables'**
  String get catChargers;

  /// No description provided for @catCovers.
  ///
  /// In en, this message translates to:
  /// **'Covers'**
  String get catCovers;

  /// No description provided for @catLoad.
  ///
  /// In en, this message translates to:
  /// **'Cards & load'**
  String get catLoad;

  /// No description provided for @catBread.
  ///
  /// In en, this message translates to:
  /// **'Bread'**
  String get catBread;

  /// No description provided for @catCakes.
  ///
  /// In en, this message translates to:
  /// **'Cakes & sweets'**
  String get catCakes;

  /// No description provided for @catMen.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get catMen;

  /// No description provided for @catWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get catWomen;

  /// No description provided for @catKids.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get catKids;

  /// No description provided for @catUnstitched.
  ///
  /// In en, this message translates to:
  /// **'Unstitched'**
  String get catUnstitched;

  /// No description provided for @catTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get catTools;

  /// No description provided for @catPaint.
  ///
  /// In en, this message translates to:
  /// **'Paint'**
  String get catPaint;

  /// No description provided for @catElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get catElectric;

  /// No description provided for @catPlumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get catPlumbing;

  /// No description provided for @restock.
  ///
  /// In en, this message translates to:
  /// **'Restock {names}'**
  String restock(String names);

  /// No description provided for @lowOnStock.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item low on stock} other{{count} items low on stock}}'**
  String lowOnStock(int count);

  /// No description provided for @andMore.
  ///
  /// In en, this message translates to:
  /// **'{names} +{count}'**
  String andMore(String names, int count);

  /// No description provided for @newBill.
  ///
  /// In en, this message translates to:
  /// **'New bill'**
  String get newBill;

  /// No description provided for @newBillSub.
  ///
  /// In en, this message translates to:
  /// **'Pick products, then save as credit or cash sale'**
  String get newBillSub;

  /// No description provided for @walkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get walkIn;

  /// No description provided for @pickCustomer.
  ///
  /// In en, this message translates to:
  /// **'Pick customer'**
  String get pickCustomer;

  /// No description provided for @inThisBill.
  ///
  /// In en, this message translates to:
  /// **'IN THIS BILL · {count}'**
  String inThisBill(int count);

  /// No description provided for @amountCol.
  ///
  /// In en, this message translates to:
  /// **'AMOUNT'**
  String get amountCol;

  /// No description provided for @eachPrice.
  ///
  /// In en, this message translates to:
  /// **'{amount} each'**
  String eachPrice(String amount);

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @addToKhata.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} to khata'**
  String addToKhata(String amount);

  /// No description provided for @paidNow.
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get paidNow;

  /// No description provided for @addItemNamed.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String addItemNamed(String name);

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @onlyLeft.
  ///
  /// In en, this message translates to:
  /// **'only {qty} left'**
  String onlyLeft(String qty);

  /// No description provided for @editLine.
  ///
  /// In en, this message translates to:
  /// **'Change line'**
  String get editLine;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @pricePer.
  ///
  /// In en, this message translates to:
  /// **'Price / {unit}'**
  String pricePer(String unit);

  /// No description provided for @removeLine.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeLine;

  /// No description provided for @noProductsYetBill.
  ///
  /// In en, this message translates to:
  /// **'No products yet. Add the things you sell first.'**
  String get noProductsYetBill;

  /// No description provided for @pickFromProducts.
  ///
  /// In en, this message translates to:
  /// **'Pick from products'**
  String get pickFromProducts;

  /// No description provided for @moreQty.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreQty;

  /// No description provided for @supplierBill.
  ///
  /// In en, this message translates to:
  /// **'Supplier bill'**
  String get supplierBill;

  /// No description provided for @customerBill.
  ///
  /// In en, this message translates to:
  /// **'Customer bill'**
  String get customerBill;

  /// No description provided for @flash.
  ///
  /// In en, this message translates to:
  /// **'Flash'**
  String get flash;

  /// No description provided for @pickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Pick from gallery'**
  String get pickFromGallery;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @typeInstead.
  ///
  /// In en, this message translates to:
  /// **'Type it instead'**
  String get typeInstead;

  /// No description provided for @fitBillHint.
  ///
  /// In en, this message translates to:
  /// **'Fit the bill inside the corners'**
  String get fitBillHint;

  /// No description provided for @cameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow the camera to scan bills'**
  String get cameraDenied;

  /// No description provided for @cameraMissing.
  ///
  /// In en, this message translates to:
  /// **'Camera not available. Pick a photo or type it instead.'**
  String get cameraMissing;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @photoNotRead.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that photo'**
  String get photoNotRead;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @zoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get zoom;

  /// No description provided for @handwrittenBill.
  ///
  /// In en, this message translates to:
  /// **'Handwritten bill'**
  String get handwrittenBill;

  /// No description provided for @handBillSub.
  ///
  /// In en, this message translates to:
  /// **'Photo saved · just type the total'**
  String get handBillSub;

  /// No description provided for @handBillSubNoPhoto.
  ///
  /// In en, this message translates to:
  /// **'Type the bill total'**
  String get handBillSubNoPhoto;

  /// No description provided for @cashSaleCaps.
  ///
  /// In en, this message translates to:
  /// **'CASH SALE'**
  String get cashSaleCaps;

  /// No description provided for @couldNotRead.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the handwriting. The photo stays attached to this entry.'**
  String get couldNotRead;

  /// No description provided for @pickSupplier.
  ///
  /// In en, this message translates to:
  /// **'Pick supplier'**
  String get pickSupplier;

  /// No description provided for @billTotal.
  ///
  /// In en, this message translates to:
  /// **'Bill total'**
  String get billTotal;

  /// No description provided for @addItemsNow.
  ///
  /// In en, this message translates to:
  /// **'Add items now'**
  String get addItemsNow;

  /// No description provided for @orLaterFromBills.
  ///
  /// In en, this message translates to:
  /// **'or later from \"Bills to complete\"'**
  String get orLaterFromBills;

  /// No description provided for @boughtAmount.
  ///
  /// In en, this message translates to:
  /// **'Bought {amount}'**
  String boughtAmount(String amount);

  /// No description provided for @creditAmount.
  ///
  /// In en, this message translates to:
  /// **'On credit {amount}'**
  String creditAmount(String amount);

  /// No description provided for @cashSaleAmount.
  ///
  /// In en, this message translates to:
  /// **'Cash sale {amount}'**
  String cashSaleAmount(String amount);

  /// No description provided for @paidForBill.
  ///
  /// In en, this message translates to:
  /// **'Paid for the bill'**
  String get paidForBill;

  /// No description provided for @billsToComplete.
  ///
  /// In en, this message translates to:
  /// **'Bills to complete'**
  String get billsToComplete;

  /// No description provided for @billsToCompleteCount.
  ///
  /// In en, this message translates to:
  /// **'Bills to complete · {count}'**
  String billsToCompleteCount(int count);

  /// No description provided for @billsToCompleteSub.
  ///
  /// In en, this message translates to:
  /// **'Saved with total + photo. Add items when free.'**
  String get billsToCompleteSub;

  /// No description provided for @balancesAlreadyRight.
  ///
  /// In en, this message translates to:
  /// **'Balances are already right. Adding items only adds detail.'**
  String get balancesAlreadyRight;

  /// No description provided for @addDetails.
  ///
  /// In en, this message translates to:
  /// **'Add details'**
  String get addDetails;

  /// No description provided for @remindAt9.
  ///
  /// In en, this message translates to:
  /// **'Galla reminds you at 9 PM if bills are waiting'**
  String get remindAt9;

  /// No description provided for @noBillsWaiting.
  ///
  /// In en, this message translates to:
  /// **'No bills waiting. Bills saved with just a total and photo show here.'**
  String get noBillsWaiting;

  /// No description provided for @addBillDetails.
  ///
  /// In en, this message translates to:
  /// **'Add bill details'**
  String get addBillDetails;

  /// No description provided for @itemsOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Items {items} of bill total {total}'**
  String itemsOfTotal(String items, String total);

  /// No description provided for @amountLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String amountLeft(String amount);

  /// No description provided for @amountOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String amountOver(String amount);

  /// No description provided for @addItemSearch.
  ///
  /// In en, this message translates to:
  /// **'Add item: search or scan barcode'**
  String get addItemSearch;

  /// No description provided for @itemsCaps.
  ///
  /// In en, this message translates to:
  /// **'ITEMS · {count}'**
  String itemsCaps(int count);

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @saveDetails.
  ///
  /// In en, this message translates to:
  /// **'Save details'**
  String get saveDetails;

  /// No description provided for @detailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Bill details saved'**
  String get detailsSaved;

  /// No description provided for @notifBillsWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill is waiting for its items} other{{count} bills are waiting for their items}}'**
  String notifBillsWaiting(int count);

  /// No description provided for @newProductNamed.
  ///
  /// In en, this message translates to:
  /// **'New product: {name}'**
  String newProductNamed(String name);

  /// No description provided for @billTotalStays.
  ///
  /// In en, this message translates to:
  /// **'Items don\'t match? The bill total stays {amount}.'**
  String billTotalStays(String amount);

  /// No description provided for @checkBillDetails.
  ///
  /// In en, this message translates to:
  /// **'Check bill details'**
  String get checkBillDetails;

  /// No description provided for @readFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'Read from photo · tap any field to fix'**
  String get readFromPhoto;

  /// No description provided for @readingBill.
  ///
  /// In en, this message translates to:
  /// **'Reading the bill…'**
  String get readingBill;

  /// No description provided for @newSupplierWillSave.
  ///
  /// In en, this message translates to:
  /// **'New supplier · will be saved to your list'**
  String get newSupplierWillSave;

  /// No description provided for @newCustomerWillSave.
  ///
  /// In en, this message translates to:
  /// **'New customer · will be saved to your list'**
  String get newCustomerWillSave;

  /// No description provided for @invoiceNo.
  ///
  /// In en, this message translates to:
  /// **'Invoice # {no}'**
  String invoiceNo(String no);

  /// No description provided for @netValueCaps.
  ///
  /// In en, this message translates to:
  /// **'NET VALUE'**
  String get netValueCaps;

  /// No description provided for @qtyTimesRate.
  ///
  /// In en, this message translates to:
  /// **'{qty} × {rate}'**
  String qtyTimesRate(String qty, String rate);

  /// No description provided for @itemsMatch.
  ///
  /// In en, this message translates to:
  /// **'items match'**
  String get itemsMatch;

  /// No description provided for @itemsComeTo.
  ///
  /// In en, this message translates to:
  /// **'items come to {amount}'**
  String itemsComeTo(String amount);

  /// No description provided for @handwrittenCheck.
  ///
  /// In en, this message translates to:
  /// **'handwritten, please check'**
  String get handwrittenCheck;

  /// No description provided for @addToNamesKhata.
  ///
  /// In en, this message translates to:
  /// **'Add to {name}\'s khata'**
  String addToNamesKhata(String name);

  /// No description provided for @payByReminderSet.
  ///
  /// In en, this message translates to:
  /// **'Pay-by date from the bill · reminder set'**
  String get payByReminderSet;

  /// No description provided for @productsAddedRates.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product added to your list with its rate} other{{count} products added to your list with their rates}}'**
  String productsAddedRates(int count);

  /// No description provided for @skippedBuyer.
  ///
  /// In en, this message translates to:
  /// **'Skipped \"Sale To: {name}\" (your own shop)'**
  String skippedBuyer(String name);

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @saveAmount.
  ///
  /// In en, this message translates to:
  /// **'Save {amount}'**
  String saveAmount(String amount);

  /// No description provided for @changeItem.
  ///
  /// In en, this message translates to:
  /// **'Change item'**
  String get changeItem;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get itemName;

  /// No description provided for @labelAndBarcode.
  ///
  /// In en, this message translates to:
  /// **'Label + barcode'**
  String get labelAndBarcode;

  /// No description provided for @fitLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Fit the label inside the corners'**
  String get fitLabelHint;

  /// No description provided for @pointAtBarcode.
  ///
  /// In en, this message translates to:
  /// **'Point at the barcode'**
  String get pointAtBarcode;

  /// No description provided for @barcodeFoundTakeLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode found · take the label photo'**
  String get barcodeFoundTakeLabel;

  /// No description provided for @noBarcodeFound.
  ///
  /// In en, this message translates to:
  /// **'No barcode found. Try again closer.'**
  String get noBarcodeFound;

  /// No description provided for @scanProduct.
  ///
  /// In en, this message translates to:
  /// **'Scan product'**
  String get scanProduct;

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scanBarcode;

  /// No description provided for @filledFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Filled from the label · check and save'**
  String get filledFromLabel;

  /// No description provided for @barcodeSavedNote.
  ///
  /// In en, this message translates to:
  /// **'Barcode {code} saved. Scan it next time to add to a bill.'**
  String barcodeSavedNote(String code);

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'from label'**
  String get fromLabel;

  /// No description provided for @labelMrp.
  ///
  /// In en, this message translates to:
  /// **'label MRP'**
  String get labelMrp;

  /// No description provided for @lastBill.
  ///
  /// In en, this message translates to:
  /// **'last bill'**
  String get lastBill;

  /// No description provided for @checkTag.
  ///
  /// In en, this message translates to:
  /// **'check'**
  String get checkTag;

  /// No description provided for @buyPriceFromBill.
  ///
  /// In en, this message translates to:
  /// **'Buy price matched from {name} bill #{no}'**
  String buyPriceFromBill(String name, String no);

  /// No description provided for @buyPriceFromLastBill.
  ///
  /// In en, this message translates to:
  /// **'Buy price matched from {name}\'s last bill'**
  String buyPriceFromLastBill(String name);

  /// No description provided for @expiryAlertNote.
  ///
  /// In en, this message translates to:
  /// **'Expiry alert 30 days before {month}'**
  String expiryAlertNote(String month);

  /// No description provided for @checkExpiry.
  ///
  /// In en, this message translates to:
  /// **'Check expiry: {names}'**
  String checkExpiry(String names);

  /// No description provided for @expiringSoon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item expiring within 30 days} other{{count} items expiring within 30 days}}'**
  String expiringSoon(int count);

  /// No description provided for @speakEntrySub.
  ///
  /// In en, this message translates to:
  /// **'Urdu, Hindi or English'**
  String get speakEntrySub;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get listening;

  /// No description provided for @tapMicToSpeak.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic and speak'**
  String get tapMicToSpeak;

  /// No description provided for @gallaUnderstood.
  ///
  /// In en, this message translates to:
  /// **'GALLA UNDERSTOOD'**
  String get gallaUnderstood;

  /// No description provided for @noteAndDay.
  ///
  /// In en, this message translates to:
  /// **'Note: {note} · {day}'**
  String noteAndDay(String note, String day);

  /// No description provided for @savingInEdit.
  ///
  /// In en, this message translates to:
  /// **'Saving in {seconds} s · tap Edit to change'**
  String savingInEdit(int seconds);

  /// No description provided for @youCanAlsoSay.
  ///
  /// In en, this message translates to:
  /// **'You can also say'**
  String get youCanAlsoSay;

  /// No description provided for @voiceExampleGot.
  ///
  /// In en, this message translates to:
  /// **'“Sana ne 5000 diye” → You got'**
  String get voiceExampleGot;

  /// No description provided for @voiceExampleGave.
  ///
  /// In en, this message translates to:
  /// **'“Hamza 650 udhaar” → You gave'**
  String get voiceExampleGave;

  /// No description provided for @voiceExamplePaid.
  ///
  /// In en, this message translates to:
  /// **'“Paid Usman Traders 3500” → Supplier payment'**
  String get voiceExamplePaid;

  /// No description provided for @saveNow.
  ///
  /// In en, this message translates to:
  /// **'Save now'**
  String get saveNow;

  /// No description provided for @didntCatch.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t catch that. Tap the mic and say it again.'**
  String get didntCatch;

  /// No description provided for @whoIsIt.
  ///
  /// In en, this message translates to:
  /// **'Who is it?'**
  String get whoIsIt;

  /// No description provided for @someoneElse.
  ///
  /// In en, this message translates to:
  /// **'Someone else'**
  String get someoneElse;

  /// No description provided for @sayTheAmount.
  ///
  /// In en, this message translates to:
  /// **'No amount heard. Say it again or tap Edit.'**
  String get sayTheAmount;

  /// No description provided for @gaveOrGot.
  ///
  /// In en, this message translates to:
  /// **'Which way did the money go?'**
  String get gaveOrGot;

  /// No description provided for @micDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone to speak entries.'**
  String get micDenied;

  /// No description provided for @voiceOnlineNotice.
  ///
  /// In en, this message translates to:
  /// **'Your voice is turned into text by Google. Download offline voice to keep it on your phone.'**
  String get voiceOnlineNotice;

  /// No description provided for @speak.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get speak;

  /// No description provided for @voiceBill.
  ///
  /// In en, this message translates to:
  /// **'Voice bill'**
  String get voiceBill;

  /// No description provided for @voiceBillSub.
  ///
  /// In en, this message translates to:
  /// **'Say each item: name · quantity · price'**
  String get voiceBillSub;

  /// No description provided for @voiceBillMoreSub.
  ///
  /// In en, this message translates to:
  /// **'Say the items, Galla writes the bill'**
  String get voiceBillMoreSub;

  /// No description provided for @billSoFar.
  ///
  /// In en, this message translates to:
  /// **'BILL SO FAR · {count}'**
  String billSoFar(int count);

  /// No description provided for @holdMicToSpeak.
  ///
  /// In en, this message translates to:
  /// **'Hold the mic and speak'**
  String get holdMicToSpeak;

  /// No description provided for @tapMicToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic to start'**
  String get tapMicToStart;

  /// No description provided for @listeningLift.
  ///
  /// In en, this message translates to:
  /// **'Listening… lift your finger when done'**
  String get listeningLift;

  /// No description provided for @listeningTapStop.
  ///
  /// In en, this message translates to:
  /// **'Listening… tap to stop'**
  String get listeningTapStop;

  /// No description provided for @worksOfflineLangs.
  ///
  /// In en, this message translates to:
  /// **'Works offline · Urdu, Hindi or English'**
  String get worksOfflineLangs;

  /// No description provided for @needsInternetLangs.
  ///
  /// In en, this message translates to:
  /// **'Needs internet on this phone · Urdu, Hindi or English'**
  String get needsInternetLangs;

  /// No description provided for @voiceBillTip.
  ///
  /// In en, this message translates to:
  /// **'Hold the mic and say: daal aadha kilo 150'**
  String get voiceBillTip;

  /// No description provided for @checkAndSave.
  ///
  /// In en, this message translates to:
  /// **'Check & save'**
  String get checkAndSave;

  /// No description provided for @discardThisBill.
  ///
  /// In en, this message translates to:
  /// **'Discard this bill?'**
  String get discardThisBill;

  /// No description provided for @discardBillBody.
  ///
  /// In en, this message translates to:
  /// **'The lines you said will be lost.'**
  String get discardBillBody;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @voiceBillToday.
  ///
  /// In en, this message translates to:
  /// **'Voice bill · today {time}'**
  String voiceBillToday(String time);

  /// No description provided for @linesNeedPrice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line needs a price. Tap it to fix.} other{{count} lines need a price. Tap to fix.}}'**
  String linesNeedPrice(int count);

  /// No description provided for @linesNeedCheck.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line needs a check. Tap it to fix.} other{{count} lines need a check. Tap to fix.}}'**
  String linesNeedCheck(int count);

  /// No description provided for @priceNotHeard.
  ///
  /// In en, this message translates to:
  /// **'price not heard'**
  String get priceNotHeard;

  /// No description provided for @useAmount.
  ///
  /// In en, this message translates to:
  /// **'Use {amount}'**
  String useAmount(String amount);

  /// No description provided for @lastTimeAmount.
  ///
  /// In en, this message translates to:
  /// **'Last time {amount}'**
  String lastTimeAmount(String amount);

  /// No description provided for @whichItem.
  ///
  /// In en, this message translates to:
  /// **'Which item?'**
  String get whichItem;

  /// No description provided for @newItem.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get newItem;

  /// No description provided for @newItemTag.
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get newItemTag;

  /// No description provided for @addByVoice.
  ///
  /// In en, this message translates to:
  /// **'Add by voice'**
  String get addByVoice;

  /// No description provided for @typeAnItem.
  ///
  /// In en, this message translates to:
  /// **'Type an item'**
  String get typeAnItem;

  /// No description provided for @whenPriced.
  ///
  /// In en, this message translates to:
  /// **'+ {names} when priced'**
  String whenPriced(String names);

  /// No description provided for @fixThisLine.
  ///
  /// In en, this message translates to:
  /// **'Fix this line'**
  String get fixThisLine;

  /// No description provided for @heardText.
  ///
  /// In en, this message translates to:
  /// **'Heard: “{text}”'**
  String heardText(String text);

  /// No description provided for @priceIn.
  ///
  /// In en, this message translates to:
  /// **'Price ({symbol})'**
  String priceIn(String symbol);

  /// No description provided for @lastSoldFor.
  ///
  /// In en, this message translates to:
  /// **'Last sold for {amount} · {date}'**
  String lastSoldFor(String amount, String date);

  /// No description provided for @lastPriceFor.
  ///
  /// In en, this message translates to:
  /// **'Last price {amount}'**
  String lastPriceFor(String amount);

  /// No description provided for @saveLine.
  ///
  /// In en, this message translates to:
  /// **'Save line'**
  String get saveLine;

  /// No description provided for @voiceSettings.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voiceSettings;

  /// No description provided for @voiceSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Language, mic style, price check'**
  String get voiceSettingsSub;

  /// No description provided for @voiceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get voiceLanguage;

  /// No description provided for @langAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get langAuto;

  /// No description provided for @langUrdu.
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get langUrdu;

  /// No description provided for @langHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get langHindi;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @micStyle.
  ///
  /// In en, this message translates to:
  /// **'Mic style'**
  String get micStyle;

  /// No description provided for @holdToTalk.
  ///
  /// In en, this message translates to:
  /// **'Hold to talk'**
  String get holdToTalk;

  /// No description provided for @tapStartStop.
  ///
  /// In en, this message translates to:
  /// **'Tap to start / tap to stop'**
  String get tapStartStop;

  /// No description provided for @offlineVoice.
  ///
  /// In en, this message translates to:
  /// **'Offline voice'**
  String get offlineVoice;

  /// No description provided for @offlineVoiceSub.
  ///
  /// In en, this message translates to:
  /// **'Galla uses your phone\'s own voice typing. Add Urdu or Hindi offline in the phone\'s voice settings.'**
  String get offlineVoiceSub;

  /// No description provided for @priceCheckWarning.
  ///
  /// In en, this message translates to:
  /// **'Price check warning'**
  String get priceCheckWarning;

  /// No description provided for @priceCheckSub.
  ///
  /// In en, this message translates to:
  /// **'Amber when a price is far from the last one'**
  String get priceCheckSub;

  /// No description provided for @sayAgain.
  ///
  /// In en, this message translates to:
  /// **'Say again'**
  String get sayAgain;

  /// No description provided for @myShopCaps.
  ///
  /// In en, this message translates to:
  /// **'MY SHOP'**
  String get myShopCaps;

  /// No description provided for @appCaps.
  ///
  /// In en, this message translates to:
  /// **'APP'**
  String get appCaps;

  /// No description provided for @helpCaps.
  ///
  /// In en, this message translates to:
  /// **'HELP'**
  String get helpCaps;

  /// No description provided for @businessProfile.
  ///
  /// In en, this message translates to:
  /// **'Business profile'**
  String get businessProfile;

  /// No description provided for @addShopDetails.
  ///
  /// In en, this message translates to:
  /// **'Add your shop name and phone'**
  String get addShopDetails;

  /// No description provided for @paymentQrOnSlips.
  ///
  /// In en, this message translates to:
  /// **'Payment QR on slips'**
  String get paymentQrOnSlips;

  /// No description provided for @qrOnEverySlip.
  ///
  /// In en, this message translates to:
  /// **'{name} · on every slip and PDF'**
  String qrOnEverySlip(String name);

  /// No description provided for @qrOnSlipsOn.
  ///
  /// In en, this message translates to:
  /// **'On every slip and PDF'**
  String get qrOnSlipsOn;

  /// No description provided for @addQrHint.
  ///
  /// In en, this message translates to:
  /// **'Add your Easypaisa, JazzCash or bank QR'**
  String get addQrHint;

  /// No description provided for @productsCountLow.
  ///
  /// In en, this message translates to:
  /// **'{count} items · {low} low on stock'**
  String productsCountLow(int count, int low);

  /// No description provided for @productsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items yet} =1{1 item} other{{count} items}}'**
  String productsCount(int count);

  /// No description provided for @languageAndCurrency.
  ///
  /// In en, this message translates to:
  /// **'Language & currency'**
  String get languageAndCurrency;

  /// No description provided for @languageCurrencySub.
  ///
  /// In en, this message translates to:
  /// **'{language} · {currency}'**
  String languageCurrencySub(String language, String currency);

  /// No description provided for @pinAndFingerprint.
  ///
  /// In en, this message translates to:
  /// **'PIN + fingerprint'**
  String get pinAndFingerprint;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// No description provided for @backupSubOff.
  ///
  /// In en, this message translates to:
  /// **'Keep a copy on your Google Drive'**
  String get backupSubOff;

  /// No description provided for @importFromContacts.
  ///
  /// In en, this message translates to:
  /// **'Import from contacts or Excel'**
  String get importFromContacts;

  /// No description provided for @soundsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get soundsTitle;

  /// No description provided for @soundsSub.
  ///
  /// In en, this message translates to:
  /// **'A soft sound when money comes in'**
  String get soundsSub;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get sendFeedback;

  /// No description provided for @sendFeedbackSub.
  ///
  /// In en, this message translates to:
  /// **'Tell us what to fix or add'**
  String get sendFeedbackSub;

  /// No description provided for @feedbackHint.
  ///
  /// In en, this message translates to:
  /// **'What should we fix or add?'**
  String get feedbackHint;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @feedbackSubject.
  ///
  /// In en, this message translates to:
  /// **'Galla feedback'**
  String get feedbackSubject;

  /// No description provided for @noEmailApp.
  ///
  /// In en, this message translates to:
  /// **'No email app found'**
  String get noEmailApp;

  /// No description provided for @rateGalla.
  ///
  /// In en, this message translates to:
  /// **'Rate Galla on Play Store'**
  String get rateGalla;

  /// No description provided for @shareGalla.
  ///
  /// In en, this message translates to:
  /// **'Share Galla with a shopkeeper'**
  String get shareGalla;

  /// No description provided for @shareGallaSub.
  ///
  /// In en, this message translates to:
  /// **'Send the app link on WhatsApp'**
  String get shareGallaSub;

  /// No description provided for @shareGallaText.
  ///
  /// In en, this message translates to:
  /// **'I keep my shop\'s khata on Galla. Free, works without internet: {link}'**
  String shareGallaText(String link);

  /// No description provided for @toolsCaps.
  ///
  /// In en, this message translates to:
  /// **'MORE TOOLS'**
  String get toolsCaps;

  /// No description provided for @deleteAllData.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get deleteAllData;

  /// No description provided for @deleteAllDataSub.
  ///
  /// In en, this message translates to:
  /// **'Removes every khata, bill and photo from this phone'**
  String get deleteAllDataSub;

  /// No description provided for @deleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete everything?'**
  String get deleteAllTitle;

  /// No description provided for @deleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'All customers, suppliers, entries, bills, products and photos on this phone are removed. This cannot be undone.'**
  String get deleteAllBody;

  /// No description provided for @typeDeleteToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm'**
  String get typeDeleteToConfirm;

  /// No description provided for @deleteEverything.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteEverything;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get address;

  /// No description provided for @printedOnSlipsShort.
  ///
  /// In en, this message translates to:
  /// **'Shown on slips and PDFs'**
  String get printedOnSlipsShort;

  /// No description provided for @pickQrImage.
  ///
  /// In en, this message translates to:
  /// **'Pick QR picture'**
  String get pickQrImage;

  /// No description provided for @changeQr.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeQr;

  /// No description provided for @removeQr.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeQr;

  /// No description provided for @qrLabel.
  ///
  /// In en, this message translates to:
  /// **'Name on the QR (e.g. Easypaisa)'**
  String get qrLabel;

  /// No description provided for @qrSaved.
  ///
  /// In en, this message translates to:
  /// **'QR saved. It shows on every slip.'**
  String get qrSaved;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @comingNext.
  ///
  /// In en, this message translates to:
  /// **'Coming next'**
  String get comingNext;

  /// No description provided for @enterYourPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your 4-digit PIN'**
  String get enterYourPin;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. Try again.'**
  String get wrongPin;

  /// No description provided for @pinPaused.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again in {time}'**
  String pinPaused(String time);

  /// No description provided for @forgotPinGoogle.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN? Reset with Google account'**
  String get forgotPinGoogle;

  /// No description provided for @forgotPinPhone.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN? Use your phone\'s screen lock'**
  String get forgotPinPhone;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Galla'**
  String get unlockReason;

  /// No description provided for @resetPinReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to reset the PIN'**
  String get resetPinReason;

  /// No description provided for @lockTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'App lock is off. Set a new PIN in More → App lock.'**
  String get lockTurnedOff;

  /// No description provided for @setPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a 4-digit PIN'**
  String get setPinTitle;

  /// No description provided for @setPinSub.
  ///
  /// In en, this message translates to:
  /// **'You\'ll enter it when you open Galla'**
  String get setPinSub;

  /// No description provided for @confirmPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN again'**
  String get confirmPinTitle;

  /// No description provided for @pinsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs don\'t match. Start again.'**
  String get pinsDontMatch;

  /// No description provided for @appLockOnToast.
  ///
  /// In en, this message translates to:
  /// **'App lock is on'**
  String get appLockOnToast;

  /// No description provided for @unlockWithFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint'**
  String get unlockWithFingerprint;

  /// No description provided for @noFingerprintOnPhone.
  ///
  /// In en, this message translates to:
  /// **'No fingerprint is set up on this phone'**
  String get noFingerprintOnPhone;

  /// No description provided for @fingerprintReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm your fingerprint'**
  String get fingerprintReason;

  /// No description provided for @lockAfterTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get lockAfterTitle;

  /// No description provided for @lockRightAway.
  ///
  /// In en, this message translates to:
  /// **'Right away'**
  String get lockRightAway;

  /// No description provided for @lockAfterSeconds.
  ///
  /// In en, this message translates to:
  /// **'After {count} seconds'**
  String lockAfterSeconds(int count);

  /// No description provided for @lockAfterMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{After 1 minute} other{After {count} minutes}}'**
  String lockAfterMinutes(int count);

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @enterCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get enterCurrentPin;

  /// No description provided for @enterPinToContinue.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to continue'**
  String get enterPinToContinue;

  /// No description provided for @appLockAbout.
  ///
  /// In en, this message translates to:
  /// **'Galla asks for the PIN when it opens, and before deleting.'**
  String get appLockAbout;

  /// No description provided for @appLockOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get appLockOff;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreSub.
  ///
  /// In en, this message translates to:
  /// **'Your khata is safe if the phone is lost'**
  String get backupRestoreSub;

  /// No description provided for @backedUpAt.
  ///
  /// In en, this message translates to:
  /// **'Backed up {when}'**
  String backedUpAt(String when);

  /// No description provided for @notBackedUpYet.
  ///
  /// In en, this message translates to:
  /// **'Not backed up yet'**
  String get notBackedUpYet;

  /// No description provided for @noBackupForDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{No backup for 1 day} other{No backup for {count} days}}'**
  String noBackupForDays(int count);

  /// No description provided for @googleDriveAccount.
  ///
  /// In en, this message translates to:
  /// **'Google Drive · {email}'**
  String googleDriveAccount(String email);

  /// No description provided for @backUpNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backUpNow;

  /// No description provided for @backingUp.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get backingUp;

  /// No description provided for @backupDone.
  ///
  /// In en, this message translates to:
  /// **'Backed up to Google Drive'**
  String get backupDone;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup didn\'t finish. Check the internet and try again.'**
  String get backupFailed;

  /// No description provided for @backupNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Google Drive backup isn\'t set up in this version of Galla. Your khata stays on this phone.'**
  String get backupNotSetUp;

  /// No description provided for @connectFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to Google. Try again.'**
  String get connectFailed;

  /// No description provided for @settingsCaps.
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get settingsCaps;

  /// No description provided for @autoBackupNightly.
  ///
  /// In en, this message translates to:
  /// **'Auto backup every night'**
  String get autoBackupNightly;

  /// No description provided for @autoBackupNightlySub.
  ///
  /// In en, this message translates to:
  /// **'At 9 PM, on Wi-Fi or mobile data'**
  String get autoBackupNightlySub;

  /// No description provided for @warnNoBackup.
  ///
  /// In en, this message translates to:
  /// **'Warn me if no backup for 3 days'**
  String get warnNoBackup;

  /// No description provided for @recentBackupsCaps.
  ///
  /// In en, this message translates to:
  /// **'RECENT BACKUPS'**
  String get recentBackupsCaps;

  /// No description provided for @backupEntriesSize.
  ///
  /// In en, this message translates to:
  /// **'{entries} entries · {size}'**
  String backupEntriesSize(String entries, String size);

  /// No description provided for @backupsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load backups. Check the internet.'**
  String get backupsLoadFailed;

  /// No description provided for @noBackupsYet.
  ///
  /// In en, this message translates to:
  /// **'No backups in this Google account yet'**
  String get noBackupsYet;

  /// No description provided for @restoreFromBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get restoreFromBackup;

  /// No description provided for @chooseBackup.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup'**
  String get chooseBackup;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The khata on this phone will be replaced by the backup from {when}.'**
  String restoreConfirmBody(String when);

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @restoreDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading backup…'**
  String get restoreDownloading;

  /// No description provided for @restoreChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking backup…'**
  String get restoreChecking;

  /// No description provided for @restoreRestoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring your khata…'**
  String get restoreRestoring;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoreDone;

  /// No description provided for @restoreFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore'**
  String get restoreFailedTitle;

  /// No description provided for @restoreFailedSafe.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this phone was changed.'**
  String get restoreFailedSafe;

  /// No description provided for @restoreFailedNetwork.
  ///
  /// In en, this message translates to:
  /// **'The backup couldn\'t be downloaded. Check the internet and try again.'**
  String get restoreFailedNetwork;

  /// No description provided for @restoreFailedDamaged.
  ///
  /// In en, this message translates to:
  /// **'This backup is damaged.'**
  String get restoreFailedDamaged;

  /// No description provided for @restoreFailedNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer Galla. Update Galla from the Play Store first.'**
  String get restoreFailedNewer;

  /// No description provided for @disconnectGoogle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Google account'**
  String get disconnectGoogle;

  /// No description provided for @lastBackupAt.
  ///
  /// In en, this message translates to:
  /// **'Last: {when}'**
  String lastBackupAt(String when);

  /// No description provided for @dayAtTime.
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}'**
  String dayAtTime(String day, String time);

  /// No description provided for @backupToKeepSafe.
  ///
  /// In en, this message translates to:
  /// **'Back up now to keep your khata safe'**
  String get backupToKeepSafe;

  /// No description provided for @deleteAllDriveToo.
  ///
  /// In en, this message translates to:
  /// **'Your Google Drive backups are deleted too.'**
  String get deleteAllDriveToo;

  /// No description provided for @connectedAs.
  ///
  /// In en, this message translates to:
  /// **'Connected · {email}'**
  String connectedAs(String email);

  /// No description provided for @wrongGoogleAccount.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t the Google account used for backup.'**
  String get wrongGoogleAccount;

  /// No description provided for @backupIncludePhotos.
  ///
  /// In en, this message translates to:
  /// **'Include bill photos'**
  String get backupIncludePhotos;

  /// No description provided for @backupIncludePhotosSub.
  ///
  /// In en, this message translates to:
  /// **'Uses more Drive space'**
  String get backupIncludePhotosSub;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import customers'**
  String get importTitle;

  /// No description provided for @importFromContactsTitle.
  ///
  /// In en, this message translates to:
  /// **'From your contacts'**
  String get importFromContactsTitle;

  /// No description provided for @importFromContactsSub.
  ///
  /// In en, this message translates to:
  /// **'Pick one at a time. Galla never reads your whole contact list.'**
  String get importFromContactsSub;

  /// No description provided for @pickAContact.
  ///
  /// In en, this message translates to:
  /// **'Pick a contact'**
  String get pickAContact;

  /// No description provided for @importFromFileTitle.
  ///
  /// In en, this message translates to:
  /// **'From Excel or CSV'**
  String get importFromFileTitle;

  /// No description provided for @importFromFileSub.
  ///
  /// In en, this message translates to:
  /// **'Columns: Name, Phone, Balance, Type (customer or supplier). Balance is what\'s due today; use − for an advance.'**
  String get importFromFileSub;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseFile;

  /// No description provided for @importAddAs.
  ///
  /// In en, this message translates to:
  /// **'Add as'**
  String get importAddAs;

  /// No description provided for @importToAdd.
  ///
  /// In en, this message translates to:
  /// **'TO ADD · {count}'**
  String importToAdd(int count);

  /// No description provided for @importAlreadyIn.
  ///
  /// In en, this message translates to:
  /// **'Already in Galla'**
  String get importAlreadyIn;

  /// No description provided for @importAddCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1} other{Add {count}}}'**
  String importAddCount(int count);

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 added to your khata} other{{count} added to your khata}}'**
  String importDone(int count);

  /// No description provided for @importSkippedRows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row without a name was skipped} other{{count} rows without a name were skipped}}'**
  String importSkippedRows(int count);

  /// No description provided for @importBadFile.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this file. Save it as .xlsx or .csv and try again.'**
  String get importBadFile;

  /// No description provided for @importNothing.
  ///
  /// In en, this message translates to:
  /// **'No customers found in this file'**
  String get importNothing;

  /// No description provided for @advanceAmount.
  ///
  /// In en, this message translates to:
  /// **'Advance {amount}'**
  String advanceAmount(String amount);

  /// No description provided for @removeRow.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeRow;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en', 'hi', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'en':
      {
        switch (locale.countryCode) {
          case 'BD':
            return AppLocalizationsEnBd();
          case 'IN':
            return AppLocalizationsEnIn();
          case 'PK':
            return AppLocalizationsEnPk();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
