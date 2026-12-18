import 'package:fin_grow/models/transaction_type.dart';
import 'package:flutter/material.dart';

class TransactionTypeSelector extends StatelessWidget {
  final TransactionType? selectedType;
  final ValueChanged<TransactionType?> onChanged;
  final bool showAll;

  const TransactionTypeSelector({
    super.key,
    this.selectedType,
    required this.onChanged,
    this.showAll = false,
  });
  @override
  Widget build(BuildContext context) {
    return SegmentedButton<TransactionType?>(
      showSelectedIcon: false,
      segments: [
        if (showAll) ButtonSegment(value: null, label: Text('All')),
        ButtonSegment(value: TransactionType.expense, label: Text('Expense')),
        ButtonSegment(value: TransactionType.income, label: Text('Income')),
      ],
      selected: {selectedType},
      onSelectionChanged: (newSelection) {
        onChanged(newSelection.first);
      },
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: Colors.lightBlueAccent.shade100,
        selectedForegroundColor: Colors.white,
        backgroundColor: Colors.grey.shade300,
        foregroundColor: Colors.black,
      ),
    );
  }
}
