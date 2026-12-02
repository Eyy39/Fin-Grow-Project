
class FinancialSummary {
  final double totalIncome;
  final double totalExpenses;
  final double remainingBalance;
  final Map<String, double> expensesByCategory;

  FinancialSummary({
    required this.totalIncome,
    required this.totalExpenses,
    required this.remainingBalance,
    required Map<String, double> expensesByCategory,
  }) : expensesByCategory = Map.unmodifiable(expensesByCategory);

  
}