import 'package:drift/drift.dart';

import '../../core/domain/party_kind.dart';
import '../db/app_database.dart';
import 'ledger_repository.dart';

/// Businesses, parties, accounts and categories: the things entries point
/// at. Opening balances are written as `opening` entries through
/// [LedgerRepository], so balances always equal the sum of entries.
class ShopRepository {
  ShopRepository(this.db, this.ledger);

  final AppDatabase db;
  final LedgerRepository ledger;

  static const defaultExpenseCategories = <(String, String, String?)>[
    ('Rent', 'home', null),
    ('Electricity', 'bolt', null),
    ('Gas', 'gas', null),
    ('Staff salary', 'people', null),
    ('Transport', 'truck', null),
    ('Shop supplies', 'bag', null),
    ('Tea & food', 'tea', null),
    ('Bank charges', 'bank', 'bank_charges'),
    ('Other', 'receipt', null),
  ];

  /// Creates a business with its "Cash in galla" account and the default
  /// expense categories.
  Future<int> createBusiness({
    required String name,
    String? phone,
    String? type,
    String country = 'PK',
    String currency = 'PKR',
    String language = 'en',
    String cashAccountName = 'Cash in galla',
  }) => db.transaction(() async {
    final id = await db
        .into(db.businesses)
        .insert(
          BusinessesCompanion.insert(
            name: name.trim(),
            phone: Value(phone),
            type: Value(type),
            country: Value(country),
            currency: Value(currency),
            language: Value(language),
          ),
        );
    await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(
            businessId: id,
            type: AccountType.cash,
            name: cashAccountName,
          ),
        );
    for (final (n, icon, key) in defaultExpenseCategories) {
      await db
          .into(db.expenseCategories)
          .insert(
            ExpenseCategoriesCompanion.insert(
              businessId: id,
              name: n,
              icon: Value(icon),
              systemKey: Value(key),
            ),
          );
    }
    return id;
  });

  Future<void> updateBusiness(int id, BusinessesCompanion data) =>
      (db.update(db.businesses)..where((b) => b.id.equals(id))).write(data);

  /// Adds a customer or supplier. [openingBalance] > 0 means they owe the
  /// shop (customer) / the shop owes them (supplier); < 0 is an advance.
  Future<int> addParty({
    required int businessId,
    required PartyKind kind,
    required String name,
    String? phone,
    PartyTag tag = PartyTag.none,
    int? creditLimit,
    int openingBalance = 0,
    DateTime? openingDate,
    EntrySource source = EntrySource.manual,
  }) => db.transaction(() async {
    final id = await db
        .into(db.parties)
        .insert(
          PartiesCompanion.insert(
            businessId: businessId,
            kind: kind,
            name: name.trim(),
            phone: Value(phone),
            tag: Value(tag),
            creditLimit: Value(creditLimit),
          ),
        );
    if (openingBalance != 0) {
      await ledger.addEntry(
        EntryDraft(
          businessId: businessId,
          partyId: id,
          kind: EntryKind.opening,
          amount: openingBalance,
          date: openingDate ?? DateTime.now(),
          source: source,
        ),
      );
    }
    return id;
  });

  Future<void> updateParty(int id, PartiesCompanion data) =>
      (db.update(db.parties)..where((p) => p.id.equals(id))).write(data);

  /// Soft-deletes a party (its entries stay for reports and history).
  Future<void> deleteParty(int id) =>
      updateParty(id, PartiesCompanion(deletedAt: Value(DateTime.now())));

  /// Adds a bank / wallet account; the opening balance is its first
  /// `opening` entry dated "as of" (brief §9).
  Future<int> addAccount({
    required int businessId,
    required AccountType type,
    required String name,
    String? bankName,
    String? last4,
    int openingBalance = 0,
    DateTime? openingDate,
    bool showOnSlips = false,
  }) => db.transaction(() async {
    final asOf = openingDate ?? DateTime.now();
    final id = await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(
            businessId: businessId,
            type: type,
            name: name.trim(),
            bankName: Value(bankName),
            last4: Value(last4),
            openingBalance: Value(openingBalance),
            openingDate: Value(asOf),
            showOnSlips: Value(showOnSlips),
          ),
        );
    if (openingBalance != 0) {
      await ledger.addEntry(
        EntryDraft(
          businessId: businessId,
          kind: EntryKind.opening,
          amount: openingBalance,
          date: asOf,
          accountId: id,
        ),
      );
    }
    return id;
  });

  Future<Account> cashAccount(int businessId) =>
      (db.select(db.accounts)
            ..where(
              (a) =>
                  a.businessId.equals(businessId) &
                  a.type.equalsValue(AccountType.cash),
            )
            ..orderBy([(a) => OrderingTerm.asc(a.id)])
            ..limit(1))
          .getSingle();

  Future<int> addCategory({
    required int businessId,
    required String name,
    String icon = 'receipt',
  }) => db
      .into(db.expenseCategories)
      .insert(
        ExpenseCategoriesCompanion.insert(
          businessId: businessId,
          name: name.trim(),
          icon: Value(icon),
        ),
      );

  Future<ExpenseCategory?> systemCategory(int businessId, String key) =>
      (db.select(db.expenseCategories)..where(
            (c) => c.businessId.equals(businessId) & c.systemKey.equals(key),
          ))
          .getSingleOrNull();
}
