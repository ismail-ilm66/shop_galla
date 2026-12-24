import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/domain/party_kind.dart';
import '../data/db/enums.dart';
import '../features/cashbook/presentation/cash_book_screen.dart';
import '../features/accounts/presentation/account_statement_screen.dart';
import '../features/accounts/presentation/accounts_screen.dart';
import '../features/accounts/presentation/add_account_screen.dart';
import '../features/accounts/presentation/move_money_screen.dart';
import '../features/cashbook/presentation/cash_entry_screen.dart';
import '../features/entries/application/saved_entry.dart';
import '../features/entries/presentation/add_entry_screen.dart';
import '../features/entries/presentation/edit_entry_screen.dart';
import '../features/entries/presentation/edit_history_screen.dart';
import '../features/entries/presentation/quick_entry_screen.dart';
import '../features/entries/presentation/success_screen.dart';
import '../features/entries/presentation/trash_screen.dart';
import '../features/import_data/presentation/import_screen.dart';
import '../features/khata/presentation/khata_screen.dart';
import '../features/more/presentation/more_screen.dart';
import '../features/onboarding/presentation/onboarding_flow.dart';
import '../features/parties/presentation/add_party_screen.dart';
import '../features/parties/presentation/ledger_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/splash/splash_screen.dart';
import '../shared/widgets/coming_soon_screen.dart';
import '../features/reminders/presentation/payment_reminder_screen.dart';
import '../features/reminders/presentation/reminders_screen.dart';
import '../features/bill/presentation/bill_screen.dart';
import '../features/products/application/label_fill.dart';
import '../features/scan/presentation/bill_review_screen.dart';
import '../features/backup/presentation/backup_screen.dart';
import '../features/security/presentation/lock_settings_screen.dart';
import '../features/settings/presentation/business_profile_screen.dart';
import '../features/settings/presentation/language_settings_screen.dart';
import '../features/settings/presentation/payment_qr_screen.dart';
import '../features/voice/presentation/voice_bill_check_screen.dart';
import '../features/voice/presentation/voice_bill_screen.dart';
import '../features/voice/presentation/voice_entry_screen.dart';
import '../features/voice/presentation/voice_settings_screen.dart';
import '../features/scan/presentation/scan_product_screen.dart';
import '../features/scan/presentation/bills_to_complete_screen.dart';
import '../features/scan/presentation/complete_bill_screen.dart';
import '../features/scan/presentation/hand_bill_screen.dart';
import '../features/scan/presentation/scan_bill_screen.dart';
import '../features/products/presentation/product_edit_screen.dart';
import '../features/products/presentation/products_screen.dart';
import '../features/reports/presentation/profit_screen.dart';
import '../features/share/presentation/share_entry_screen.dart';
import '../features/statement/presentation/statement_screen.dart';
import 'app_shell.dart';
import 'prefs.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/welcome';
  static const khata = '/khata';
  static const cashBook = '/cash';
  static const reports = '/reports';
  static const more = '/more';
  static const reminders = '/reminders';
  static const profit = '/profit';
  static const scanPath = '/scan';
  static String scan({bool supplier = true, bool fixed = false}) =>
      '$scanPath?kind=${supplier ? 'supplier' : 'customer'}'
      '${fixed ? '&fixed=1' : ''}';
  static const handBill = '/hand-bill';
  static const billReview = '/bill-review';
  static const billsToComplete = '/bills';
  static const completeBillPath = '/bills/:id';
  static String completeBill(int id) => '/bills/$id';
  static const billPath = '/bill';
  static String bill({int? partyId}) =>
      partyId == null ? billPath : '$billPath?party=$partyId';
  static const products = '/products';
  static const lowStockProducts = '/products?low=1';
  static const newProduct = '/products/new';
  static String scanProduct({bool barcodeOnly = false}) =>
      barcodeOnly ? '/scan-product?mode=barcode' : '/scan-product';
  static const productPath = '/products/:id';
  static String product(int id) => '/products/$id';
  static const voiceEntryPath = '/voice';
  static const voiceEntry = voiceEntryPath;
  static const voiceBill = '/voice-bill';
  static const voiceBillCheck = '/voice-bill/check';
  static const voiceSettings = '/settings/voice';
  static const businessProfile = '/settings/profile';
  static const paymentQr = '/settings/qr';
  static const languageSettings = '/settings/language';
  static const appLockSettings = '/settings/lock';
  static const backupSettings = '/settings/backup';
  static const importData = '/settings/import';
  static const partyPath = '/party/:id';
  static const addPartyPath = '/add-party/:kind';
  static const quickEntryPath = '/quick/:kind';

  static const editPartyPath = '/party/:id/edit';
  static const addEntryPath = '/party/:id/add/:kind';
  static const editEntryPath = '/entry/:id/edit';
  static const entryHistoryPath = '/entry/:id/history';
  static const shareEntryPath = '/entry/:id/share';
  static const statementPath = '/party/:id/statement';
  static const paymentReminderPath = '/party/:id/remind';
  static const trash = '/trash';
  static const saved = '/saved';
  static const accounts = '/accounts';
  static const addAccount = '/accounts/add';
  static const accountPath = '/accounts/:id';
  static const moveMoneyPath = '/move-money';
  static const cashEntryPath = '/cash-entry/:kind';

  static String party(int id) => '/party/$id';
  static String editParty(int id) => '/party/$id/edit';
  static String addEntry(int partyId, EntryKind kind) =>
      '/party/$partyId/add/${kind.name}';
  static String editEntry(int id) => '/entry/$id/edit';
  static String entryHistory(int id) => '/entry/$id/history';
  static String shareEntry(int id) => '/entry/$id/share';
  static String statement(int partyId) => '/party/$partyId/statement';
  static String paymentReminder(int partyId) => '/party/$partyId/remind';
  static String addParty(PartyKind kind) => '/add-party/${kind.name}';
  static String quickEntry(PartyKind kind) => '/quick/${kind.name}';
  static String account(int id) => '/accounts/$id';

  /// Cash in, Cash out or Add expense ([EntryKind.expense]), optionally
  /// preset (paying a bill).
  static String cashEntry(
    EntryKind kind, {
    int? categoryId,
    int? amount,
    String? note,
    int? billId,
  }) => Uri(
    path: '/cash-entry/${kind.name}',
    queryParameters: {
      'category': ?categoryId?.toString(),
      'amount': ?amount?.toString(),
      'note': ?note,
      'bill': ?billId?.toString(),
    },
  ).toString();

  /// Move money, optionally preset: [from] / [to] account ids, or the
  /// cash account on one side ([fromCash] = deposit, [toCash] = withdraw).
  static String moveMoney({
    int? from,
    int? to,
    bool fromCash = false,
    bool toCash = false,
  }) => Uri(
    path: moveMoneyPath,
    queryParameters: {
      'from': ?from?.toString(),
      'to': ?to?.toString(),
      if (fromCash) 'fromCash': '1',
      if (toCash) 'toCash': '1',
    },
  ).toString();
}

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Re-runs redirects when onboarding finishes or the splash is done.
class _RouterRefresh extends ChangeNotifier {
  bool splashDone = false;

