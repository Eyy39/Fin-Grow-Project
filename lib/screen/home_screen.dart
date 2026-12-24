
import 'package:fin_grow/data/category_data.dart';
import 'package:fin_grow/models/balance_card.dart';
import 'package:fin_grow/models/category_icon.dart';
import 'package:fin_grow/models/transaction.dart';
import 'package:fin_grow/models/transaction_type.dart';
import 'package:fin_grow/services/saving_goal_service.dart';
import 'package:fin_grow/widget/transaction_type_selector.dart';
import 'package:fin_grow/screen/transaction_screen.dart';
import 'package:flutter/material.dart';

import 'package:fin_grow/services/summary_service.dart';
import 'package:fin_grow/screen/financial_summary/financial_summary_screen.dart';
import 'package:fin_grow/screen/savings/savings_goal_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final List<Transaction> transactions;
  final SummaryService summaryService;
  final SavingGoalService savingGoalService;

  // Transaction callbacks
  final void Function(Transaction) onAddTransaction;
  final VoidCallback onGoHome;
  final void Function(Transaction?) onTransactionChanged;

  const HomeScreen({
    super.key,
    required this.transactions,
    required this.summaryService,
    required this.savingGoalService,
    required this.onAddTransaction,
    required this.onGoHome,
    required this.onTransactionChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TransactionType? selectedType;
  bool showAllTransactions = false;

  @override
  Widget build(BuildContext context) {
    // Filter by selected type
    final filteredTransactions =
        widget.transactions
            .where((item) => selectedType == null || item.type == selectedType)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    // Display all transactions or only the latest five.
    final displayedTransactions = showAllTransactions
        ? filteredTransactions
        : filteredTransactions.take(5).toList();

    // Calculate total income and expense.
    final income = _totalFor(TransactionType.income);
    final expense = _totalFor(TransactionType.expense);

    return Scaffold(
      // Navigation drawer
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FinGrow',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    'Manage Your Money Wisely',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'GENERAL',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Financial Reports
            ListTile(
              leading: const Icon(Icons.assessment),
              title: const Text('Financial Reports'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FinancialSummaryScreen(
                      summaryService: widget.summaryService,
                    ),
                  ),
                );
              },
            ),

            // Transaction History
            ListTile(
              leading: const Icon(Icons.date_range),
              title: const Text('Transaction History'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TransactionScreen(
                      transactions: widget.transactions,
                      onAddTransaction: widget.onAddTransaction,
                      onGoHome: widget.onGoHome,
                      onTransactionChanged: widget.onTransactionChanged,
                      isFromDrawer: true,
                    ),
                  ),
                );
              },
            ),

            // Saving Goal
            ListTile(
              leading: const Icon(Icons.savings),
              title: const Text('Saving Goal'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SavingsGoalListScreen(
                      savingGoalService: widget.savingGoalService,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),

      // App bar
      appBar: AppBar(
        title: const Text('FinGrow'),
        titleTextStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 30,
          color: Colors.white,
        ),
        shape: const Border(
          bottom: BorderSide(color: Colors.black, width: 1),
        ),
      ),

      // Body
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Balance card
          BalanceCard(
            balance: income - expense,
            income: income,
            expense: expense,
          ),

          const SizedBox(height: 20),

          // Transaction type selector
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: TransactionTypeSelector(
                selectedType: selectedType,
                showAll: false,
                onChanged: (newType) {
                  setState(() {
                    selectedType = newType;
                    showAllTransactions = false;
                  });
                },
              ),
            ),
          ),

          // Financial summary button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FinancialSummaryScreen(
                        summaryService: widget.summaryService,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.bar_chart),
                label: const Text(
                  'View Financial Summary',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Recent activity heading
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Activity',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: filteredTransactions.length <= 5
                      ? null
                      : () {
                          setState(() {
                            showAllTransactions = !showAllTransactions;
                          });
                        },
                  child: Text(
                    showAllTransactions ? 'Show less' : 'See All',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Recent transactions
          if (displayedTransactions.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 45,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No transactions yet',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...displayedTransactions.map((item) {
              final isIncome = item.type == TransactionType.income;

              final itemCategory = categories.firstWhere(
                (category) => category.categoryId == item.categoryId,
              );

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.black12),
                ),
                child: ListTile(
                  leading: TransactionCategoryIcon(
                    category: itemCategory.categoryName,
                    radius: 24,
                    iconSize: 21,
                  ),
                  title: Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${item.date.day}/${item.date.month}/${item.date.year}'
                    ' • ${item.description}',
                  ),
                  trailing: Text(
                    '${isIncome ? '+' : '-'}\$${item.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isIncome ? Colors.green : Colors.red,
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  // Calculate total income or expense.
  double _totalFor(TransactionType type) {
    return widget.transactions
        .where((item) => item.type == type)
        .fold<double>(0, (sum, item) => sum + item.amount);
  }
}
