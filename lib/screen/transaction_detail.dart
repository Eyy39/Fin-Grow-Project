
import 'package:fin_grow/models/balance_card.dart';
import 'package:fin_grow/models/category_icon.dart';
import 'package:fin_grow/models/transaction.dart';
import 'package:fin_grow/models/transaction_type.dart';
import 'package:flutter/material.dart';

enum TransactionDetailAction { edit, delete }

class TransactionDetailScreen extends StatelessWidget {
  final Transaction transaction;

  const TransactionDetailScreen({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? Color(0xFF238B5A) : Color(0xFFD94F54);
    final note = transaction.description.trim();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed:() => Navigator.pop(context),
          icon: Icon(Icons.arrow_back),
        ),
        title: Text('Trasanction Details'),
        titleTextStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 25),

      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.teal.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.teal.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  TransactionCategoryIcon(
                    category: transaction.title,
                    radius: 28,
                    iconSize: 24,
                    color: color,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.title,
                          style: const TextStyle(
                            color: Color.fromARGB(255, 37, 154, 41),
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isIncome ? 'Income' : 'Expense',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${isIncome ? '+' : '-'}${MoneyFormatter.format(transaction.amount)}',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Transaction information',
              style: TextStyle(
                color: Color.fromARGB(255, 37, 154, 41),
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            _DetailRow(
              label: 'Type',
              value: isIncome ? 'Income' : 'Expense',
            ),
            _DetailRow(
              label: 'Amount',
              value: MoneyFormatter.format(transaction.amount),
            ),
            _DetailRow(
              label: 'Category',
              value: transaction.title,
            ),
            _DetailRow(
              label: 'Date',
              value: _formatDate(transaction.date),
            ),
            _DetailRow(
              label: 'Note',
              value: note.isEmpty ? 'No note added' : note,
            ),
            _DetailRow(
              label: 'Reference',
              value: transaction.transactionId.length > 10
                  ? transaction.transactionId.substring(
                      transaction.transactionId.length - 10,
                    )
                  : transaction.transactionId,
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(
                      context,
                      TransactionDetailAction.edit,
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pop(
                      context,
                      TransactionDetailAction.delete,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: Color(0xFFD94F54),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: Color.fromARGB(255, 37, 154, 41),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color.fromARGB(255, 37, 154, 41),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');

  return '$day/$month/${date.year}';
}
