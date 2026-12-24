import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../core/l10n/dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money_format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/toast.dart';
import '../../share/application/slip_actions.dart';
import '../../settings/application/rate_prompt.dart';
import '../application/saved_entry.dart';

/// Entry saved (udhaar) / Payment received (brief §7.12 #48–49).
///
/// The entry is already saved. Closes by itself after 3 s; a tap anywhere,
/// Done or Back closes at once and never re-opens the form.
class SuccessScreen extends ConsumerStatefulWidget {
  const SuccessScreen({super.key, required this.saved});

  final SavedEntry saved;

  static const autoClose = Duration(seconds: 3);
  static const undoWindow = Duration(seconds: 5);

  @override
  ConsumerState<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends ConsumerState<SuccessScreen>
    with TickerProviderStateMixin {
  late final _timer = AnimationController(
    vsync: this,
    duration: SuccessScreen.autoClose,
  );
  late final _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  late final _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  final _shownAt = DateTime.now();
  bool _closing = false;
  ScaffoldMessengerState? _messenger;

  SavedEntry get s => widget.saved;

  @override
  void initState() {
    super.initState();
    HapticFeedback.lightImpact();
    // Settings → Sounds (off by default): a soft tick when money comes in.
    final moneyIn = switch (s.entry.kind) {
      EntryKind.got || EntryKind.cashIn => true,
      _ => false,
    };
    if (moneyIn && ref.read(appPrefsProvider).flag(PrefKeys.sounds)) {
      SystemSound.play(SystemSoundType.click);
    }
    // Brief §12 happy moments: a khata becomes clear, a big payment.
    if (s.cleared || (moneyIn && s.entry.amount >= bigPayment)) {
      final read = ref.read;
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (mounted) maybeAskForReview(read);
      });
    }
    _timer.addStatusListener((st) {
      if (st == AnimationStatus.completed) _close();
    });
  }

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.maybeOf(context);
    if (_started) return;
    _started = true;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _pop.value = 1;
    } else {
      _pop.forward();
      if (s.moneyIn) _confetti.forward();
    }
    _timer.forward();
  }

  @override
  void dispose() {
    _timer.dispose();
    _pop.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _close() {
    if (_closing || !mounted) return;
    _closing = true;
    _timer.stop();
    if (context.canPop()) context.pop();
  }

  /// After the screen goes: Undo for what is left of the 5 s.
  void _afterClose() {
    if (!s.undoable) return;
    final left = SuccessScreen.undoWindow - DateTime.now().difference(_shownAt);
    final messenger = _messenger;
    if (messenger == null) return;
    final l10n = context.l10n;
    final fmt = ref.read(moneyFormatProvider);
    final ledger = ref.read(ledgerRepositoryProvider);
    final id = s.entry.id;
    final removed = l10n.entryRemoved;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          // Flutter keeps a snackbar with an action up until tapped unless
          // told otherwise; Undo here lasts only its window.
          persist: false,
          content: Text(l10n.amountSaved(fmt.format(s.entry.amount))),
          duration: left < const Duration(seconds: 2)
              ? const Duration(seconds: 2)
              : left,
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () async {
              await ledger.discardNew(id);
              messenger.showSnackBar(SnackBar(content: Text(removed)));
            },
          ),
        ),
      );
  }

  Future<void> _sendSlip() async {
    _timer.stop();
    final l10n = context.l10n;
    if (s.party == null) return;
    final ok = await shareSlip(context, ref, s.entry.id, SlipTarget.whatsapp);
    if (!ok && mounted) showToast(context, l10n.sentToOtherApps);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final e = s.entry;
    final p = s.party;
    final amount = fmt.format(e.amount);
    final name = p?.name ?? '';
    final first = name.split(RegExp(r'\s+')).first;
    final color = s.moneyIn ? AppColors.green : AppColors.red;
    final tint = s.moneyIn ? const Color(0xFFE3F3EB) : const Color(0xFFFCEDEC);
    final title = s.cleared
        ? l10n.ledgerClear(first)
        : switch (e.kind) {
            EntryKind.gave => l10n.creditSaved,
            EntryKind.bought => l10n.purchaseSaved,
            EntryKind.got => l10n.paymentReceived,
            EntryKind.cashIn => e.isSale ? l10n.saleSaved : l10n.cashInSaved,
            EntryKind.cashOut => l10n.cashOutSaved,
            EntryKind.expense => l10n.expenseSaved,
            _ => l10n.paymentSaved,
          };
    final acc = s.account?.name;
    final subtitle = switch (e.kind) {
      _ when p == null && acc != null =>
        s.moneyIn
            ? l10n.cashAmountIn(amount, acc)
            : l10n.cashAmountOut(amount, acc),
      EntryKind.gave || EntryKind.bought => l10n.writtenInLedger(amount, name),
      EntryKind.got =>
        l10n.partyPaidAmount(name, amount) + (acc == null ? '' : ' · $acc'),
      _ => l10n.youPaidAmount(amount, name) + (acc == null ? '' : ' · $acc'),
    };

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _afterClose();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _close,
          child: Stack(
            children: [
              if (s.moneyIn) _Confetti(animation: _confetti),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    ScaleTransition(
                      scale: CurvedAnimation(
                        parent: _pop,
                        curve: Curves.easeOutBack,
                      ),
                      child: Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          color: tint,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 46,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                    _DetailsCard(saved: s, fmt: fmt),
                    const Spacer(flex: 5),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      child: Column(
                        children: [
                          if (p?.phone != null) ...[
                            BigButton(
                              key: const Key('sendSlipButton'),
                              label: s.moneyIn
                                  ? l10n.sendThankYouSlip
                                  : l10n.sendSlipTo(first),
                              icon: Icons.chat_rounded,
                              color: const Color(0xFF25D366),
                              foreground: const Color(0xFF073B1E),
                              onPressed: _sendSlip,
                            ),
                            const SizedBox(height: 10),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: BigButton(
                                  key: const Key('addAnotherButton'),
                                  label: l10n.addAnother,
                                  color: Colors.white,
                                  foreground: AppColors.ink,
                                  border: const Color(0xFFDAD5CA),
                                  onPressed: () {
                                    _closing = true;
                                    _timer.stop();
                                    context.pushReplacement(s.againLocation);
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Stack(
                                  children: [
                                    BigButton(
                                      key: const Key('doneButton'),
                                      label: l10n.done,
                                      color: AppColors.indigo,
                                      onPressed: _close,
                                    ),
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      child: ClipRRect(
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              bottom: Radius.circular(16),
                                            ),
                                        child: AnimatedBuilder(
                                          animation: _timer,
                                          builder: (context, _) =>
                                              FractionallySizedBox(
                                                alignment: AlignmentDirectional
                                                    .centerStart,
                                                widthFactor: _timer.value,
                                                child: Container(
                                                  height: 4,
                                                  color: AppColors.saffron,
                                                ),
                                              ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l10n.closesByItself,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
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

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.saved, required this.fmt});

  final SavedEntry saved;
  final MoneyFormat fmt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = saved.party;
    if (p == null) return _accountOnly(l10n);
    final rows = <Widget>[];
    final b = p.balance;
    final balance = fmt.parts(b.abs());
    final balanceColor = b > 0
        ? AppColors.red
        : (b < 0 ? AppColors.green : AppColors.muted);
    rows.add(
      _row(
        saved.moneyIn ? l10n.balanceLeft : l10n.newBalance,
        AmountText(
          symbol: balance.symbol,
          number: b < 0 ? '${balance.number} ${l10n.advance}' : balance.number,
          size: 17,
          symbolSize: 12,
          color: balanceColor,
        ),
      ),
    );
    final due = saved.entry.dueDate ?? (saved.moneyIn ? null : p.dueDate);
    if (!saved.moneyIn && due != null) {
      rows.add(
        _row(
          p.kind.isCustomer ? l10n.pleasePayBy : l10n.dueDate,
          Text(
            shortDate(l10n, due),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      );
    }
    final a = saved.account;
    if (saved.moneyIn && a != null) {
      rows.add(
        _row(
          saved.entry.kind == EntryKind.got ? l10n.addedTo : l10n.takenFrom,
          Text(
            '${a.name} · ${fmt.format(a.balance)}',
            maxLines: 1,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      );
    }
    return _card(rows);
  }

  /// Cash in / out and expenses: the account's new balance.
  Widget _accountOnly(AppLocalizations l10n) {
    final a = saved.account;
    if (a == null) return const SizedBox(height: 8);
    return _card([
      _row(
        a.type == AccountType.cash ? l10n.cashInHandNow : a.name,
        Text(
          fmt.format(a.balance),
          key: const Key('successAccountBalance'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    ]);
  }

  Widget _card(List<Widget> rows) => Container(
    margin: const EdgeInsets.fromLTRB(24, 26, 24, 0),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.cardBorder),
    ),
    child: Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: AppColors.separator),
          rows[i],
        ],
      ],
    ),
  );

  Widget _row(String label, Widget value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            style: const TextStyle(fontSize: 14, color: AppColors.muted),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FittedBox(fit: BoxFit.scaleDown, child: value),
          ),
        ),
      ],
    ),
  );
}

/// At most 8 pieces that fall once (brief §7.12: light, no loop).
class _Confetti extends StatelessWidget {
  const _Confetti({required this.animation});

  final Animation<double> animation;

  static const _colors = [
    AppColors.saffron,
    AppColors.green,
    AppColors.indigo,
    Color(0xFFE85D75),
  ];

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(animation.value),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final rnd = Random(7);
    final paint = Paint();
    for (var i = 0; i < 8; i++) {
      final x = size.width * (0.12 + 0.76 * rnd.nextDouble());
      final drift = (rnd.nextDouble() - 0.5) * 60;
      final y = -20 + (size.height * 0.55) * Curves.easeIn.transform(t);
      paint.color = _Confetti._colors[i % _Confetti._colors.length].withValues(
        alpha: 1 - t,
      );
      canvas
        ..save()
        ..translate(x + drift * t, y + i * 14)
        ..rotate(t * 6 + i);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-5, -3, 10, 6),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
