import 'package:fin_grow/models/budget_status.dart';
import 'package:fin_grow/models/balance_card.dart';
import 'package:fin_grow/models/budget.dart';
import 'package:fin_grow/models/transaction.dart';
import 'package:fin_grow/models/wallet.dart';
import 'package:fin_grow/services/budget_service.dart';
import 'package:flutter/material.dart';

Future<void> showBudgetWarning(
  BuildContext context,
  Wallet wallet,
  Transaction transaction,
) async {
  final service = BudgetService(wallet: wallet);
  for (final budget in wallet.budgets) {
    if (budget.appliesTo(transaction) && service.getWarning(budget)) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BudgetWarningScreen(budget: budget, service: service),
        ),
      );
      return;
    }
  }
}

class BudgetWarningScreen extends StatelessWidget {
  final Budget budget;
  final BudgetService service;

  const BudgetWarningScreen({
    super.key,
    required this.budget,
    required this.service,
  });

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
    final remaining = service.getRemaining(budget);
    final color = remaining < 0 ? Colors.red : Colors.orange;
    final message = remaining < 0
        ? 'You are over your ${budget.budgetName} budget!'
        : remaining == 0
        ? 'You used all of your ${budget.budgetName} budget.'
        : 'You are close to your ${budget.budgetName} limit.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget'),
        shape: const Border(bottom: BorderSide(color: Colors.black)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              border: Border.all(color: color),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: color),
                const SizedBox(width: 12),
                Expanded(child: Text(message)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          budgetCard(budget),
          const SizedBox(height: 8),
          InputDecorator(
            decoration: InputDecoration(
              labelText: 'Remaining',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(MoneyFormatter.format(remaining)),
          ),
          const SizedBox(height: 60),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Dismiss'),
          ),
        ],
      ),
    );
  }
}