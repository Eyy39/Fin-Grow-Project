import 'package:fin_grow/models/budget.dart';
import 'package:fin_grow/models/transaction_type.dart';
import 'package:fin_grow/models/wallet.dart';
import 'package:fin_grow/services/budget_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AddBudget extends StatefulWidget {
  final Wallet wallet;

  const AddBudget({super.key, required this.wallet});

  @override
  State<AddBudget> createState() => _AddBudgetState();
}

class _AddBudgetState extends State<AddBudget> {
  final _formKey = GlobalKey<FormState>();
  final amountController = TextEditingController();
  String? categoryId;
  String period = 'Monthly';
  double alertPercent = 80;

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  /// Start and end date of the current week, month or year.
  (DateTime, DateTime) _dates() {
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

    service.createBudget(
      budgetName: widget.wallet.categories
          .firstWhere((c) => c.categoryId == categoryId)
          .categoryName,
      amount: amount,
      categoryId: categoryId!,
      startDate: start,
      endDate: end,
      alertPercent: alertPercent,
    );
    Navigator.pop(context);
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
        title: const Text('New Budget'),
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
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}