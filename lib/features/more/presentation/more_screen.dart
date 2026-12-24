import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../scan/application/pending_bills.dart';

/// More tab. Settings, backup and the rest arrive with their tasks; Trash
/// is reachable from here already.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final waiting = ref.watch(pendingBillsProvider).value?.length ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreTab)),
      body: ListView(
        children: [
          ListTile(
            key: const Key('moreVoiceBill'),
            leading: const Icon(Icons.mic_none_rounded),
            title: Text(l10n.voiceBill),
            subtitle: Text(l10n.voiceBillMoreSub),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(Routes.voiceBill),
          ),
          ListTile(
            key: const Key('moreAccounts'),
            leading: const Icon(Icons.account_balance_outlined),
            title: Text(l10n.bankAndWallets),
            subtitle: Text(l10n.whereMoneyIs),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(Routes.accounts),
          ),
          ListTile(
            key: const Key('moreProducts'),
            leading: const Icon(Icons.inventory_2_outlined),
            title: Text(l10n.products),
            subtitle: Text(l10n.productsSub),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(Routes.products),
          ),
          ListTile(
            key: const Key('moreBills'),
            leading: const Icon(Icons.receipt_long_outlined),
            title: Text(l10n.billsToComplete),
            subtitle: Text(l10n.billsToCompleteSub),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (waiting > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.amber,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$waiting',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
            onTap: () => context.push(Routes.billsToComplete),
          ),
          ListTile(
            key: const Key('moreVoice'),
            leading: const Icon(Icons.record_voice_over_outlined),
            title: Text(l10n.voiceSettings),
            subtitle: Text(l10n.voiceSettingsSub),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(Routes.voiceSettings),
          ),
          ListTile(
            key: const Key('moreTrash'),
            leading: const Icon(Icons.delete_outline_rounded),
            title: Text(l10n.trash),
            subtitle: Text(l10n.trashSub),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(Routes.trash),
          ),
        ],
      ),
    );
  }
}
