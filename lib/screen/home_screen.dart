import 'package:fin_grow/models/transaction.dart';
import 'package:fin_grow/models/transaction_type.dart';
import 'package:fin_grow/screen/transaction_screen.dart';
import 'package:fin_grow/widget/transaction_type_selector.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final List<Transaction> transactions;
  const HomeScreen({
    super.key,
    required this.transactions,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TransactionType? selectedType;
  bool showAllTransactions = false;
  @override
  Widget build(BuildContext context) {
    // filter by selected type
    final filteredTransactions = widget.transactions
        .where((item) => selectedType == null || item.type == selectedType)
        .toList();
    // newest transactions
    filteredTransactions.sort((a, b) => b.date.compareTo(a.date));
    final displayedTransactions = showAllTransactions
        ? filteredTransactions
        : filteredTransactions.take(5).toList();
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.green.shade300),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FinGrow',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Manage Your Money Wisely',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: const Text(
                'GENERAL',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.assessment),
              title: Text('Financial Reports'),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.date_range),
              title: Text('Transaction History'),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.savings),
              title: Text('Saving Goal'),
              onTap: () {},
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: Text('FinGrow'),
        titleTextStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 30),
        shape: const Border(bottom: BorderSide(color: Colors.black, width: 1)),
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Container(
            margin: EdgeInsets.all(20),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            width: double.infinity,
            height: 100,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Total Balance',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                SizedBox(height: 10),
                Text(
                  '\$0.00',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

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
                  });
                },
              ),
            ),
          ),
          // const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onPressed,
                icon: const Icon(Icons.bar_chart),
                label: const Text(
                  'View Financial Summary',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Activity',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      showAllTransactions = !showAllTransactions;
                    });
                  },
                  child: Text(showAllTransactions? 'Show less' : 'See All'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Recent Transactions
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
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ],
                ),
              ),
            )
          else
            ...displayedTransactions.map((item) {
              final isIncome = item.type == TransactionType.income;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.black12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isIncome
                        ? Colors.green.shade100
                        : Colors.red.shade100,
                    child: Icon(
                      isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                      color: isIncome ? Colors.green : Colors.red,
                    ),
                  ),

                  title: Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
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
}

void onPressed() {}
