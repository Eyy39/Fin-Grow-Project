import 'package:fin_grow/models/budget.dart';
import 'package:fin_grow/models/transaction_type.dart';
import 'package:fin_grow/models/wallet.dart';
import 'package:fin_grow/services/budget_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum EditBudgetResult { saved, deleted }

class EditBudget extends StatefulWidget {
  final Wallet wallet;

  final Budget budget;

  const EditBudget({super.key, required this.wallet, required this.budget});

  @override
  State<EditBudget> createState() => _EditBudgetState();
}

class _EditBudgetState extends State<EditBudget> {
  final _formKey = GlobalKey<FormState>();
  final amountController = TextEditingController();
  String? categoryId;
  String period = 'Monthly';
  double alertPercent = 80;

  @override
  void initState() {
    super.initState();
    final old = widget.budget;
    amountController.text = old.amount.toStringAsFixed(2);
    categoryId = old.category.categoryId;
    period = _periodOf(old);
    alertPercent = old.alertPercent;
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  String _periodOf(Budget b) {
    final days = b.endDate.difference(b.startDate).inDays;
    if (days <= 7) return 'Weekly';
    if (days <= 31) return 'Monthly';
    return 'Yearly';
  }

  /// Start and end date of the current week, month or year.
  (DateTime, DateTime) _dates() {
    final old = widget.budget;
    // Keep the old dates if the period was not changed
    if (_periodOf(old) == period) {
      return (old.startDate, old.endDate);
    }
    final now = DateTime.now();
    switch (period) {
      case 'Weekly':
        final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
        return (monday, DateTime(monday.year, monday.month, monday.day + 6));
      case 'Monthly':
        return (
          DateTime(now.year, now.month),
          DateTime(now.year, now.month + 1, 0),
        );
      default:
        return (DateTime(now.year), DateTime(now.year, 12, 31));
    }
  }

  void save() {
    if (!_formKey.currentState!.validate()) return;

    final (start, end) = _dates();
    final duplicate = widget.wallet.budgets.any(
      (b) =>
          b.budgetId != widget.budget.budgetId &&
          b.category.categoryId == categoryId &&
          !b.startDate.isAfter(end) &&
          !b.endDate.isBefore(start),
    );
    if (duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This category already has a budget for that period.'),
        ),
      );
      return;
    }

    final service = BudgetService(wallet: widget.wallet);
    final amount = double.parse(amountController.text);

    service.updateBudget(
      budgetId: widget.budget.budgetId,
      amount: amount,
      categoryId: categoryId!,
      startDate: start,
      endDate: end,
      alertPercent: alertPercent,
    );
    Navigator.pop(context, EditBudgetResult.saved);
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
    BudgetService(wallet: widget.wallet).deleteBudget(widget.budget.budgetId);
    Navigator.pop(context, EditBudgetResult.deleted);
  }

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
  );

  @override
  Widget build(BuildContext context) {
    final options = widget.wallet.categories.where(
      (c) => c.type == TransactionType.expense,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Budget'),
        shape: const Border(bottom: BorderSide(color: Colors.black)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            DropdownButtonFormField<String>(
              initialValue: categoryId,
              decoration: _decoration('Category'),
              hint: const Text('Select category'),
              items: [
                for (final c in options)
                  DropdownMenuItem(
                    value: c.categoryId,
                    child: Text(c.categoryName),
                  ),
              ],
              onChanged: (value) => categoryId = value,
              validator: (value) =>
                  value == null ? 'Please select a category' : null,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
              decoration: _decoration('Limit amount')
                  .copyWith(prefixText: '\$'),
              validator: (value) {
                final amount = double.tryParse(value ?? '');
                if (amount == null || amount <= 0) {
                  return 'Please enter a valid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: period,
              decoration: _decoration('Period'),
              items: [
                for (final p in ['Weekly', 'Monthly', 'Yearly'])
                  DropdownMenuItem(value: p, child: Text(p)),
              ],
              onChanged: (value) => period = value!,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<double>(
              initialValue: alertPercent,
              decoration: _decoration('Alert'),
              items: [
                for (final p in <double>[50, 70, 80, 90, 100])
                  DropdownMenuItem(
                    value: p,
                    child: Text('At ${p.toInt()}% of limit'),
                  ),
              ],
              onChanged: (value) => alertPercent = value!,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: save,
                  style: FilledButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text('Save'),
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