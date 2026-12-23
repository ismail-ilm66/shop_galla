/// Money in Galla is a plain `int` of minor units (paisa): Rs 1,200 = 120000.
/// Never use doubles for amounts.
abstract final class Paisa {
  static const int scale = 2;
  static const int perUnit = 100;

  static int fromRupees(num rupees) => (rupees * perUnit).round();
}
