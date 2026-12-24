import 'package:fin_grow/models/budget_status.dart';
import 'package:fin_grow/models/balance_card.dart';
import 'package:fin_grow/models/budget.dart';
import 'package:fin_grow/models/wallet.dart';
import 'package:fin_grow/screen/budgets/add_budget.dart';
import 'package:fin_grow/screen/budgets/budget_detail.dart';
import 'package:fin_grow/services/budget_service.dart';
import 'package:fin_grow/widget/summary_card.dart';
import 'package:flutter/material.dart';

class BudgetScreen extends StatefulWidget {
  final Wallet wallet;
  final VoidCallback? onGoHome;

  const BudgetScreen({super.key, required this.wallet, required this.onGoHome});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  BudgetService get service => BudgetService(wallet: widget.wallet);

  Future<void> addBudget() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddBudget(wallet: widget.wallet)),
    );
    if (mounted) setState(() {});
  }

  Future<void> openDetail(Budget budget) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            BudgetDetailScreen(wallet: widget.wallet, budget: budget),
      ),
    );
    if (mounted) setState(() {});
  }

  Widget budgetCard(Budget budget, VoidCallback onTap) {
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
        onTap: onTap,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(
                value: (spent / budget.amount).clamp(0.0, 1.0),
                minHeight: 10,
                color: color,
                backgroundColor: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(20),
              ),
              const SizedBox(height: 6,),
              Text('Alert at ${budget.alertPercent.toInt()}%'),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budgets = widget.wallet.budgets;
    final totalBudget = budgets.fold<double>(0, (sum, b) => sum + b.amount);
    final totalSpent = budgets.fold<double>(
      0,
      (sum, b) => sum + service.getSpent(b),
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onGoHome,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Budgets'),
        actions: [
          IconButton(
            onPressed: addBudget,
            icon: const Icon(Icons.add_box_outlined),
          ),
        ],
        shape: const Border(bottom: BorderSide(color: Colors.black)),
      ),
      body: budgets.isEmpty
          ? const Center(
              child: Text('No budget found', style: TextStyle(fontSize: 20)),
            )
          : ListView(
              padding: const EdgeInsets.all(15),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        label: 'Total Budget',
                        value: MoneyFormatter.format(totalBudget),
                        icon: Icons.account_balance_wallet_outlined,
                        color: Colors.green,
                        background: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        label: 'Spent',
                        value: MoneyFormatter.format(totalSpent),
                        icon: Icons.trending_down,
                        color: Colors.red,
                        background: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (final budget in budgets)
                  budgetCard(budget, () => openDetail(budget)),
              ],
            ),
    );
  }
}