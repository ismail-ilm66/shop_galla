import 'package:drift/drift.dart';

import '../../core/domain/party_kind.dart';
import 'enums.dart';

/// All money columns are integer paisa (brief §8). Quantities are integer
/// thousandths (qty 2.5 = 2500).

@DataClassName('Business')
class Businesses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get type => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get country => text().withDefault(const Constant('PK'))();
  TextColumn get currency => text().withDefault(const Constant('PKR'))();
  TextColumn get language => text().withDefault(const Constant('en'))();
  TextColumn get paymentQrPath => text().nullable()();
  TextColumn get paymentNote => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@TableIndex(name: 'party_business_kind', columns: {#businessId, #kind})
@TableIndex(name: 'party_deleted', columns: {#deletedAt})
class Parties extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get businessId => integer().references(Businesses, #id)();
  IntColumn get kind => intEnum<PartyKind>()();
  TextColumn get name => text()();

  /// E.164 ("+923014455812").
  TextColumn get phone => text().nullable()();
  IntColumn get tag => intEnum<PartyTag>().withDefault(const Constant(0))();
  IntColumn get creditLimit => integer().nullable()();

  /// Customers: + they owe the shop (Due), − advance.
  /// Suppliers: + the shop owes them (To pay), − advance paid.
  /// Updated in the same transaction as every entry (brief §4.3).
  IntColumn get balance => integer().withDefault(const Constant(0))();

  /// Collect-by / pay-by date (latest due date set on an entry).
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get lastEntryAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

@DataClassName('Account')
class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get businessId => integer().references(Businesses, #id)();
  IntColumn get type => intEnum<AccountType>()();
  TextColumn get bankName => text().nullable()();
  TextColumn get name => text()();
  TextColumn get last4 => text().nullable()();
  IntColumn get openingBalance => integer().withDefault(const Constant(0))();
  DateTimeColumn get openingDate => dateTime().nullable()();
  IntColumn get balance => integer().withDefault(const Constant(0))();
  BoolColumn get showOnSlips => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get archivedAt => dateTime().nullable()();
}

class ExpenseCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get businessId => integer().references(Businesses, #id)();
  TextColumn get name => text()();

  /// Material icon key (see expense_icons.dart).
  TextColumn get icon => text().withDefault(const Constant('receipt'))();

  /// System category key ("bank_charges"), null for user categories.
  TextColumn get systemKey => text().nullable()();
}

@TableIndex(name: 'entry_party', columns: {#partyId})
@TableIndex(name: 'entry_date', columns: {#date})
@TableIndex(name: 'entry_account', columns: {#accountId})
@TableIndex(name: 'entry_deleted', columns: {#deletedAt})
@TableIndex(name: 'entry_details', columns: {#detailsStatus})
@TableIndex(name: 'entry_transfer', columns: {#transferId})
@TableIndex(name: 'entry_business', columns: {#businessId})
class Entries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get businessId => integer().references(Businesses, #id)();
  IntColumn get partyId => integer().nullable().references(Parties, #id)();
  TextColumn get kind => textEnum<EntryKind>()();

  /// Always > 0, except `opening` which may be negative (advance).
  IntColumn get amount => integer()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  IntColumn get accountId => integer().nullable().references(Accounts, #id)();
  TextColumn get transferId => text().nullable()();
  IntColumn get categoryId =>
      integer().nullable().references(ExpenseCategories, #id)();

  /// A cash sale (counts as a sale in Profit).
  BoolColumn get isSale => boolean().withDefault(const Constant(false))();
  TextColumn get photoPath => text().nullable()();
  TextColumn get thumbPath => text().nullable()();
  TextColumn get detailsStatus =>
      textEnum<DetailsStatus>().withDefault(const Constant('none'))();
  TextColumn get source =>
      textEnum<EntrySource>().withDefault(const Constant('manual'))();

  /// What was heard (voice entries), shown in Entry details / history.
  TextColumn get voiceText => text().nullable()();

  /// Bill / invoice number from a scanned bill.
  TextColumn get billNo => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

@TableIndex(name: 'item_entry', columns: {#entryId})
@TableIndex(name: 'item_product', columns: {#productId})
class EntryItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get entryId => integer().references(Entries, #id)();
  IntColumn get productId => integer().nullable().references(Products, #id)();
  TextColumn get name => text()();

  /// Thousandths (2.5 kg = 2500).
  IntColumn get qty => integer().withDefault(const Constant(1000))();
  TextColumn get unit => text().nullable()();

  /// Paisa per 1 unit.
  IntColumn get unitPrice => integer().withDefault(const Constant(0))();

  /// Line total in paisa.
  IntColumn get total => integer()();

  /// Buy price per unit at the time of sale (for profit).
  IntColumn get unitCost => integer().nullable()();
  TextColumn get lineSource =>
      textEnum<LineSource>().withDefault(const Constant('typed'))();
}

/// Append-only change log (brief §9): never updated or deleted.
@TableIndex(name: 'history_entry', columns: {#entryId})
@DataClassName('EntryChange')
class EntryHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get entryId => integer()();
  TextColumn get field => text()();
  TextColumn get oldValue => text().nullable()();
  TextColumn get newValue => text().nullable()();
  DateTimeColumn get changedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get device => text().nullable()();
}

@TableIndex(name: 'product_barcode', columns: {#barcode})
@TableIndex(name: 'product_business', columns: {#businessId})
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get businessId => integer().references(Businesses, #id)();
  TextColumn get name => text()();
  TextColumn get size => text().nullable()();
  TextColumn get category => text().nullable()();
  TextColumn get unit => text().withDefault(const Constant('piece'))();

  /// Sell price, paisa per 1 unit (also the "last said" voice price).
  IntColumn get unitPrice => integer().nullable()();

  /// Buy price, paisa per 1 unit.
  IntColumn get buyPrice => integer().nullable()();

  /// Thousandths; null = stock not tracked.
  IntColumn get stock => integer().nullable()();
  IntColumn get lowStockAt => integer().nullable()();
  TextColumn get barcode => text().nullable()();
  DateTimeColumn get expiry => dateTime().nullable()();
  DateTimeColumn get lastSoldAt => dateTime().nullable()();
  IntColumn get soldCount => integer().withDefault(const Constant(0))();
  TextColumn get source =>
      textEnum<ProductSource>().withDefault(const Constant('manual'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

@DataClassName('ProductAlias')
@TableIndex(name: 'alias_product', columns: {#productId})
class ProductAliases extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  TextColumn get aliasText => text().named('text')();
  IntColumn get script =>
      intEnum<AliasScript>().withDefault(const Constant(0))();
}

@TableIndex(name: 'reminder_due', columns: {#dueAt})
class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get businessId => integer().references(Businesses, #id)();
  TextColumn get type => textEnum<ReminderType>()();
  IntColumn get partyId => integer().nullable().references(Parties, #id)();
  IntColumn get amount => integer().nullable()();
  TextColumn get title => text().nullable()();
  DateTimeColumn get dueAt => dateTime()();
  TextColumn get repeat =>
      textEnum<ReminderRepeat>().withDefault(const Constant('none'))();
  DateTimeColumn get doneAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// App settings as key / value, so they travel with the backup and can be
/// watched like everything else.
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
