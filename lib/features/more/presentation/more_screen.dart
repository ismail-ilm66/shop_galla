import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/prefs.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/currency.dart';
import '../../../core/region/phone.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/product_repository.dart';
import '../../products/application/product_providers.dart';
import '../../scan/application/pending_bills.dart';
import '../../backup/application/backup_controller.dart';
import '../../backup/presentation/restore_flow.dart';
import '../../security/application/app_lock.dart';
import '../../security/presentation/pin_flows.dart';
import '../../settings/application/settings_actions.dart';

/// More tab (brief §7.8 #30, canvas Settings): my shop, the app, help.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final prefs = ref.watch(appPrefsProvider);
    final business = ref.watch(currentBusinessProvider).value;
    final products = ref.watch(productsProvider).value ?? const <Product>[];
    final low = products.where((p) => p.lowStock).length;
    final waiting = ref.watch(pendingBillsProvider).value?.length ?? 0;
    final currency = Currency.of(
      business?.currency ??
          prefs[PrefKeys.currency] ??
          prefs.country.currencyCode,
    );
    final phone = business?.phone;
    final sounds = prefs.flag(PrefKeys.sounds);
    final lockOn = ref.watch(appLockProvider.select((s) => s.enabled));
    final backup = ref.watch(backupStatusProvider);
    final now = DateTime.now();
    void toggleSounds(bool on) =>
        ref.read(appPrefsProvider.notifier).setFlag(PrefKeys.sounds, on);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreTab)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _Section(
            title: l10n.myShopCaps,
            tiles: [
              _Tile(
                key: const Key('moreProfile'),
                icon: Icons.storefront_outlined,
                title: l10n.businessProfile,
                subtitle: business == null || business.name.isEmpty
                    ? l10n.addShopDetails
                    : phone == null
                    ? business.name
                    : '${business.name} · '
                          '${Phone.display(phone, prefs.country.dialCode)}',
                onTap: () => context.push(Routes.businessProfile),
              ),
              _Tile(
                key: const Key('moreQr'),
                icon: Icons.qr_code_2_rounded,
                title: l10n.paymentQrOnSlips,
                subtitle: business?.paymentQrPath == null
                    ? l10n.addQrHint
                    : business?.paymentNote == null
                    ? l10n.qrOnSlipsOn
                    : l10n.qrOnEverySlip(business!.paymentNote!),
                trailing: business?.paymentQrPath == null
                    ? null
                    : _QrThumb(path: business!.paymentQrPath!),
                onTap: () => context.push(Routes.paymentQr),
              ),
              _Tile(
                key: const Key('moreProducts'),
                icon: Icons.inventory_2_outlined,
                title: l10n.products,
                subtitle: low > 0
                    ? l10n.productsCountLow(products.length, low)
                    : products.isEmpty
                    ? l10n.productsSub
                    : l10n.productsCount(products.length),
                onTap: () => context.push(Routes.products),
              ),
              _Tile(
                key: const Key('moreVoiceBill'),
                icon: Icons.mic_none_rounded,
                title: l10n.voiceBill,
                subtitle: l10n.voiceBillMoreSub,
                onTap: () => context.push(Routes.voiceBill),
              ),
              _Tile(
                key: const Key('moreBills'),
                icon: Icons.receipt_long_outlined,
                title: l10n.billsToComplete,
                subtitle: l10n.billsToCompleteSub,
                badge: waiting,
                onTap: () => context.push(Routes.billsToComplete),
              ),
              _Tile(
                key: const Key('moreAccounts'),
                icon: Icons.account_balance_outlined,
                title: l10n.bankAndWallets,
                subtitle: l10n.whereMoneyIs,
                onTap: () => context.push(Routes.accounts),
              ),
            ],
          ),
          _Section(
            title: l10n.appCaps,
            tiles: [
              _Tile(
                key: const Key('moreLanguage'),
                icon: Icons.translate_rounded,
                title: l10n.languageAndCurrency,
                subtitle: l10n.languageCurrencySub(
                  prefs.language.nativeName,
                  currency.symbol == currency.code
                      ? currency.code
                      : '${currency.symbol} ${currency.code}',
                ),
                onTap: () => context.push(Routes.languageSettings),
              ),
              _Tile(
                key: const Key('moreLock'),
                icon: Icons.lock_outline_rounded,
                title: l10n.appLock,
                subtitle: l10n.pinAndFingerprint,
                trailing: Switch(
                  key: const Key('moreLockSwitch'),
                  value: lockOn,
                  onChanged: (on) => toggleAppLock(context, ref, on: on),
                ),
                onTap: () => lockOn
                    ? context.push(Routes.appLockSettings)
                    : toggleAppLock(context, ref, on: true),
              ),
              _Tile(
                key: const Key('moreBackup'),
                icon: Icons.cloud_outlined,
                iconColor: AppColors.green,
                title: l10n.backupTitle,
                subtitle: !backup.connected
                    ? l10n.backupSubOff
                    : backup.overdue(now)
                    ? l10n.noBackupForDays(backup.daysWithout(now)!)
                    : backup.lastAt == null
                    ? l10n.notBackedUpYet
                    : l10n.lastBackupAt(backupWhen(l10n, backup.lastAt!)),
                subtitleColor: backup.overdue(now)
                    ? AppColors.red
                    : AppColors.muted,
                onTap: () => context.push(Routes.backupSettings),
              ),
              _Tile(
                key: const Key('moreImport'),
                icon: Icons.contact_page_outlined,
                title: l10n.importFromContacts,
                onTap: () => context.push(Routes.importData),
              ),
              _Tile(
                key: const Key('moreVoice'),
                icon: Icons.record_voice_over_outlined,
                title: l10n.voiceSettings,
                subtitle: l10n.voiceSettingsSub,
                onTap: () => context.push(Routes.voiceSettings),
              ),
              _Tile(
                key: const Key('moreSounds'),
                icon: Icons.volume_up_outlined,
                title: l10n.soundsTitle,
                subtitle: l10n.soundsSub,
                trailing: Switch(
                  key: const Key('moreSoundsSwitch'),
                  value: sounds,
                  onChanged: toggleSounds,
                ),
                onTap: () => toggleSounds(!sounds),
              ),
              _Tile(
                key: const Key('moreTrash'),
                icon: Icons.delete_outline_rounded,
                title: l10n.trash,
                subtitle: l10n.trashSub,
                onTap: () => context.push(Routes.trash),
              ),
            ],
          ),
          _Section(
            title: l10n.helpCaps,
            tiles: [
              _Tile(
                key: const Key('moreFeedback'),
                icon: Icons.feedback_outlined,
                iconColor: AppColors.amber,
                title: l10n.sendFeedback,
                subtitle: l10n.sendFeedbackSub,
                onTap: () => showFeedbackSheet(context),
              ),
              _Tile(
                key: const Key('moreRate'),
                icon: Icons.star_outline_rounded,
                iconColor: AppColors.amber,
                title: l10n.rateGalla,
                onTap: rateGalla,
              ),
              _Tile(
                key: const Key('moreShare'),
                icon: Icons.share_outlined,
                iconColor: AppColors.green,
                title: l10n.shareGalla,
                subtitle: l10n.shareGallaSub,
                onTap: () => shareGalla(ref, l10n),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextButton.icon(
              key: const Key('moreDeleteAll'),
              style: TextButton.styleFrom(foregroundColor: AppColors.red),
              onPressed: () => confirmDeleteAll(context, ref),
              icon: const Icon(Icons.delete_forever_outlined),
              label: Text(l10n.deleteAllData),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.tiles});

  final String title;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
            color: AppColors.muted,
          ),
        ),
      ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              for (final (i, t) in tiles.indexed) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    indent: 66,
                    color: AppColors.separator,
                  ),
                t,
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.badge = 0,
    this.iconColor = AppColors.indigo,
    this.subtitleColor = AppColors.muted,
  });

  final Color subtitleColor;

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final int badge;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 21, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle case final s?)
                  Text(
                    s,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: subtitleColor),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (badge > 0)
            Container(
              margin: const EdgeInsetsDirectional.only(end: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$badge',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          trailing ??
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    ),
  );
}

