import 'package:fin_grow/models/wallet.dart';
import 'package:fin_grow/models/financial_summary.dart';
import 'package:fin_grow/models/transaction_type.dart';

class SummaryService {
  final Wallet wallet;

  SummaryService({
    required this.wallet,
  });

  FinancialSummary generateSummary({required int month, required int year}) {
    double totalIncome =0;
    double totalExpenses = 0;

    final Map<String, double> expensesByCategory = {};

    // map category id to category name
    final categoryNames = {
      for (final category in wallet.categories)
      category.categoryId: category.categoryName,
    };

    // calculate income and expense
    for (final transaction in wallet.transactions) {

      if (transaction.date.month != month || transaction.date.year != year){
        continue;
      }

      if(transaction.type == TransactionType.income) {
        totalIncome += transaction.amount;
      } else if (transaction.type == TransactionType.expense) {
        totalExpenses += transaction.amount;

        final categoryName = categoryNames[transaction.categoryId] ?? 'Uncategorized';

        expensesByCategory[categoryName] = (expensesByCategory[categoryName] ?? 0) + transaction.amount;
      }
    }

    // calculate remaining balance
    final remainingBalance = totalIncome -totalExpenses;

    // return financial summary
    return FinancialSummary(
      totalIncome: totalIncome, 
      totalExpenses: totalExpenses, 
      remainingBalance: remainingBalance, 
      expensesByCategory: expensesByCategory,
    );
  }
}