import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/prefs.dart';
import '../../../../core/domain/party_kind.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/party_avatar.dart';
import '../../application/khata_providers.dart';
import '../../data/khata_queries.dart';

/// First-Home tip pointing at Quick entry (brief §7.11 #46). Shown once.
class HomeTip extends ConsumerWidget {
  const HomeTip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final first = ref
        .watch(
          partyListProvider((
            kind: PartyKind.customer,
            search: '',
            sort: PartySort.recent,
            filter: PartyFilter.all,
            limit: 1,
          )),
        )
        .value
        ?.firstOrNull;
    return Material(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(18),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (first != null) ...[
                  PartyAvatar(name: first.party.name, size: 32),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    first == null
                        ? l10n.homeTipNoParty
                        : l10n.partyAdded(first.party.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.homeTipBody,
              style: const TextStyle(color: Colors.white, fontSize: 13.5),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.homeTipSteps,
              style: const TextStyle(
                color: AppColors.saffron,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () => ref
                    .read(appPrefsProvider.notifier)
                    .setFlag(PrefKeys.homeTipShown, true),
                child: Text(l10n.gotIt),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
