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
}
