import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/l10n/l10n.dart';

/// More tab. Settings, backup and the rest arrive with their tasks; Trash
/// is reachable from here already.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreTab)),
      body: ListView(
        children: [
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
