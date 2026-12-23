import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';

class CashBookScreen extends StatelessWidget {
  const CashBookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.cashBookTab)),
      body: const SizedBox.shrink(),
    );
  }
}
