import 'package:fin_grow/data/category_data.dart';
import 'package:fin_grow/models/category_icon.dart';
import 'package:fin_grow/models/transaction.dart';
import 'package:fin_grow/models/transaction_type.dart';
import 'package:fin_grow/screen/edit_transaction.dart';
import 'package:fin_grow/screen/transaction_detail.dart';
import 'package:fin_grow/screen/transaction_form.dart';
import 'package:fin_grow/widget/transaction_type_selector.dart';
import 'package:flutter/material.dart';

class TransactionScreen extends StatefulWidget {
  final List<Transaction> transactions;
  final Function(Transaction) onAddTransaction;
  final Function(Transaction?) onTransactionChanged;
  final VoidCallback onGoHome;
  final bool isFromDrawer;

  const TransactionScreen({
    super.key,
    required this.transactions,
    required this.onAddTransaction,
    required this.onGoHome, required this.onTransactionChanged,
    required this.isFromDrawer,
  });

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
 
  TransactionType? selectedType;
  Future<void> showTransactionDetail(Transaction item) async {
    final action = await Navigator.push<TransactionDetailAction>(
      context,
      MaterialPageRoute(
        builder: (context) => TransactionDetailScreen(transaction: item),
      ),
    );
    if (!mounted) return;
    if (action == TransactionDetailAction.delete) {
      deleteTransaction(item);
    } else if (action == TransactionDetailAction.edit) {
      await editTransaction(item);
    }
  }

  Future<void> addTransaction() async {
    
    final newTransaction = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(builder: (context) => const TransactionForm()),
    );
    if (newTransaction != null) {
      widget.onAddTransaction(newTransaction);
    }
  }
  void deleteTransaction(Transaction item){
    widget.transactions.remove(item);
    widget.onTransactionChanged(null);
  }

  Future<void> editTransaction(Transaction item) async {
    final result = await Navigator.push<EditTransactionResult>(
      context,
      MaterialPageRoute(builder: (_) => EditTransaction(transaction: item)),
    );
    if(result == null || !mounted) return;
    if(result.delete){
      deleteTransaction(item);
      return;
    }
    final saved = result.transaction!;
    item.title = saved.title;
    item.amount = saved.amount;
    item.type = saved.type;
    item.categoryId = saved.categoryId;
    item.description = saved.description;
    item.date = saved.date;
    widget.onTransactionChanged(item);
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
          onPressed: (){
            if (widget.isFromDrawer){
              Navigator.pop(context);

            } else {
              widget.onGoHome();
            }
          },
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
                        final itemCategory = categories.firstWhere(
                          (category) => category.categoryId == item.categoryId,
                        );

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(color: Colors.black),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: ListTile(
                            onTap: () {
                              showTransactionDetail(item);
                            },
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
