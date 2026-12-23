import 'package:fin_grow/data/category_data.dart';
import 'package:fin_grow/models/wallet.dart';
import 'package:fin_grow/models/saving_goal.dart';

Wallet createSampleWallet() {
  return Wallet(
    categories: List.from(categories),
    transactions: [],
    budgets: [],
    savingsgoals: [
      SavingGoal(
        id: '1',
        name: 'New Laptop',
        targetAmount: 1000,
        savedAmount: 500,
        createdAt: DateTime.now(),
        deadline: DateTime(2027, 6, 30),
      ),
      SavingGoal(
        id: '2',
        name: 'Emergency Fund',
        targetAmount: 2000,
        savedAmount: 800,
        createdAt: DateTime.now(),
        deadline: DateTime(2027, 12, 30),
      ),
    ],
    nextId: '3',
  );
}