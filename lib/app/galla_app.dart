import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/l10n.dart';
import '../core/theme/app_theme.dart';
import '../features/security/presentation/lock_gate.dart';
import '../features/reminders/application/alert_sync.dart';
import 'prefs.dart';
import 'router.dart';

class GallaApp extends ConsumerWidget {
  const GallaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    // Phone alerts follow reminders and settings; a tapped one opens
    // Reminders.
    ref
      ..watch(alertSyncProvider)
      ..watch(alertTapsProvider);
    final language = ref.watch(appPrefsProvider.select((p) => p.language));
    final country = ref.watch(appPrefsProvider.select((p) => p.country));
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: language.localeFor(country),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        // Dark status bar icons on the cream background; indigo screens
        // (splash, welcome) set their own light style.
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: TextScaleClamp(child: LockGate(child: child!)),
      ),
    );
  }
}
