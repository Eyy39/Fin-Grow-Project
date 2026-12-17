import 'dart:math';

import 'package:fin_grow/data/category_data.dart';
import 'package:fin_grow/models/category.dart';
import 'package:fin_grow/models/transaction.dart';
import 'package:fin_grow/models/transaction_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TransactionForm extends StatefulWidget {
  const TransactionForm({super.key});

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final amountController = TextEditingController();
  final textController = TextEditingController();
  final dateController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  TransactionType type = TransactionType.expense;
  Category? selectedCategory;
  DateTime? selectedDate = DateTime.now();

  void backToPrePage() {
    Navigator.pop(context);
  }

  void selectedType(TransactionType newType) {
    setState(() {
      type = newType;
      selectedCategory = null;
    });
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      selectedDate = picked;
      dateController.text = '${picked.day}/${picked.month}/${picked.year}';
    }
  }

  void saveForm() {
    // Check all that validator pass
    if (_formKey.currentState!.validate()) {
      final newTransaction = Transaction(
        transactionId: DateTime.now().microsecondsSinceEpoch.toString(),
        title: selectedCategory!.categoryName,
        amount: double.parse(amountController.text),
        type: selectedCategory!.type,
        date: selectedDate!,
        categoryId: selectedCategory!.categoryId,
      );

      Navigator.pop(context, newTransaction);
    }
  }

  @override
  void dispose() {
    textController.dispose();
    amountController.dispose();
    dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final category = categories.where((c) => c.type == type).toList();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: backToPrePage,
          icon: Icon(Icons.arrow_back),
        ),
        title: Text('Add Trasanction'),
        titleTextStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 25),
        shape: const Border(bottom: BorderSide(color: Colors.black, width: 1)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton(
                      onPressed: () => selectedType(TransactionType.expense),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: type == TransactionType.expense
                            ? Colors.lightBlueAccent.shade100
                            : Colors.grey.shade300,
                        foregroundColor: type == TransactionType.expense
                            ? Colors.white
                            : Colors.black,
                      ),
                      child: Text('Expense'),
                    ),

                    ElevatedButton(
                      onPressed: () => selectedType(TransactionType.income),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: type == TransactionType.income
                            ? Colors.lightBlueAccent.shade100
                            : Colors.grey.shade300,
                        foregroundColor: type == TransactionType.income
                            ? Colors.white
                            : Colors.black,
                      ),
                      child: Text('Income'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixText: '\$',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a valid amount';
                    }
                    final amount = double.tryParse(value);
                    if (amount == null || amount <= 0) {
                      return 'Please enter a valid number';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),
                DropdownButtonFormField<Category>(
                  value: selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  items: category.map((Category c) {
                    return DropdownMenuItem<Category>(
                      value: c,
                      child: Text(c.categoryName),
                    );
                  }).toList(),
                  onChanged: (Category? newvalue) {
                    setState(() {
                      selectedCategory = newvalue;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select a category';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),
                TextFormField(
                  controller: dateController,
                  onTap: pickDate,
                  decoration: InputDecoration(
                    labelText: 'Date',
                    suffixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a date';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),
                TextFormField(
                  controller: textController,
                  decoration: InputDecoration(
                    labelText: 'Note',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: backToPrePage,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 20,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadiusGeometry.circular(20),
                        ),
                        backgroundColor: Colors.red,
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: saveForm,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 20,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadiusGeometry.circular(20),
                        ),
                        backgroundColor: Colors.lightBlue,
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