  void notify() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref.listen(
    appPrefsProvider.select((p) => p.onboarded),
    (_, _) => refresh.notify(),
  );
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (!refresh.splashDone) {
        return loc == Routes.splash ? null : Routes.splash;
      }
      final onboarded = ref.read(appPrefsProvider).onboarded;
      if (!onboarded) {
        return loc.startsWith(Routes.onboarding) ? null : Routes.onboarding;
      }
      if (loc == Routes.splash || loc.startsWith(Routes.onboarding)) {
        return Routes.khata;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => SplashScreen(
          onDone: () {
            refresh.splashDone = true;
            refresh.notify();
          },
        ),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => const OnboardingFlow(),
      ),
      GoRoute(
        path: Routes.reminders,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const RemindersScreen(),
      ),
      GoRoute(
        path: Routes.profit,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ProfitScreen(),
      ),
      GoRoute(
        path: Routes.scanPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => ScanBillScreen(
          supplier: state.uri.queryParameters['kind'] != 'customer',
          fixedKind: state.uri.queryParameters['fixed'] == '1',
        ),
      ),
      GoRoute(
        path: Routes.billReview,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            BillReviewScreen(args: state.extra! as BillReviewArgs),
      ),
      GoRoute(
        path: Routes.handBill,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => HandBillScreen(
          args: state.extra is HandBillArgs
              ? state.extra! as HandBillArgs
              : const HandBillArgs(),
        ),
      ),
      GoRoute(
        path: Routes.billsToComplete,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const BillsToCompleteScreen(),
        routes: [
          GoRoute(
            path: ':id',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => CompleteBillScreen(
              entryId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: Routes.billPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => BillScreen(
          partyId: int.tryParse(state.uri.queryParameters['party'] ?? ''),
        ),
      ),
      GoRoute(
        path: Routes.products,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            ProductsScreen(lowStock: state.uri.queryParameters['low'] == '1'),
      ),
      GoRoute(
        path: Routes.newProduct,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            ProductEditScreen(fill: state.extra as LabelFill?),
      ),
      GoRoute(
        path: '/scan-product',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => ScanProductScreen(
          barcodeOnly: state.uri.queryParameters['mode'] == 'barcode',
        ),
      ),
      GoRoute(
        path: Routes.productPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            ProductEditScreen(id: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.voiceEntryPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const VoiceEntryScreen(),
      ),
      GoRoute(
        path: Routes.voiceBill,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => VoiceBillScreen(
          args: state.extra as VoiceBillArgs? ?? const VoiceBillArgs(),
        ),
      ),
      GoRoute(
        path: Routes.voiceBillCheck,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            VoiceBillCheckScreen(draft: state.extra! as VoiceBillDraft),
      ),
      GoRoute(
        path: Routes.voiceSettings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const VoiceSettingsScreen(),
      ),
      GoRoute(
        path: Routes.businessProfile,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const BusinessProfileScreen(),
      ),
      GoRoute(
        path: Routes.paymentQr,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PaymentQrScreen(),
      ),
      GoRoute(
        path: Routes.languageSettings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const LanguageSettingsScreen(),
      ),
      GoRoute(
        path: Routes.appLockSettings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const LockSettingsScreen(),
      ),
      GoRoute(
        path: Routes.backupSettings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const BackupScreen(),
      ),
      GoRoute(
        path: Routes.importData,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ImportScreen(),
      ),
      GoRoute(
        path: Routes.partyPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            LedgerScreen(partyId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.quickEntryPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => QuickEntryScreen(
          kind: PartyKind.values.byName(state.pathParameters['kind']!),
        ),
      ),
      GoRoute(
        path: Routes.saved,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => switch (state.extra) {
          final SavedEntry s => SuccessScreen(saved: s),
          // Rebuilt without its data (process restart): nothing to show.
          _ => const ComingSoonScreen(),
        },
      ),
      GoRoute(
        path: Routes.cashEntryPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final q = state.uri.queryParameters;
          return CashEntryScreen(
            kind: EntryKind.values.byName(state.pathParameters['kind']!),
            categoryId: int.tryParse(q['category'] ?? ''),
            amount: int.tryParse(q['amount'] ?? ''),
            note: q['note'],
            billId: int.tryParse(q['bill'] ?? ''),
          );
        },
      ),
      GoRoute(
        path: Routes.moveMoneyPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final q = state.uri.queryParameters;
          return MoveMoneyScreen(
            fromId: int.tryParse(q['from'] ?? ''),
            toId: int.tryParse(q['to'] ?? ''),
            fromCash: q['fromCash'] == '1',
            toCash: q['toCash'] == '1',
          );
        },
      ),
      GoRoute(
        path: Routes.accounts,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AccountsScreen(),
        routes: [
          GoRoute(
            path: 'add',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const AddAccountScreen(),
          ),
          GoRoute(
            path: ':id',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AccountStatementScreen(
              accountId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: Routes.editEntryPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            EditEntryScreen(entryId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.entryHistoryPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            EditHistoryScreen(entryId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.paymentReminderPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => PaymentReminderScreen(
          partyId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: Routes.statementPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            StatementScreen(partyId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.shareEntryPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            ShareEntryScreen(entryId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.trash,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const TrashScreen(),
      ),
      GoRoute(
        path: Routes.addEntryPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AddEntryScreen(
          partyId: int.parse(state.pathParameters['id']!),
          kind: EntryKind.values.byName(state.pathParameters['kind']!),
          prefill: state.extra as EntryPrefill?,
        ),
      ),
      GoRoute(
        path: Routes.addPartyPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AddPartyScreen(
          kind: PartyKind.values.byName(state.pathParameters['kind']!),
        ),
      ),
      GoRoute(
        path: Routes.editPartyPath,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AddPartyScreen(
          kind: PartyKind.customer,
          editId: int.parse(state.pathParameters['id']!),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.khata,
                builder: (context, state) => const KhataScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.cashBook,
                builder: (context, state) => const CashBookScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.reports,
                builder: (context, state) => const ReportsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.more,
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
