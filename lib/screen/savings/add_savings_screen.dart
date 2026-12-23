import 'package:flutter/material.dart';
import 'package:fin_grow/services/saving_goal_service.dart';

class AddSavingsScreen extends StatefulWidget {
  const AddSavingsScreen({
    super.key,
    required this.savingGoalService,
    required this.goalId,
  });

  final SavingGoalService savingGoalService;
  final String goalId;

  @override
  State<AddSavingsScreen> createState() => _AddSavingsScreenState();
}

class _AddSavingsScreenState extends State<AddSavingsScreen> {
  // Controller for the saving amount.
  final TextEditingController amountController =
      TextEditingController();

  

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  // Validate input and add savings to the selected goal.
  void addSavings() {
    final amount = double.tryParse(amountController.text);

    // Check whether a goal is selected.
    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a savings goal')),
      );
      return;
    }

    // Check whether the amount is valid.
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid saving amount')),
      );
      return;
    }

    // Add the amount to the selected goal.
    widget.savingGoalService.addSavings(widget.goalId, amount);

    // Close the screen after saving.
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final goals = widget.savingGoalService.wallet.savingsgoals;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Savings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Savings Goal',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 8),


            

            Text(
              'Saving Amount',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 8),

            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                hintText: 'Enter amount to save',
                prefixText: '\$',
                border: OutlineInputBorder(),
              ),
            ),

            Spacer(),

            Row(
              children: [
                // Cancel button
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Cancel'),
                  ),
                ),

                SizedBox(width: 12),

                // Save button
                Expanded(
                  child: ElevatedButton(
                    onPressed: addSavings,
                    child: const Text('Save'),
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