import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_galla/core/domain/party_kind.dart';
import 'package:shop_galla/core/theme/app_colors.dart';
import 'package:shop_galla/core/theme/app_theme.dart';
import 'package:shop_galla/shared/widgets/amount_text.dart';
import 'package:shop_galla/shared/widgets/buttons.dart';
import 'package:shop_galla/shared/widgets/calc_keypad.dart';
import 'package:shop_galla/shared/widgets/kind_widgets.dart';
import 'package:shop_galla/shared/widgets/party_avatar.dart';
import 'package:shop_galla/shared/widgets/segmented_tabs.dart';

Widget _host(Widget child, {double scale = 1}) => MaterialApp(
  theme: AppTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(360, 780),
      textScaler: TextScaler.linear(scale),
    ),
    child: TextScaleClamp(child: Scaffold(body: child)),
  ),
);

void main() {
  test('initials', () {
    expect(PartyAvatar.initials('Imran Butt'), 'IB');
    expect(PartyAvatar.initials('  sana '), 'S');
    expect(PartyAvatar.initials(''), '?');
    expect(PartyAvatar.initials('عمران بٹ'), 'عب');
  });

  testWidgets('keypad sends keys', (tester) async {
    final keys = <String>[];
    await tester.pumpWidget(
      _host(CalcKeypad(onKey: keys.add, calculator: true)),
    );
    await tester.tap(find.text('7'));
    await tester.tap(find.text('+'));
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    expect(keys, ['7', '+', Keys.back]);
  });

  testWidgets('core widgets lay out at the largest text scale', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        scale: 2,
        ListView(
          children: [
            const AmountText(symbol: 'Rs', number: '12,34,567', size: 40),
            const PartyAvatar(name: 'Imran Butt'),
            const KindChip(kind: PartyKind.supplier, label: 'SUPPLIER'),
            SegmentedTabs(
              labels: const ['Customers · 24', 'Suppliers · 6'],
              selected: 0,
              onChanged: (_) {},
            ),
            Row(
              children: [
                Expanded(
                  child: BigButton(
                    label: 'You gave',
                    subtitle: 'Rs 1,200 · udhaar',
                    color: AppColors.red,
                    onPressed: () {},
                  ),
                ),
              ],
            ),
            CalcKeypad(onKey: (_) {}),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
