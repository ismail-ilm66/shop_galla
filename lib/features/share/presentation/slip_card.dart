import 'package:flutter/material.dart';

import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../data/db/app_database.dart';
import '../application/slip_data.dart';

/// The entry slip (brief §7.1 #16, §10.1). Self-contained, so it renders
/// the same on screen and off screen (no Theme or MediaQuery needed):
/// shop, entry, balances, pay-by date, payment QR, entry number, "Made
/// with Galla".
class SlipCard extends StatelessWidget {
  const SlipCard({
    super.key,
    required this.data,
    required this.l10n,
    required this.fmt,
  });

  final SlipData data;
  final AppLocalizations l10n;
  final MoneyFormat fmt;

  static const _font = AppFonts.body;
  static const _display = AppFonts.display;

  @override
  Widget build(BuildContext context) {
    final e = data.entry;
    final p = data.party;
    final rtl = const {'ur', 'ar', 'sd', 'ps'}.contains(l10n.localeName);
    final raises = switch (e.kind) {
      EntryKind.gave || EntryKind.bought || EntryKind.opening => true,
      _ => false,
    };
    final color = raises ? AppColors.red : AppColors.green;
    final headline = switch (e.kind) {
      EntryKind.gave => l10n.slipCreditEntry,
      EntryKind.got => l10n.slipPaymentReceived,
      EntryKind.bought => l10n.slipPurchase,
      EntryKind.paid => l10n.slipPaymentMade,
      _ => l10n.slipOpening,
    };
    final what = data.items.isNotEmpty
        ? data.items.map((i) => i.name).join(', ')
        : (e.note?.trim() ?? '');
    final shopLine = [
      if ((data.business.address ?? '').trim().isNotEmpty)
        data.business.address!.trim(),
      if ((data.business.phone ?? '').trim().isNotEmpty)
        data.business.phone!.trim(),
    ].join(' · ');
    final after = data.after;
    final customer = p.kind.isCustomer;
    final (afterLabel, afterValue) = !customer
        ? (l10n.balanceNow, fmt.format(after.abs()))
        : after > 0
        ? (l10n.totalDueNow, fmt.format(after))
        : after < 0
        ? (l10n.advanceNow, fmt.format(-after))
        : (l10n.allSettled, fmt.format(0));
    final due = customer && after > 0 ? (e.dueDate ?? p.dueDate) : null;
    final amount = fmt.parts(e.amount);

    TextStyle t(
      double size, {
      FontWeight weight = FontWeight.w400,
      Color color = AppColors.ink,
      String family = _font,
      double spacing = 0,
    }) => TextStyle(
      fontFamily: family,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: spacing,
      fontFeatures: AppFonts.tabular,
      decoration: TextDecoration.none,
      height: 1.3,
    );

    Widget row(String label, String value, {bool strong = false, Color? c}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: t(13.5, color: AppColors.muted)),
              ),
              Text(
                value,
                style: t(
                  strong ? 16 : 14,
                  weight: strong ? FontWeight.w700 : FontWeight.w600,
                  color: c ?? AppColors.ink,
                  family: _display,
                ),
              ),
            ],
          ),
        );

    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: DefaultTextStyle(
        style: t(14),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: AppColors.indigo,
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.business.name,
                      style: t(
                        20,
                        weight: FontWeight.w700,
                        color: Colors.white,
                        family: _display,
                      ),
                    ),
                    if (shopLine.isNotEmpty)
                      Text(
                        shopLine,
                        style: t(12.5, color: AppColors.splashTagline),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        headline,
                        style: t(
                          12,
                          weight: FontWeight.w700,
                          color: color,
                          spacing: 0.8,
                        ),
                      ),
                    ),
                    Text(
                      '${shortDate(l10n, e.date)} · ${timeOfDay(l10n, e.date)}',
                      style: t(12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, style: t(17, weight: FontWeight.w700)),
                          if (what.isNotEmpty)
                            Text(
                              what,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: t(13.5, color: AppColors.muted),
                            ),
                          const SizedBox(height: 6),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${amount.symbol} ',
                                    style: t(
                                      18,
                                      weight: FontWeight.w600,
                                      color: color,
                                      family: _display,
                                    ),
                                  ),
                                  TextSpan(
                                    text: amount.number,
                                    style: t(
                                      34,
                                      weight: FontWeight.w700,
                                      color: color,
                                      family: _display,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (data.qr != null) ...[
                      const SizedBox(width: 12),
                      Column(
                        children: [
                          Container(
                            width: 84,
                            height: 84,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.cardBorder),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: RawImage(
                              image: data.qr,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.scanToPay,
                            style: t(11, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: _Dashes(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    if (e.kind != EntryKind.opening)
                      row(l10n.previousBalance, fmt.format(data.before.abs())),
                    row(
                      afterLabel,
                      afterValue,
                      strong: true,
                      c: customer && after > 0 ? AppColors.red : null,
                    ),
                    if (due != null)
                      row(
                        l10n.pleasePayBy,
                        shortDate(l10n, due),
                        c: AppColors.amber,
                      ),
                  ],
                ),
              ),
              if (data.payTo.isNotEmpty && customer)
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF0FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.payVia(data.payTo.join(' · ')),
                    style: t(
                      13,
                      weight: FontWeight.w600,
                      color: AppColors.indigo,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.entryNo(data.number),
                        style: t(11.5, color: AppColors.muted),
                      ),
                    ),
                    Text(
                      l10n.madeWithGalla,
                      style: t(
                        11.5,
                        weight: FontWeight.w600,
                        color: AppColors.indigo,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dashes extends StatelessWidget {
  const _Dashes();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final n = (c.maxWidth / 8).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < n; i++)
              const SizedBox(
                width: 4,
                height: 1.2,
                child: ColoredBox(color: AppColors.dashed),
              ),
          ],
        );
      },
    );
  }
}
