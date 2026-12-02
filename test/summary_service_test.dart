
import 'package:flutter_test/flutter_test.dart';

import 'package:fin_grow/models/wallet.dart';
import 'package:fin_grow/models/category.dart';
import 'package:fin_grow/models/transaction.dart';
import 'package:fin_grow/models/transaction_type.dart';

import 'package:fin_grow/services/summary_service.dart';

void main() {
  late Wallet wallet;
  late SummaryService service;

  setUp(() {
    wallet = Wallet(
      categories: [
        Category(
          categoryId: 'C1',
          categoryName: 'Food',
          type: TransactionType.expense,
        ),
        Category(
          categoryId: 'C2',
          categoryName: 'Transport',
          type: TransactionType.expense,
        ),
      ],
      transactions: [],
      budgets: [],
      savingsgoals: [],
      nextId: '1',
    );

    service = SummaryService(wallet: wallet);
  });

  // Test 1: All values are zero with no transactions
  test('All summary values are zero with no transactions', () {
    final summary = service.generateSummary();

    expect(summary.totalIncome, 0);
    expect(summary.totalExpenses, 0);
    expect(summary.remainingBalance, 0);
    expect(summary.expensesByCategory, isEmpty);
  });

  // Test 2: Balance = income - expenses
  test('Calculate remaining balance correctly', () {
    wallet.transactions.addAll([
      Transaction(
        transactionId: 'T1',
        title: 'Salary',
        amount: 1500,
        type: TransactionType.income,
        date: DateTime(2026, 12, 1),
        categoryId: 'C1',
      ),
      Transaction(
        transactionId: 'T2',
        title: 'Food',
        amount: 400,
        type: TransactionType.expense,
        date: DateTime(2026, 12, 1),
        categoryId: 'C1',
      ),
      Transaction(
        transactionId: 'T3',
        title: 'Transport',
        amount: 200,
        type: TransactionType.expense,
        date: DateTime(2026, 12, 1),
        categoryId: 'C2',
      ),
    ]);

    final summary = service.generateSummary();

    expect(summary.totalIncome, 1500);
    expect(summary.totalExpenses, 600);
    expect(summary.remainingBalance, 900);
  });

  // Test 3: Summary updates after editing and deleting
  test('Summary updates after transaction edit and delete', () {
    final income = Transaction(
      transactionId: 'T1',
      title: 'Salary',
      amount: 1000,
      type: TransactionType.income,
      date: DateTime(2026, 12, 1),
      categoryId: 'C1',
    );

    final expense = Transaction(
      transactionId: 'T2',
      title: 'Food',
      amount: 300,
      type: TransactionType.expense,
      date: DateTime(2026, 12, 1),
      categoryId: 'C1',
    );

    wallet.transactions.addAll([income, expense]);

    // Initial balance = 1000 - 300 = 700
    var summary = service.generateSummary();
    expect(summary.remainingBalance, 700);

    // Edit expense from 300 to 400
    expense.amount = 400;

    summary = service.generateSummary();
    expect(summary.remainingBalance, 600);

    // Delete the expense
    wallet.transactions.remove(expense);

    summary = service.generateSummary();
    expect(summary.remainingBalance, 1000);
  });

  // Test 4: Summary returns all financial figures
  test('Generate summary returns all figures correctly', () {
    wallet.transactions.addAll([
      Transaction(
        transactionId: 'T1',
        title: 'Part-time Job',
        amount: 1000,
        type: TransactionType.income,
        date: DateTime(2026, 12, 1),
        categoryId: 'C1',
      ),
      Transaction(
        transactionId: 'T2',
        title: 'Lunch',
        amount: 300,
        type: TransactionType.expense,
        date: DateTime(2026, 12, 1),
        categoryId: 'C1',
      ),
    ]);

    final summary = service.generateSummary();

    expect(summary.totalIncome, 1000);
    expect(summary.totalExpenses, 300);
    expect(summary.remainingBalance, 700);
  });

  // Test 5: Expenses are grouped by category
  test('Group expenses by category correctly', () {
    wallet.transactions.addAll([
      Transaction(
        transactionId: 'T1',
        title: 'Lunch',
        amount: 200,
        type: TransactionType.expense,
        date: DateTime(2026, 12, 1),
        categoryId: 'C1',
      ),
      Transaction(
        transactionId: 'T2',
        title: 'Bus',
        amount: 100,
        type: TransactionType.expense,
        date: DateTime(2026, 12, 1),
        categoryId: 'C2',
      ),
    ]);

    final summary = service.generateSummary();

    expect(summary.expensesByCategory['Food'], 200);
    expect(summary.expensesByCategory['Transport'], 100);
    expect(summary.expensesByCategory.length, 2);
  });
}
