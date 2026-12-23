import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fin_grow/services/summary_service.dart';

class FinancialSummaryScreen extends StatefulWidget {
  const FinancialSummaryScreen({super.key, required this.summaryService});

  final SummaryService summaryService;

  @override
  State<FinancialSummaryScreen> createState() => _FinancialSummaryScreenState();
}

class _FinancialSummaryScreenState extends State<FinancialSummaryScreen>{
    int selectedMonth = DateTime.now().month;
    int selectedYear = DateTime.now().year;

  
  @override
  Widget build(BuildContext context) {
    final summary = widget.summaryService.generateSummary(month: selectedMonth, year: selectedYear);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Summary'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Display selected month and year.
            DropdownButton<int>(
              value: selectedMonth,
              items: List.generate(12, (index) {
                return DropdownMenuItem<int>(
                  value: index + 1,
                  child: Text(
                    [
                      'January',
                      'February',
                      'March',
                      'April',
                      'May',
                      'June',
                      'July',
                      'August',
                      'September',
                      'October',
                      'November',
                      'December',
                    ][index],
                  ),
                );
              }),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedMonth = value;
                  });
                }
              },
            ),

            const SizedBox(height: 24),

            // Total Income
            Card(
              child: ListTile(
                title: const Text('Total Income'),
                subtitle: Text(
                  '\$${summary.totalIncome.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Total Expenses
            Card(
              child: ListTile(
                title: const Text('Total Expenses'),
                subtitle: Text(
                  '\$${summary.totalExpenses.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Net Savings
            Card(
              child: ListTile(
                title: const Text('Net Savings'),
                subtitle: Text(
                  '\$${summary.remainingBalance.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            if (summary.totalIncome == 0 && summary.totalExpenses == 0)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: Text(
                    'No transactions yet',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),

            const Spacer(),

            // Back to Dashboard button.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Back to Dashboard'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}