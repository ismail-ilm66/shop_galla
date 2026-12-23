import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';

class KhataScreen extends StatelessWidget {
  const KhataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.ledgerTab)),
      body: const SizedBox.shrink(),
    );
  }
}
