import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/qty.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/voice/speech_engine.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../products/application/product_providers.dart';
import '../../products/presentation/product_text.dart';
import '../application/voice_bill.dart';
import 'voice_parts.dart';

/// How the speak screen was opened.
class VoiceBillArgs {
  const VoiceBillArgs({
    this.partyId,
    this.lines = const [],
    this.addMore = false,
  });

  /// The customer, when opened from their bill.
  final int? partyId;

  /// Lines already on the bill (from Bill from product list).
  final List<BillVoiceLine> lines;

  /// Opened from Check & save: pop with the new lines.
  final bool addMore;
}

/// What Check & save starts from.
class VoiceBillDraft {
  const VoiceBillDraft({
    required this.lines,
    required this.heard,
    this.partyId,
  });

  final List<BillVoiceLine> lines;
  final String heard;
  final int? partyId;
}

/// Speak the bill (brief §7.13.3, canvas VoiceBill): hold the mic (or tap
/// to start / stop), say the items; each finished item shows at once as a
/// line with a running total.
class VoiceBillScreen extends ConsumerStatefulWidget {
  const VoiceBillScreen({super.key, this.args = const VoiceBillArgs()});

  final VoiceBillArgs args;

  @override
  ConsumerState<VoiceBillScreen> createState() => _VoiceBillScreenState();
}

class _VoiceBillScreenState extends ConsumerState<VoiceBillScreen> {
  late final SpeechEngine _speech;
  String? _locale;
  bool _offline = true;
  bool _ready = false;
  bool _micDenied = false;
  bool _listening = false;
  bool _tip = false;
  Timer? _tipTimer;
  double _level = 0;

  /// What was said, one part per press, and what is being said now.
  final _said = <String>[];
  String _live = '';

  @override
  void initState() {
    super.initState();
    _speech = ref.read(speechEngineProvider);
    unawaited(_prepare());
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    unawaited(_speech.cancel());
    super.dispose();
  }

  bool get _tapMode => ref.read(appPrefsProvider)[PrefKeys.voiceMic] == 'tap';

