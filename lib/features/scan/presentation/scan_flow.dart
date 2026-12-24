import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../application/pending_bills.dart';
import 'bill_review_screen.dart';
import 'hand_bill_screen.dart';
import 'scan_bill_screen.dart';

/// Scan bill on its own (not inside an entry form): the camera, then the
/// bill read from the photo (or the Handwritten bill when it cannot be
/// read, or when typed instead). Retake opens the camera again.
/// [partyId] fixes the party (a ledger).
Future<void> startScan(
  BuildContext context, {
  int? partyId,
  bool supplier = true,
}) async {
  for (;;) {
    if (!context.mounted) return;
    final r = await context.push<ScanResult>(
      Routes.scan(supplier: supplier, fixed: partyId != null),
    );
    if (r == null || !context.mounted) return;
    final photo = r.photo;
    if (photo == null) {
      await context.push(
        Routes.handBill,
        extra: HandBillArgs(
          partyId: partyId,
          kind: r.supplier ? HandKind.supplier : HandKind.customer,
        ),
      );
      return;
    }
    final again = await context.push<Object?>(
      Routes.billReview,
      extra: BillReviewArgs(
        photo: photo,
        supplier: r.supplier,
        partyId: partyId,
      ),
    );
    if (again != retakeResult) return;
  }
}