class _QrThumb extends ConsumerWidget {
  const _QrThumb({required this.path});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FutureBuilder<File>(
    future: ref.read(photoStoreProvider).file(path),
    builder: (context, snap) {
      final f = snap.data;
      if (f == null || !f.existsSync()) {
        return const Icon(Icons.qr_code_2_rounded, size: 36);
      }
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.file(f, width: 40, height: 40, fit: BoxFit.cover),
      );
    },
  );
}

/// Send feedback: a box to type in, then the email app or share sheet.
Future<void> showFeedbackSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _FeedbackSheet(),
    );

class _FeedbackSheet extends StatefulWidget {
  const _FeedbackSheet();

  @override
  State<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<_FeedbackSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.sendFeedback,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('feedbackText'),
                controller: _text,
                autofocus: true,
                minLines: 4,
                maxLines: 8,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l10n.feedbackHint),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  key: const Key('feedbackSend'),
                  onPressed: _text.text.trim().isEmpty
                      ? null
                      : () {
                          final text = _text.text;
                          Navigator.pop(context);
                          unawaited(sendFeedback(l10n, text));
                        },
                  icon: const Icon(Icons.send_rounded),
                  label: Text(l10n.feedbackSend),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Delete all data: typed confirmation, then a full wipe; the app starts
/// again at onboarding.
Future<void> confirmDeleteAll(BuildContext context, WidgetRef ref) async {
  final driveToo = ref.read(backupStatusProvider).connected;
  final ok = await showDialog<bool>(
    context: context,
    builder: (d) => _DeleteAllDialog(driveToo: driveToo),
  );
  if (ok != true || !context.mounted) return;
  if (!await confirmPin(context)) return;
  if (driveToo) {
    // Brief §15: the Drive backup goes too. Best effort: no internet
    // must not stop the wipe on the phone.
    try {
      await ref
          .read(cloudBackupStoreProvider)
          .deleteAll()
          .timeout(const Duration(seconds: 30));
    } on Object catch (e) {
      debugPrint('Galla: deleting Drive backups failed: $e');
    }
    await ref.read(backupActionsProvider).disconnect();
  }
  await ref.read(wipeEverythingProvider)();
}

class _DeleteAllDialog extends StatefulWidget {
  const _DeleteAllDialog({required this.driveToo});

  final bool driveToo;

  @override
  State<_DeleteAllDialog> createState() => _DeleteAllDialogState();
}

class _DeleteAllDialogState extends State<_DeleteAllDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ok = _text.text.trim().toUpperCase() == 'DELETE';
    return AlertDialog(
      icon: const Icon(Icons.warning_amber_rounded, color: AppColors.red),
      title: Text(l10n.deleteAllTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.driveToo
                ? '${l10n.deleteAllBody} ${l10n.deleteAllDriveToo}'
                : l10n.deleteAllBody,
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('deleteAllConfirm'),
            controller: _text,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(hintText: l10n.typeDeleteToConfirm),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('deleteAllGo'),
          style: TextButton.styleFrom(foregroundColor: AppColors.red),
          onPressed: ok ? () => Navigator.pop(context, true) : null,
          child: Text(l10n.deleteEverything),
        ),
      ],
    );
  }
}
