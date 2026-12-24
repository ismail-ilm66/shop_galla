import 'dart:async';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/formatters.dart';
import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/domain/party_kind.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/voice/speech_engine.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/entry_draft.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/party_avatar.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../bill/presentation/customer_picker.dart';
import '../../entries/application/entry_rules.dart';
import '../../entries/application/saved_entry.dart';
import '../../entries/presentation/add_entry_screen.dart';
import '../../entries/presentation/entry_text.dart';
import '../../entries/presentation/over_limit_sheet.dart';
import '../domain/voice_entry_parser.dart';
import 'voice_parts.dart';

/// Voice entry (brief §7.2 #8, canvas VoiceEntry): listens as soon as it
/// opens, shows what Galla understood and saves after 2 s unless Edit is
/// tapped. Not sure who it is → the closest names to pick from.
class VoiceEntryScreen extends ConsumerStatefulWidget {
  const VoiceEntryScreen({super.key});

  @override
  ConsumerState<VoiceEntryScreen> createState() => _VoiceEntryScreenState();
}

class _VoiceEntryScreenState extends ConsumerState<VoiceEntryScreen>
    with SingleTickerProviderStateMixin {
  late final SpeechEngine _speech;
  late final AnimationController _countdown =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) unawaited(_save());
        });

  String? _locale;
  bool _listening = false;
  bool _micDenied = false;
  double _level = 0;
  String _heard = '';
  VoiceEntry? _entry;
  Party? _party;
  List<Party> _choices = const [];
  VoiceVerb? _verb;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _speech = ref.read(speechEngineProvider);
    unawaited(_begin());
  }

  @override
  void dispose() {
    _countdown.dispose();
    unawaited(_speech.cancel());
    super.dispose();
  }

  Future<void> _begin() async {
    final prefs = ref.read(appPrefsProvider);
    final ready = await _speech.prepare(prefs[PrefKeys.voiceLang] ?? 'auto');
    if (!mounted) return;
    if (!ready.ok) {
      setState(() => _micDenied = true);
      return;
    }
    _locale = ready.localeId;
    if (!ready.offline && !prefs.flag(PrefKeys.voiceOnlineNotice)) {
      await showVoiceOnlineNotice(context, ref);
      if (!mounted) return;
    }
    await _listen();
  }

  Future<void> _listen() async {
    final locale = _locale;
    if (locale == null || _listening) return;
    _countdown.reset();
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _listening = true;
      _heard = '';
      _entry = null;
      _party = null;
      _choices = const [];
      _verb = null;
    });
    await _speech.start(
      localeId: locale,
      onText: (text, done) {
        if (!mounted) return;
        setState(() => _heard = text);
        if (done) unawaited(_understand(text));
      },
      onLevel: (l) {
        if (mounted) setState(() => _level = l);
      },
    );
  }

  Future<void> _understand(String text) async {
    setState(() {
      _listening = false;
      _level = 0;
    });
    final entry = parseVoiceEntry(text);
    final db = ref.read(databaseProvider);
    final biz = ref.read(businessIdProvider);
    final parties = await (db.select(
      db.parties,
    )..where((p) => p.businessId.equals(biz) & p.deletedAt.isNull())).get();
    final name = entry.name;
    Party? party;
    var choices = const <Party>[];
    if (name != null) {
      final (sure, close) = matchPartyName(name, [
        for (final p in parties) (p.id, p.name),
      ]);
      party = parties.where((p) => p.id == sure).firstOrNull;
      choices = [for (final id in close) parties.firstWhere((p) => p.id == id)];
    }
    if (!mounted) return;
    setState(() {
      _entry = entry;
      _party = party;
      _choices = choices;
      _verb = entry.verb;
    });
    _maybeCount();
  }

  /// Everything is known: count down to saving.
  void _maybeCount() {
    if (_ready) {
      unawaited(_countdown.forward(from: 0));
    } else {
      _countdown.reset();
    }
  }

  bool get _ready =>
      _party != null && (_entry?.amount ?? 0) > 0 && _verb != null;

  EntryKind? get _kind {
    final p = _party;
    final v = _verb;
    if (p == null || v == null) return null;
    return switch ((p.kind, v)) {
      (PartyKind.customer, VoiceVerb.give) => EntryKind.gave,
      (PartyKind.customer, VoiceVerb.take) => EntryKind.got,
      (PartyKind.supplier, VoiceVerb.give) => EntryKind.paid,
      (PartyKind.supplier, VoiceVerb.take) => EntryKind.bought,
    };
  }

  void _pick(Party p) {
    setState(() {
      _party = p;
      _choices = const [];
    });
    _maybeCount();
  }

  Future<void> _someoneElse() async {
    _countdown.reset();
    final kind =
        _verb == VoiceVerb.give &&
            (_entry?.heard.toLowerCase().contains('paid') ?? false)
        ? PartyKind.supplier
        : PartyKind.customer;
    final p = await pickParty(context, kind);
    if (p != null && mounted) _pick(p);
  }

  Future<void> _edit() async {
    _countdown.stop();
    var party = _party;
    if (party == null) {
      party = await pickParty(context, PartyKind.customer);
      if (party == null || !mounted) return;
      setState(() => _party = party);
    }
    final kind =
        _kind ??
        (party.kind == PartyKind.customer ? EntryKind.gave : EntryKind.bought);
    if (!mounted) return;
    context.pushReplacement(
      Routes.addEntry(party.id, kind),
      extra: EntryPrefill(
        amount: _entry?.amount,
        note: _entry?.note,
        voiceText: _heard.isEmpty ? null : _heard,
      ),
    );
  }

  Future<void> _save() async {
    final kind = _kind;
    var amount = _entry?.amount ?? 0;
    if (_saving || kind == null || amount <= 0) return;
    _countdown.stop();
    final db = ref.read(databaseProvider);
    final party = await (db.select(
      db.parties,
    )..where((x) => x.id.equals(_party!.id))).getSingleOrNull();
    if (party == null || !mounted) return;
    if (EntryRules.overLimit(party, kind, amount)) {
      final choice = await showOverLimitSheet(
        context,
        party: party,
        amount: amount,
      );
      if (!mounted) return;
      switch (choice) {
        case null || AskToPayFirst():
          return;
        case GiveUpToLimit(amount: final a) when a > 0:
          amount = a;
        case GiveAnyway() || GiveUpToLimit():
          break;
      }
    }
    setState(() => _saving = true);
    final accounts = ref.read(accountsProvider).value;
    final cash =
        accounts?.where((a) => a.type == AccountType.cash).firstOrNull ??
        await ref.read(shopRepositoryProvider).cashAccount(party.businessId);
    final id = await ref
        .read(ledgerRepositoryProvider)
        .addEntry(
          EntryDraft(
            businessId: party.businessId,
            partyId: party.id,
            kind: kind,
            amount: amount,
            date: DateTime.now(),
            note: _entry?.note,
            accountId: EntryRules.usesAccount(kind) ? cash.id : null,
            source: EntrySource.voice,
            voiceText: _heard,
          ),
        );
    final saved = await SavedEntry.load(
      db,
      id,
      againLocation: Routes.voiceEntry,
      undoable: true,
    );
    if (!mounted) return;
    context.pushReplacement(Routes.saved, extra: saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entry = _entry;
    return AnnotatedRegion<SystemUiOverlayStyle>(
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
                            l10n.speakAnEntry,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            l10n.speakEntrySub,
                            style: const TextStyle(
                              color: voiceMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    VoiceRoundButton(
                      key: const Key('voiceClose'),
                      icon: Icons.close_rounded,
                      tooltip: l10n.close,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        _heard.isNotEmpty
                            ? '“$_heard”'
                            : _micDenied
                            ? l10n.micDenied
                            : _listening
                            ? l10n.listening
                            : l10n.tapMicToSpeak,
                        key: const Key('voiceHeard'),
                        style: TextStyle(
                          color: _heard.isEmpty ? voiceMuted : Colors.white,
                          fontSize: 22,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          if (_listening)
                            VoiceBars(level: _level)
                          else
                            VoiceMicButton(
                              key: const Key('voiceMic'),
                              label: l10n.speak,
                              onTap: _micDenied
                                  ? () {
                                      setState(() => _micDenied = false);
                                      unawaited(_begin());
                                    }
                                  : _listen,
                            ),
                        ],
                      ),
                    ),
                    if (entry != null) ...[
                      const SizedBox(height: 22),
                      _understood(context, entry),
                    ],
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: voiceGlass,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.youCanAlsoSay,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          for (final ex in [
                            l10n.voiceExampleGot,
                            l10n.voiceExampleGave,
                            l10n.voiceExamplePaid,
                          ])
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                ex,
                                style: const TextStyle(
                                  color: Color(0xFFD3D7EA),
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 52,
                      child: TextButton.icon(
                        key: const Key('voiceEdit'),
                        style: TextButton.styleFrom(
                          backgroundColor: voiceGlass,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: entry == null || _saving ? null : _edit,
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.edit),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 54,
                      child: FilledButton.icon(
                        key: const Key('voiceSaveNow'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.saffron,
                          foregroundColor: AppColors.ink,
                          disabledBackgroundColor: voiceGlass,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: _ready && !_saving ? _save : null,
                        icon: const Icon(Icons.check_rounded),
                        label: Text(l10n.saveNow),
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

  Widget _understood(BuildContext context, VoiceEntry entry) {
    final l10n = context.l10n;
    final fmt = ref.watch(moneyFormatProvider);
    final party = _party;
    final kind = _kind;
    final amount = entry.amount;
    const caps = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.7,
      color: AppColors.muted,
    );
    final nothing = entry.name == null && amount == null;

    Widget chip(String label, Key key, VoidCallback onTap) => ActionChip(
      key: key,
      label: Text(label),
      onPressed: onTap,
      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
    );

    return Container(
      key: const Key('voiceUnderstood'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.gallaUnderstood, style: caps),
          const SizedBox(height: 12),
          if (nothing)
            Text(l10n.didntCatch, key: const Key('voiceDidntCatch'))
          else ...[
            if (party != null)
              Row(
                children: [
                  PartyAvatar(name: party.name, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          party.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          entry.note == null
                              ? l10n.today
                              : l10n.noteAndDay(entry.note!, l10n.today),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (kind != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: EntryRules.raisesBalance(kind)
                                ? const Color(0xFFFCEDEC)
                                : const Color(0xFFE3F4EC),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _caps(l10n, kind),
                            key: const Key('voiceKind'),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: EntryRules.raisesBalance(kind)
                                  ? AppColors.red
                                  : AppColors.green,
                            ),
                          ),
                        ),
                      if (amount != null) ...[
                        const SizedBox(height: 4),
                        Builder(
                          builder: (context) {
                            final p = fmt.parts(amount);
                            return AmountText(
                              symbol: p.symbol,
                              number: p.number,
                              size: 22,
                              symbolSize: 13,
                              color: kind == null
                                  ? AppColors.ink
                                  : EntryRules.raisesBalance(kind)
                                  ? AppColors.red
                                  : AppColors.green,
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ],
              )
            else ...[
              Text(
                l10n.whoIsIt,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in _choices)
                    chip(p.name, ValueKey('voiceWho${p.id}'), () => _pick(p)),
                  chip(
                    l10n.someoneElse,
                    const Key('voiceSomeoneElse'),
                    _someoneElse,
                  ),
                ],
              ),
            ],
            if (party != null && _verb == null) ...[
              const SizedBox(height: 14),
              Text(
                l10n.gaveOrGot,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final v in VoiceVerb.values)
                    chip(
                      _caps(l10n, _kindFor(party.kind, v)),
                      ValueKey('voiceVerb${v.name}'),
                      () {
                        setState(() => _verb = v);
                        _maybeCount();
                      },
                    ),
                ],
              ),
            ],
            if (amount == null) ...[
              const SizedBox(height: 12),
              Text(
                l10n.sayTheAmount,
                key: const Key('voiceNoAmount'),
                style: const TextStyle(color: AppColors.amber),
              ),
            ],
            if (_ready) ...[
              const SizedBox(height: 14),
              AnimatedBuilder(
                animation: _countdown,
                builder: (context, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _countdown.value,
                        minHeight: 6,
                        color: AppColors.indigo,
                        backgroundColor: AppColors.separator,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.savingInEdit(
                        (2 - _countdown.value * 2).ceil().clamp(0, 2),
                      ),
                      key: const Key('voiceCountdown'),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  static EntryKind _kindFor(PartyKind p, VoiceVerb v) => switch ((p, v)) {
    (PartyKind.customer, VoiceVerb.give) => EntryKind.gave,
    (PartyKind.customer, VoiceVerb.take) => EntryKind.got,
    (PartyKind.supplier, VoiceVerb.give) => EntryKind.paid,
    (PartyKind.supplier, VoiceVerb.take) => EntryKind.bought,
  };

  static String _caps(AppLocalizations l10n, EntryKind k) => switch (k) {
    EntryKind.gave => l10n.youGaveCol,
    EntryKind.got => l10n.youGotCol,
    EntryKind.paid => l10n.paidCol,
    EntryKind.bought => l10n.boughtCol,
    _ => kindVerb(l10n, k).toUpperCase(),
  };
}

/// "Your voice is turned into text by Google…", once.
Future<void> showVoiceOnlineNotice(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  await ref
      .read(appPrefsProvider.notifier)
      .setFlag(PrefKeys.voiceOnlineNotice, true);
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (d) => AlertDialog(
      icon: const Icon(Icons.cloud_outlined),
      content: Text(
        l10n.voiceOnlineNotice,
        key: const Key('voiceOnlineNotice'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: Text(l10n.gotIt)),
      ],
    ),
  );
}
