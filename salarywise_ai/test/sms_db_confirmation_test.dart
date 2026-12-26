import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';

void main() {
  late SalaryWiseDatabase db;

  setUp(() async {
    db = SalaryWiseDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  SmsPendingTransactionsCompanion pending({
    required String id,
    required String dedupKey,
    String provider = 'telebirr',
    String ref = 'REF1',
    int amount = 10000,
    String direction = 'debit',
  }) {
    return SmsPendingTransactionsCompanion.insert(
      id: id,
      providerId: provider,
      sender: '127',
      transactionReference: Value(ref),
      direction: direction,
      transactionType: 'moneyTransfer',
      amountMinor: amount,
      transactionDate: DateTime(2026, 1, 1),
      dedupKey: dedupKey,
    );
  }

  test('atomic confirm inserts ledger once and is idempotent', () async {
    await db.insertSmsPending(pending(id: 'a', dedupKey: 'k1'));

    final first = await db.confirmSmsPendingAtomically(
      smsId: 'a',
      isExpense: true,
      incomeCompanion: null,
      expenseCompanion: ExpensesCompanion.insert(
        title: 'Transfer',
        amount: 10000,
        categoryId: 1,
        date: DateTime(2026, 1, 1),
        paymentMethod: 'mobile_money',
      ),
    );
    final second = await db.confirmSmsPendingAtomically(
      smsId: 'a',
      isExpense: true,
      incomeCompanion: null,
      expenseCompanion: ExpensesCompanion.insert(
        title: 'Transfer',
        amount: 10000,
        categoryId: 1,
        date: DateTime(2026, 1, 1),
        paymentMethod: 'mobile_money',
      ),
    );

    expect(first.status, 'confirmed');
    expect(second.status, 'alreadyConfirmed');
    final expenses = await db.getAllExpenses();
    expect(expenses.length, 1);
  });

  test('duplicate reference/amount/direction does not insert second ledger row', () async {
    await db.insertSmsPending(pending(id: 'a', dedupKey: 'k1', ref: 'SAME'));
    await db.insertSmsPending(pending(id: 'b', dedupKey: 'k2', ref: 'SAME'));

    final first = await db.confirmSmsPendingAtomically(
      smsId: 'a',
      isExpense: true,
      incomeCompanion: null,
      expenseCompanion: ExpensesCompanion.insert(
        title: 'Transfer',
        amount: 10000,
        categoryId: 1,
        date: DateTime(2026, 1, 1),
        paymentMethod: 'mobile_money',
      ),
    );
    final second = await db.confirmSmsPendingAtomically(
      smsId: 'b',
      isExpense: true,
      incomeCompanion: null,
      expenseCompanion: ExpensesCompanion.insert(
        title: 'Transfer',
        amount: 10000,
        categoryId: 1,
        date: DateTime(2026, 1, 1),
        paymentMethod: 'mobile_money',
      ),
    );

    expect(first.status, 'confirmed');
    expect(second.status, 'alreadyConfirmed');
    final expenses = await db.getAllExpenses();
    expect(expenses.length, 1);
  });

  test('own-account transfer no-impact confirms without ledger insert', () async {
    await db.insertSmsPending(pending(id: 'a', dedupKey: 'k1'));
    final result = await db.confirmSmsPendingAsTransferNoImpact('a');
    final again = await db.confirmSmsPendingAsTransferNoImpact('a');

    expect(result.status, 'confirmed');
    expect(again.status, 'alreadyConfirmed');
    expect((await db.getAllExpenses()).length, 0);
    expect((await db.getAllIncome()).length, 0);
  });
}
