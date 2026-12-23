import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/money/currency.dart';
import '../core/money/money_format.dart';
import 'prefs.dart';

/// Formats paisa in the current business currency.
final moneyFormatProvider = Provider<MoneyFormat>((ref) {
  final code =
      ref.watch(currentBusinessProvider).value?.currency ??
      ref.watch(appPrefsProvider.select((p) => p[PrefKeys.currency])) ??
      'PKR';
  return MoneyFormat(Currency.of(code));
});
