import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/calculator.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/money/qty.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/voice/speech_engine.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/calc_keypad.dart';
import '../../products/application/product_providers.dart';
import '../../products/presentation/product_text.dart';
import '../application/voice_bill.dart';
import '../domain/voice_bill_parser.dart';

/// What the fix sheet gives back.
sealed class LineFix {
  const LineFix();
}

class LineSaved extends LineFix {
  const LineSaved(this.line);
  final BillVoiceLine line;
}

class LineRemoved extends LineFix {
  const LineRemoved();
}

/// Fix one line (brief §7.13.5, canvas VoiceBillFix). Also adds a typed
/// item when [line] has no name.
Future<LineFix?> showVoiceLineSheet(
  BuildContext context,
  BillVoiceLine line, {
  bool canRemove = true,
}) => showModalBottomSheet<LineFix>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => VoiceLineSheet(line: line, canRemove: canRemove),
);

class VoiceLineSheet extends ConsumerStatefulWidget {
  const VoiceLineSheet({super.key, required this.line, this.canRemove = true});

  final BillVoiceLine line;
  final bool canRemove;

  @override
  ConsumerState<VoiceLineSheet> createState() => _VoiceLineSheetState();
}

class _VoiceLineSheetState extends ConsumerState<VoiceLineSheet> {
  late BillVoiceLine _line = widget.line.copy();
  late final _name = TextEditingController(text: widget.line.name);
  late final _qty = TextEditingController(text: qtyText(widget.line.qty));
  late CalcBuffer _price = widget.line.price == null
      ? const CalcBuffer()
      : CalcBuffer.fromMinor(widget.line.price!);
  late final bool _typed = widget.line.heard.isEmpty;
  late List<Product> _choices = _startChoices();
  late final SpeechEngine _speech;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    _speech = ref.read(speechEngineProvider);
  }

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    if (_listening) unawaited(_speech.cancel());
    super.dispose();
  }

  List<Product> _startChoices() {
    final l = widget.line;
    if (l.choices.isNotEmpty) return l.choices;
    if (l.product case final p?) return [p];
    return const [];
  }

  int? get _q => FixedPoint.parse(_qty.text, 3, round: true);

  /// Close products for a typed name.
  void _search(String text) {
    final all = ref.read(productsProvider).value ?? const <Product>[];
    final aliases = ref.read(productAliasesProvider).value ?? const {};
    final t = text.trim().toLowerCase();
    if (t.isEmpty) {
      setState(() => _choices = const []);
      return;
    }
    final (sure, close) = matchName(t, voiceCatalog(all, aliases));
    final ids = [?sure?.id, for (final c in close) c.id];
    setState(() {
      _choices = [for (final id in ids) all.firstWhere((p) => p.id == id)];
      if (_line.product != null && !ids.contains(_line.product!.id)) {
        _line.product = null;
      }
    });
  }

  void _pick(Product? p) {
    setState(() {
      _line.product = p;
      if (p == null) {
        if (!_typed) _name.text = _line.name;
        return;
      }
      _name.text = p.name;
      final q = _q;
      if (p.unit != _line.unit && q != null) {
        final f = convertUnit(_line.unit, p.unit);
        if (f != null) {
          _qty.text = qtyText((q * f).round());
          _line.unit = p.unit;
        }
      }
      if (_typed) _line.unit = p.unit;
    });
  }

  /// Re-records only this line.
  Future<void> _sayAgain() async {
    if (_listening) {
      await _speech.stop();
      return;
    }
    final prefs = ref.read(appPrefsProvider);
    final ready = await _speech.prepare(prefs[PrefKeys.voiceLang] ?? 'auto');
    if (!ready.ok || !mounted) return;
    setState(() => _listening = true);
    await _speech.start(
      localeId: ready.localeId!,
      onText: (text, done) {
        if (!done || !mounted) return;
        setState(() => _listening = false);
        final lines = voiceBillLines(
          text,
          products: ref.read(productsProvider).value ?? const <Product>[],
          aliases: ref.read(productAliasesProvider).value ?? const {},
          priceCheck: false,
        );
        if (lines.isEmpty) return;
        final l = lines.first;
        setState(() {
          _line = l;
          _name.text = l.name;
          _qty.text = qtyText(l.qty);
          _price = l.price == null
              ? const CalcBuffer()
              : CalcBuffer.fromMinor(l.price!);
          _choices = l.choices.isNotEmpty ? l.choices : [?l.product];
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final product = _line.product;
    final q = _q;
    final price = _price.evaluate();
    final name = _name.text.trim();
    final ok =
        q != null && q > 0 && price != null && price > 0 && name.isNotEmpty;
    final last = product == null || q == null
        ? null
        : lastPriceFor(product, q, _line.unit);
    final lastText = last == null
        ? null
        : product!.lastSoldAt == null
        ? l10n.lastPriceFor(fmt.format(last))
        : l10n.lastSoldFor(
            fmt.format(last),
            monthDay(l10n, product.lastSoldAt!),
          );
    const label = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColors.muted,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _typed ? l10n.typeAnItem : l10n.fixThisLine,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  if (widget.canRemove && !_typed)
                    TextButton.icon(
                      key: const Key('fixRemove'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.red,
                      ),
                      onPressed: () =>
                          Navigator.pop(context, const LineRemoved()),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text(l10n.removeLine),
                    ),
                ],
              ),
              if (_line.heard.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  l10n.heardText(_line.heard),
                  key: const Key('fixHeard'),
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
              const SizedBox(height: 14),
              if (_typed || product == null) ...[
                TextField(
                  key: const Key('fixName'),
                  controller: _name,
                  autofocus: _typed,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l10n.itemName),
                  onChanged: (t) {
                    if (_typed) {
                      _search(t);
                    } else {
                      setState(() {});
                    }
                  },
                ),
                const SizedBox(height: 12),
              ],
              if (_choices.isNotEmpty || !_typed) ...[
                Text(l10n.whichItem.toUpperCase(), style: label),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final p in _choices)
                      ChoiceChip(
                        key: ValueKey('fixChoice${p.id}'),
                        label: Text(p.name),
                        selected: product?.id == p.id,
                        onSelected: (_) => _pick(p),
                      ),
                    ChoiceChip(
                      key: const Key('fixNewItem'),
                      label: Text(l10n.newItem),
                      selected: product == null,
                      onSelected: (_) => _pick(null),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.quantity, style: label),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                key: const Key('fixQty'),
                                controller: _qty,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9.٠-٩۰-۹]'),
                                  ),
                                  LengthLimitingTextInputFormatter(9),
                                ],
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 6),
                            DropdownButton<String>(
                              key: const Key('fixUnit'),
                              value: productUnits.contains(_line.unit)
                                  ? _line.unit
                                  : 'piece',
                              underline: const SizedBox.shrink(),
                              items: [
                                for (final u in productUnits)
                                  DropdownMenuItem(
                                    value: u,
                                    child: Text(unitLabel(l10n, u)),
                                  ),
                              ],
                              onChanged: product != null
                                  ? null
                                  : (u) => setState(
                                      () => _line.unit = u ?? _line.unit,
                                    ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.priceIn(fmt.currency.symbol), style: label),
                        const SizedBox(height: 5),
                        Container(
                          key: const Key('fixPrice'),
                          height: 48,
                          alignment: AlignmentDirectional.centerStart,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.indigo,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _price.text,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (lastText != null) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: InkWell(
                    key: const Key('fixLastPrice'),
                    onTap: () =>
                        setState(() => _price = CalcBuffer.fromMinor(last!)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        lastText,
                        style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              CalcKeypad(
                keyHeight: 46,
                onKey: (k) => setState(() => _price = _price.press(k)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton.icon(
                        key: const Key('fixSayAgain'),
                        onPressed: _sayAgain,
                        icon: Icon(
                          _listening
                              ? Icons.graphic_eq_rounded
                              : Icons.mic_none_rounded,
                          size: 20,
                        ),
                        label: Text(
                          _listening ? l10n.listening : l10n.sayAgain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: FilledButton(
                        key: const Key('fixSave'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.indigo,
                        ),
                        onPressed: ok
                            ? () {
                                final out = _line.copy()
                                  ..name = product?.name ?? name
                                  ..qty = q
                                  ..price = price
                                  ..choices = const []
                                  ..issue = LineIssue.none
                                  ..lastPrice = last;
                                Navigator.pop(context, LineSaved(out));
                              }
                            : null,
                        child: Text(l10n.saveLine),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