  Future<void> _prepare() async {
    final prefs = ref.read(appPrefsProvider);
    final ready = await _speech.prepare(prefs[PrefKeys.voiceLang] ?? 'auto');
    if (!mounted) return;
    setState(() {
      _ready = ready.ok;
      _micDenied = !ready.ok;
      _locale = ready.localeId;
      _offline = ready.offline;
    });
    if (!ready.ok) return;
    if (!ready.offline && !prefs.flag(PrefKeys.voiceOnlineNotice)) {
      await showVoiceOnlineNotice(context, ref);
      if (!mounted) return;
    }
    if (!prefs.flag(PrefKeys.voiceBillTip)) {
      unawaited(
        ref
            .read(appPrefsProvider.notifier)
            .setFlag(PrefKeys.voiceBillTip, true),
      );
      setState(() => _tip = true);
      _tipTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _tip = false);
      });
    }
  }

  Future<void> _start() async {
    final locale = _locale;
    if (locale == null || _listening) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _listening = true;
      _tip = false;
      _live = '';
    });
    await _speech.start(
      localeId: locale,
      onText: (text, done) {
        if (!mounted) return;
        setState(() {
          if (done) {
            if (text.trim().isNotEmpty) _said.add(text.trim());
            _live = '';
            _listening = false;
            _level = 0;
          } else {
            _live = text;
          }
        });
      },
      onLevel: (l) {
        if (mounted) setState(() => _level = l);
      },
    );
  }

  Future<void> _stop() async {
    if (!_listening) return;
    await _speech.stop();
  }

  String get _heard =>
      [..._said, if (_live.trim().isNotEmpty) _live].join(', ');

  List<BillVoiceLine> _spoken() {
    final text = _heard;
    if (text.trim().isEmpty) return const [];
    final prefs = ref.read(appPrefsProvider);
    return voiceBillLines(
      text,
      products: ref.read(productsProvider).value ?? const <Product>[],
      aliases: ref.read(productAliasesProvider).value ?? const {},
      priceCheck: prefs[PrefKeys.voicePriceCheck] != 'false',
    );
  }

  Future<void> _done() async {
    final lines = _spoken();
    if (lines.isEmpty) return;
    if (widget.args.addMore) {
      Navigator.of(context).pop(lines);
      return;
    }
    context.pushReplacement(
      Routes.voiceBillCheck,
      extra: VoiceBillDraft(
        lines: [...widget.args.lines, ...lines],
        heard: _said.join(', '),
        partyId: widget.args.partyId,
      ),
    );
  }

  /// Back while listening stops and keeps the lines; with lines, asks
  /// before throwing them away.
  Future<void> _leave() async {
    if (_listening) {
      await _stop();
      return;
    }
    if (_said.isEmpty || widget.args.addMore) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final l10n = context.l10n;
    final discard = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l10n.discardThisBill),
        content: Text(l10n.discardBillBody),
        actions: [
          TextButton(
            key: const Key('voiceBillKeep'),
            onPressed: () => Navigator.pop(d, false),
            child: Text(l10n.keep),
          ),
          TextButton(
            key: const Key('voiceBillDiscard'),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            onPressed: () => Navigator.pop(d, true),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Lines follow the products as they load.
    ref
      ..watch(productsProvider)
      ..watch(productAliasesProvider);
    final lines = [...widget.args.lines, ..._spoken()];
    final tapMode = _tapMode;
    final canCheck = !_listening && lines.isNotEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: voiceInk,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.voiceBill,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              l10n.voiceBillSub,
                              style: const TextStyle(
                                color: voiceMuted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      VoiceRoundButton(
                        key: const Key('voiceBillClose'),
                        icon: Icons.close_rounded,
                        tooltip: l10n.close,
                        onTap: _leave,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                    children: [
                      if (_heard.isNotEmpty || _micDenied)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            _micDenied ? l10n.micDenied : '“$_heard”',
                            key: const Key('voiceBillHeard'),
                            style: TextStyle(
                              color: _micDenied ? voiceMuted : Colors.white,
                              fontSize: 19,
                              height: 1.35,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      if (_listening) ...[
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: VoiceBars(level: _level),
                          ),
                        ),
                      ],
                      if (lines.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _SoFarCard(
                          lines: lines,
                          speaking: _listening && _live.trim().isNotEmpty,
                        ),
                      ],
                    ],
                  ),
                ),
                if (_tip)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                    child: Container(
                      key: const Key('voiceBillTip'),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n.voiceBillTip,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                if (canCheck)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        key: const Key('voiceBillCheck'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.ink,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: const TextStyle(
                            fontFamily: AppFonts.body,
                            fontFamilyFallback: AppFonts.fallback,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: _done,
                        icon: const Icon(Icons.fact_check_outlined),
                        label: Text(
                          widget.args.addMore ? l10n.done : l10n.checkAndSave,
                        ),
                      ),
                    ),
                  ),
                _MicButton(
                  listening: _listening,
                  level: _level,
                  enabled: _ready,
                  onDown: tapMode ? null : _start,
                  onUp: tapMode ? null : _stop,
                  onTap: !tapMode
                      ? null
                      : _listening
                      ? _stop
                      : _start,
                  tooltip: l10n.holdToTalk,
                ),
                const SizedBox(height: 12),
                Text(
                  _listening
                      ? (tapMode ? l10n.listeningTapStop : l10n.listeningLift)
                      : (tapMode ? l10n.tapMicToStart : l10n.holdMicToSpeak),
                  key: const Key('voiceBillHint'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _offline ? l10n.worksOfflineLangs : l10n.needsInternetLangs,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: voiceMuted, fontSize: 12.5),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The big saffron mic: hold to talk, or tap to start / stop.
class _MicButton extends StatelessWidget {
  const _MicButton({
    required this.listening,
    required this.level,
    required this.enabled,
    required this.tooltip,
    this.onDown,
    this.onUp,
    this.onTap,
  });

  final bool listening;
  final double level;
  final bool enabled;
  final String tooltip;
  final VoidCallback? onDown;
  final VoidCallback? onUp;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final size = 92.0 + (listening ? 10 * level : 0);
    return Center(
      child: Semantics(
        button: true,
        label: tooltip,
        child: Listener(
          onPointerDown: enabled && onDown != null ? (_) => onDown!() : null,
          onPointerUp: enabled && onUp != null ? (_) => onUp!() : null,
          onPointerCancel: enabled && onUp != null ? (_) => onUp!() : null,
          child: GestureDetector(
            key: const Key('voiceBillMic'),
            onTap: enabled ? onTap : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: enabled
                    ? AppColors.saffron
                    : AppColors.saffron.withValues(alpha: 0.4),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.saffron.withValues(
                      alpha: listening ? 0.55 : 0.3,
                    ),
                    blurRadius: listening ? 36 : 22,
                    spreadRadius: listening ? 6 : 0,
                  ),
                ],
              ),
              child: Icon(
                listening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                size: 40,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "BILL SO FAR · 3": the lines with their amounts and the total; the line
/// being spoken shows a grey shimmer where its price goes.
class _SoFarCard extends ConsumerWidget {
  const _SoFarCard({required this.lines, required this.speaking});

  final List<BillVoiceLine> lines;
  final bool speaking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final total = lines.fold(0, (t, l) => t + (l.price ?? 0));
    const caps = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.7,
      color: AppColors.muted,
    );
    return Container(
      key: const Key('voiceBillSoFar'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.billSoFar(lines.length), style: caps),
                Text(l10n.amountCol, style: caps),
              ],
            ),
          ),
          for (final (i, l) in lines.indexed) ...[
            if (i > 0)
              const Divider(height: 1, indent: 14, color: AppColors.separator),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          voiceQtyText(l10n, l.qty, l.unit),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (l.price case final p?)
                    AmountText(
                      symbol: fmt.parts(p).symbol,
                      number: fmt.parts(p).number,
                      size: 16,
                      symbolSize: 11,
                      color: l.amber ? AppColors.amber : AppColors.ink,
                    )
                  else if (speaking && i == lines.length - 1)
                    const _Shimmer()
                  else
                    Text(
                      l10n.priceNotHeard,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.amber,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ],
          Container(
            color: const Color(0xFFF8F6F1),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.total,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                AmountText(
                  key: const Key('voiceBillTotal'),
                  symbol: fmt.parts(total).symbol,
                  number: fmt.parts(total).number,
                  size: 19,
                  symbolSize: 12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "½ kg", "2 litre", "12 piece".
String voiceQtyText(AppLocalizations l10n, int qty, String unit) {
  final q = switch ((qty, unit)) {
    (500, 'kg' || 'litre') => '½',
    (250, 'kg' || 'litre') => '¼',
    (1500, 'kg' || 'litre') => '1½',
    _ => qtyText(qty),
  };
  return '$q ${unitLabel(l10n, unit)}';
}

class _Shimmer extends StatefulWidget {
  const _Shimmer();

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: Tween(begin: 0.45, end: 1.0).animate(_c),
    child: Container(
      key: const Key('voiceBillShimmer'),
      width: 64,
      height: 22,
      decoration: BoxDecoration(
        color: const Color(0xFFE6E8F2),
        borderRadius: BorderRadius.circular(6),
      ),
    ),
  );
}
