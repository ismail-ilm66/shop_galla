import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.moreTab)),
      body: const SizedBox.shrink(),
    );
  }
}
