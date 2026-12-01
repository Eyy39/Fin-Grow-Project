import 'package:fin_grow/exception/validation_exception.dart';
import 'package:fin_grow/models/category.dart';
import 'package:fin_grow/models/transaction_type.dart';
import 'package:fin_grow/models/wallet.dart';
import 'package:fin_grow/services/category_service.dart';
import 'package:fin_grow/services/transaction_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TransactionService service;

  setUp(() {
    final wallet = Wallet(
      categories: [
        Category(
          categoryId: 'C001',
          categoryName: 'Food',
          type: TransactionType.expense,
        ),

        Category(
          categoryId: 'C002',
          categoryName: 'Salary',
          type: TransactionType.income,
        ),

        Category(
          categoryId: 'C003',
          categoryName: 'Leisure',
          type: TransactionType.expense,
        ),
      ],
      transactions: [],
      budgets: [],
      savingsgoals: [],
      nextId: '1',
    );
    service = TransactionService(wallet);
  });

  group('TransationService test', () {
    // Add a valid expense
    test('Add valid expense', () {
      service.addTransaction(
        transactionId: 'T001',
        title: 'Lunch',
        amount: 100,
        type: TransactionType.expense,
        categoryId: 'C001',
      );
      final result = service.getHistory();
      expect(result.length, 1);
      expect(result.first.title, 'Lunch');
      expect(result.first.amount, 100);
    });

    test('Reject zero amount', () {
      expect(
        () => service.addTransaction(
          transactionId: 'T002',
          title: 'Lunch',
          amount: 0,
          type: TransactionType.expense,
          categoryId: 'C001',
        ),
        throwsA(isA<ValidationException>()),
      );
      expect(service.getHistory(), isEmpty);
    });

    // Reject negative amount
    test('Reject negative amount', () {
      expect(
        () => service.addTransaction(
          transactionId: 'T003',
          title: 'Lunch',
          amount: -50,
          type: TransactionType.expense,
          categoryId: 'C001',
        ),
        throwsException,
      );
      expect(service.getHistory(), isEmpty);
    });

    // Reject invalid category
    test('Reject invalid category', () {
      expect(
        () => service.addTransaction(
          transactionId: 'T004',
          title: 'Lunch',
          amount: 6,
          type: TransactionType.expense,
          categoryId: 'INVALID',
        ),
        throwsA(isA<ValidationException>()),
      );
    });
    // Update a transaction amount
    test('Update a transaction', () {
      service.addTransaction(
        transactionId: 'TR005',
        title: 'Lunch',
        amount: 100,
        type: TransactionType.expense,
        categoryId: 'C001',
      );

      service.updateTransaction(
        transactionId: 'TR005',
        title: 'Dinner',
        amount: 200,
        type: TransactionType.expense,
        categoryId: 'C001',
      );

      final result = service.getHistory();

      expect(result.length, 1);
      expect(result.first.title, 'Dinner');
      expect(result.first.amount, 200);
    });

    // Invalid update keep old data
    test('Invalid update', () {
      service.addTransaction(
        transactionId: 'T006',
        title: 'Breakfast',
        amount: 100,
        type: TransactionType.expense,
        categoryId: 'C001',
      );
      expect(
        () => service.updateTransaction(
          transactionId: 'T006',
          title: 'Breakfast',
          amount: -10,
          type: TransactionType.expense,
          categoryId: 'C001',
        ),
        throwsA(isA<ValidationException>()),
      );
      final result = service.getHistory();
      expect(result.length, 1);
      expect(result.first.amount, 100);
    });

    // delete transaction
    test('Delete a transaction', () {
      service.addTransaction(
        transactionId: 'T007',
        title: 'Lunch',
        amount: 60,
        type: TransactionType.expense,
        categoryId: 'C001',
      );
      expect(service.getHistory().length, 1);

      service.deleteTransaction('T007');
      expect(service.getHistory(), isEmpty);
    });

    // delete non-existing transaction
    test('Reject delete non-existing transaction', () {
      expect(
        () => service.deleteTransaction('unknown'),
        throwsA(isA<ValidationException>()),
      );
    });

    // filter by type and category
    test('Filter history by type and category', () {
      service.addTransaction(
        transactionId: 'T008',
        title: 'Shopping',
        amount: 15,
        type: TransactionType.expense,
        categoryId: 'C003',
      );

      service.addTransaction(
        transactionId: 'T009',
        title: 'Dinner',
        amount: 110,
        type: TransactionType.expense,
        categoryId: 'C001',
      );

      service.addTransaction(
        transactionId: 'T010',
        title: 'Bonus',
        amount: 150,
        type: TransactionType.income,
        categoryId: 'C002',
      );

      final result = service.getHistory(
        type: TransactionType.expense,
        categoryId: 'C001',
      );
      expect(result.length, 1);
      expect(result.first.title, 'Dinner');
      expect(result.first.categoryId, 'C001');
      expect(result.first.type, TransactionType.expense);
    });

    // date filter include first and last day
    test('Date filter with first and last day', () {
      service.addTransaction(
        transactionId: 'T011',
        title: 'January 1',
        amount: 200,
        type: TransactionType.expense,
        categoryId: 'C001',
        date: DateTime(2026, 1, 1),
      );

      service.addTransaction(
        transactionId: 'T012',
        title: 'January 15',
        amount: 150,
        type: TransactionType.expense,
        categoryId: 'C001',
        date: DateTime(2026, 1, 15),
      );

      service.addTransaction(
        transactionId: 'T013',
        title: 'January 31',
        amount: 100,
        type: TransactionType.expense,
        categoryId: 'C001',
        date: DateTime(2026, 1, 31),
      );

      final result = service.getHistory(startDate: DateTime(2026,1,1), endDate: DateTime(2026,1,31));
      expect(result.length, 3);
    });
  });
}
