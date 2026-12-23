// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Galla';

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
}
