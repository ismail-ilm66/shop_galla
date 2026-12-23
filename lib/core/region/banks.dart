/// Common banks and mobile wallets per country, for one-tap picking on
/// Add account. Anything else can be typed.
abstract final class Banks {
  static const _banks = <String, List<String>>{
    'PK': ['Meezan Bank', 'HBL', 'UBL', 'MCB', 'Allied Bank', 'Bank Alfalah'],
    'IN': ['SBI', 'HDFC Bank', 'ICICI Bank', 'Axis Bank', 'Bank of Baroda'],
    'BD': ['Dutch-Bangla Bank', 'BRAC Bank', 'Sonali Bank', 'Islami Bank'],
    'AE': ['Emirates NBD', 'ADCB', 'FAB', 'Dubai Islamic Bank'],
  };

  static const _wallets = <String, List<String>>{
    'PK': ['Easypaisa', 'JazzCash', 'SadaPay', 'NayaPay'],
    'IN': ['Paytm', 'PhonePe', 'Google Pay', 'BHIM'],
    'BD': ['bKash', 'Nagad', 'Rocket', 'Upay'],
  };

  static List<String> banksFor(String iso) => _banks[iso] ?? const [];
  static List<String> walletsFor(String iso) => _wallets[iso] ?? const [];
}
