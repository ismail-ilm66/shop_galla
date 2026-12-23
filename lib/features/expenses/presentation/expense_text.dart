import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../data/db/app_database.dart';

/// Icon for an expense category's icon key (`expense_categories.icon`).
IconData expenseIcon(String key) => switch (key) {
  'home' => Icons.home_outlined,
  'bolt' => Icons.bolt_outlined,
  'gas' => Icons.local_fire_department_outlined,
  'people' => Icons.groups_outlined,
  'truck' => Icons.local_shipping_outlined,
  'bag' => Icons.shopping_bag_outlined,
  'tea' => Icons.emoji_food_beverage_outlined,
  'bank' => Icons.account_balance_outlined,
  'water' => Icons.water_drop_outlined,
  'phone' => Icons.phone_android_outlined,
  'repair' => Icons.build_outlined,
  _ => Icons.receipt_long_outlined,
};

/// The default categories are stored in English; show them in the app's
/// language. A name the user changed is shown as typed.
String categoryName(AppLocalizations l10n, String name) => switch (name) {
  'Rent' => l10n.catRent,
  'Electricity' => l10n.catElectricity,
  'Gas' => l10n.catGas,
  'Staff salary' => l10n.catSalary,
  'Transport' => l10n.catTransport,
  'Shop supplies' => l10n.catSupplies,
  'Tea & food' => l10n.catTea,
  'Bank charges' => l10n.catBankCharges,
  'Other' => l10n.catOther,
  _ => name,
};

String categoryLabel(AppLocalizations l10n, ExpenseCategory c) =>
    categoryName(l10n, c.name);
