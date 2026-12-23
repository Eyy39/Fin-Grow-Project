import 'package:fin_grow/data/category_data.dart';
import 'package:fin_grow/models/category.dart';
import 'package:fin_grow/models/transaction.dart';
import 'package:fin_grow/models/transaction_type.dart';
import 'package:fin_grow/widget/transaction_type_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// What the form sends back: a saved transaction, or a delete request.
class EditTransactionResult {
  final Transaction? transaction;
  final bool delete;

  const EditTransactionResult.save(Transaction this.transaction)
    : delete = false;
  const EditTransactionResult.delete() : transaction = null, delete = true;
}

class EditTransaction extends StatefulWidget {
  final Transaction transaction;

  const EditTransaction({super.key, required this.transaction});

  @override
  State<EditTransaction> createState() => _EditTransactionState();
}

class _EditTransactionState extends State<EditTransaction> {
  final _formKey = GlobalKey<FormState>();
  final amountController = TextEditingController();
  final noteController = TextEditingController();
  final dateController = TextEditingController();
  TransactionType type = TransactionType.expense;
  Category? selectedCategory;
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    final old = widget.transaction;
    type = old.type;
    selectedCategory = categories.firstWhere(
      (c) => c.categoryId == old.categoryId,
    );
    selectedDate = old.date;
    amountController.text = old.amount.toStringAsFixed(2);
    noteController.text = old.description;
    dateController.text = _formatDate(selectedDate);
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    dateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      selectedDate = picked;
      dateController.text = _formatDate(picked);
    }
  }

  void save() {
    if (!_formKey.currentState!.validate()) return;

    final transaction = Transaction(
      transactionId: widget.transaction.transactionId,
      title: selectedCategory!.categoryName,
      amount: double.parse(amountController.text),
      type: type,
      description: noteController.text.trim(),
      date: selectedDate,
      categoryId: selectedCategory!.categoryId,
    );
    Navigator.pop(context, EditTransactionResult.save(transaction));
  }

  Future<bool> confirmDelete() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction?'),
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
    Navigator.pop(context, const EditTransactionResult.delete());
  }

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
  );

  @override
  Widget build(BuildContext context) {
    final options = categories.where((c) => c.type == type).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Transaction'),
        shape: const Border(bottom: BorderSide(color: Colors.black)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TransactionTypeSelector(
              selectedType: type,
              onChanged: (newType) {
                if (newType == null) return;
                setState(() {
                  type = newType;
                  selectedCategory = null;
                });
              },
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
              decoration: _decoration('Amount').copyWith(prefixText: '\$'),
              validator: (value) {
                final amount = double.tryParse(value ?? '');
                if (amount == null || amount <= 0) {
                  return 'Please enter a valid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<Category>(
              key: ValueKey(type), // resets when the type changes
              initialValue: selectedCategory,
              decoration: _decoration('Category'),
              items: [
                for (final c in options)
                  DropdownMenuItem(value: c, child: Text(c.categoryName)),
              ],
              onChanged: (value) => selectedCategory = value,
              validator: (value) =>
                  value == null ? 'Please select a category' : null,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: dateController,
              readOnly: true,
              onTap: pickDate,
              decoration: _decoration('Date')
                  .copyWith(suffixIcon: const Icon(Icons.calendar_today)),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: noteController,
              decoration: _decoration('Note'),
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