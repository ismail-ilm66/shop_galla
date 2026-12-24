import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/money/qty.dart';
import '../../../data/db/app_database.dart';

/// Stored unit keys, in picker order.
const productUnits = [
  'piece',
  'kg',
  'g',
  'litre',
  'ml',
  'dozen',
  'pack',
  'bottle',
  'bag',
  'tin',
  'bundle',
  'metre',
];

String unitLabel(AppLocalizations l10n, String unit) => switch (unit) {
  'piece' => l10n.unitPiece,
  'kg' => l10n.unitKg,
  'g' => l10n.unitG,
  'litre' => l10n.unitLitre,
  'ml' => l10n.unitMl,
  'dozen' => l10n.unitDozen,
  'pack' => l10n.unitPack,
  'bottle' => l10n.unitBottle,
  'bag' => l10n.unitBag,
  'tin' => l10n.unitTin,
  'bundle' => l10n.unitBundle,
  'metre' => l10n.unitMetre,
  _ => unit,
};

/// Ready-made categories for a shop type (onboarding promise).
List<String> categoryPresets(
  AppLocalizations l10n,
  String? shopType,
) => switch (shopType) {
  'medical' => [
    l10n.catTablets,
    l10n.catSyrups,
    l10n.catInjections,
    l10n.catBabyCare,
    l10n.catFirstAid,
  ],
  'mobile' => [l10n.catPhones, l10n.catChargers, l10n.catCovers, l10n.catLoad],
  'bakery' => [
    l10n.catBread,
    l10n.catCakes,
    l10n.catSnacks,
    l10n.catDrinks,
    l10n.catDairy,
  ],
  'clothes' => [l10n.catMen, l10n.catWomen, l10n.catKids, l10n.catUnstitched],
  'hardware' => [
    l10n.catTools,
    l10n.catPaint,
    l10n.catElectric,
    l10n.catPlumbing,
  ],
  _ => [
    l10n.catOilGhee,
    l10n.catFlourRice,
    l10n.catDaal,
    l10n.catSugarTea,
    l10n.catSpices,
    l10n.catSoap,
    l10n.catDrinks,
    l10n.catSnacks,
    l10n.catDairy,
  ],
};

/// "Rs 3,150" or "Rs 300 / kg".
String priceText(
  AppLocalizations l10n,
  MoneyFormat fmt,
  int price,
  String unit,
) => unit == 'piece'
    ? fmt.format(price)
    : l10n.perUnit(fmt.format(price), unitLabel(l10n, unit));

/// "4 left", "2.5 kg left", "Out of stock".
String stockText(AppLocalizations l10n, Product p) {
  final s = p.stock!;
  if (s <= 0) return l10n.outOfStock;
  final q = qtyText(s);
  return l10n.stockLeft(
    p.unit == 'piece' ? q : '$q ${unitLabel(l10n, p.unit)}',
  );
}
