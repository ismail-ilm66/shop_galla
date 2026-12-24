import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../application/pending_bills.dart';
import 'hand_bill_screen.dart';
import 'scan_bill_screen.dart';

/// Scan bill on its own (not inside an entry form): the camera, then the
/// bill screen with the photo. [partyId] fixes the party (a ledger).
Future<void> startScan(
  BuildContext context, {
  int? partyId,
  bool supplier = true,
}) async {
  final r = await context.push<ScanResult>(
    Routes.scan(supplier: supplier, fixed: partyId != null),
  );
  if (r == null || !context.mounted) return;
  await context.push(
    Routes.handBill,
    extra: HandBillArgs(
      photo: r.photo,
      partyId: partyId,
      kind: r.supplier ? HandKind.supplier : HandKind.customer,
    ),
  );
}
