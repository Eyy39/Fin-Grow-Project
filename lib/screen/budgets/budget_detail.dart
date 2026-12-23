import 'package:fin_grow/models/budget_status.dart';
import 'package:fin_grow/models/balance_card.dart';
import 'package:fin_grow/models/budget.dart';
import 'package:fin_grow/models/wallet.dart';
import 'package:fin_grow/screen/budgets/edit_budget.dart';
import 'package:fin_grow/services/budget_service.dart';
import 'package:flutter/material.dart';

class BudgetDetailScreen extends StatefulWidget {
  final Wallet wallet;
  final Budget budget;

  const BudgetDetailScreen({
    super.key,
    required this.wallet,
    required this.budget,
  });

  @override
  State<BudgetDetailScreen> createState() => _BudgetDetailScreenState();
}

class _BudgetDetailScreenState extends State<BudgetDetailScreen> {
  BudgetService get service => BudgetService(wallet: widget.wallet);

  Future<void> edit() async {
    final result = await Navigator.push<EditBudgetResult>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EditBudget(wallet: widget.wallet, budget: widget.budget),
      ),
    );
    if (!mounted) return;

    if (result == EditBudgetResult.deleted) {
      Navigator.pop(context);
    } else if (result == EditBudgetResult.saved) {
      setState(() {});
    }
  }

  Future<bool> confirmDelete() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Budget?'),
        content: const Text('Are you sure you want to delete it?'),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> delete() async {
    final confirmed = await confirmDelete();
    if (!confirmed || !mounted) return;
    service.deleteBudget(widget.budget.budgetId);
    Navigator.pop(context);
  }

  Widget budgetCard(Budget budget) {
    final spent = service.getSpent(budget);
    final status = service.getStatus(budget);
    final color = status == BudgetStatus.exceeded
        ? Colors.red
        : status == BudgetStatus.warning
        ? Colors.orange
        : Colors.green;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Colors.black),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        title: Row(
          children: [
            Expanded(child: Text(budget.budgetName)),
            Text(
              '${MoneyFormatter.format(spent)} / '
              '${MoneyFormatter.format(budget.amount)}',
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: LinearProgressIndicator(
            value: (spent / budget.amount).clamp(0.0, 1.0),
            minHeight: 10,
            color: color,
            backgroundColor: Colors.grey.shade300,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budget = widget.budget;
    final expenses = widget.wallet.transactions.where(budget.appliesTo).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Details'),
        shape: const Border(bottom: BorderSide(color: Colors.black)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Spent vs Limit', textAlign: TextAlign.center),
          const SizedBox(height: 8),
          budgetCard(budget),
          Text(
            'Remaining: '
            '${MoneyFormatter.format(service.getRemaining(budget))}',
          ),
          const SizedBox(height: 24),
          const Text(
            'Recent Expenses',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (expenses.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('No expenses yet')),
            ),
          for (final item in expenses.take(5))
            Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    item.description.isEmpty ? item.title : item.description,
                  ),
                  subtitle: Text(
                    '${item.date.day}/${item.date.month}/${item.date.year}',
                  ),
                  trailing: Text(
                    '-${MoneyFormatter.format(item.amount)}',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
                const Divider(height: 1),
              ],
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: edit,
                  style: FilledButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 40),
              Expanded(
                child: FilledButton(
                  onPressed: delete,
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Delete'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}