import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.reportsTab)),
      body: const SizedBox.shrink(),
    );
  }
}
