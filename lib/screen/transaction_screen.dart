import 'package:fin_grow/models/transaction.dart';
import 'package:fin_grow/models/transaction_type.dart';
import 'package:fin_grow/screen/transaction_form.dart';
import 'package:fin_grow/widget/transaction_type_selector.dart';
import 'package:flutter/material.dart';

class TransactionScreen extends StatefulWidget {
  final List<Transaction> transactions;
  final Function(Transaction) onAddTransaction;
  final VoidCallback onGoHome;
  const TransactionScreen({
    super.key,
    required this.transactions,
    required this.onAddTransaction,
    required this.onGoHome,
  });

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final List<Transaction> transactions = [];
  TransactionType? selectedType;
  // void goBack() {
  //   Navigator.pop(context);
  // }

  Future<void> addTransaction() async {
    final newTransaction = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(builder: (context) => const TransactionForm()),
    );
    if (newTransaction != null) {
      widget.onAddTransaction(newTransaction);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTransactions = selectedType == null
        ? widget.transactions
        : widget.transactions
              .where((item) => item.type == selectedType)
              .toList();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onGoHome,
          icon: Icon(Icons.arrow_back),
        ),
        title: Text('Trasanction'),
        titleTextStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 25),
        actions: [
          IconButton(
            onPressed: addTransaction,
            icon: Icon(Icons.add_box_outlined),
          ),
        ],
        shape: const Border(bottom: BorderSide(color: Colors.black, width: 1)),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsetsGeometry.all(20),
              child: TextField(
                onChanged: (value) => {},
                decoration: InputDecoration(
                  hintText: 'Search',
                  prefixIcon: Icon(Icons.search),
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: TransactionTypeSelector(
                  selectedType: selectedType,
                  showAll: true,
                  onChanged: (newType) {
                    setState(() {
                      selectedType = newType;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Saved Transactions List
            Expanded(
              child: filteredTransactions.isEmpty
                  ? const Center(
                      child: Text('No transactions yet. Tap + to add!'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: filteredTransactions.length,
                      itemBuilder: (context, index) {
                        final item = filteredTransactions[index];
                        final isIncome = item.type == TransactionType.income;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(color: Colors.black),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: ListTile(
                            title: Text(
                              item.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${item.date.day}/${item.date.month}/${item.date.year}'
                              '${item.description.isNotEmpty ? ' • ${item.description}' : ''}',
                            ),
                            trailing: Text(
                              '${isIncome ? '+' : '-'}\$${item.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isIncome ? Colors.green : Colors.red,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
