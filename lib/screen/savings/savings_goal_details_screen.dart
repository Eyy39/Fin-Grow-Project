import 'package:flutter/material.dart';
import 'package:fin_grow/models/saving_goal.dart';
import 'package:fin_grow/services/saving_goal_service.dart';
import 'package:fin_grow/screen/savings/add_savings_screen.dart';
import 'package:fin_grow/screen/savings/add_goal_screen.dart';

class SavingsGoalDetailsScreen extends StatefulWidget {
  const SavingsGoalDetailsScreen({
    super.key,
    required this.goal,
    required this.savingGoalService,
  });

  final SavingGoal goal;
  final SavingGoalService savingGoalService;

  @override
  State<SavingsGoalDetailsScreen> createState() =>
      _SavingsGoalDetailsScreenState();
}

class _SavingsGoalDetailsScreenState
    extends State<SavingsGoalDetailsScreen> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Savings Goal Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Goal name
            Text(
              widget.goal.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 24),

            // Progress percentage
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Progress'),
                Text(
                  '${widget.goal.progressPercent.toStringAsFixed(0)}%',
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Progress bar
            LinearProgressIndicator(
              value: widget.goal.progressPercent / 100,
              minHeight: 10,
              borderRadius: BorderRadius.circular(10),
            ),

            const SizedBox(height: 20),

            // Saved amount
            Text(
              'Saved Amount: \$${widget.goal.savedAmount.toStringAsFixed(2)}',
            ),

            const SizedBox(height: 8),

            // Target amount
            Text(
              'Target Amount: \$${widget.goal.targetAmount.toStringAsFixed(2)}',
            ),

            const SizedBox(height: 8),

            // Remaining amount
            Text(
              'Remaining: \$${widget.goal.remainingAmount.toStringAsFixed(2)}',
            ),

            const SizedBox(height: 8),

            // Deadline
            Text(
              'Deadline: ${widget.goal.deadline.day}/${widget.goal.deadline.month}/${widget.goal.deadline.year}',
            ),

            const Spacer(),

            // Add Savings button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async{
                  await Navigator.push(
                    context, 
                    MaterialPageRoute(
                      builder: (context) => AddSavingsScreen(
                        savingGoalService: widget.savingGoalService,
                        goalId: widget.goal.id,
                        ),
                      ),
                    );

                    setState(() {
                      
                    });
                },
                child: const Text('Add Savings'),
              ),
            ),

            const SizedBox(height: 12),

            // Edit and Delete buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async{
                      await Navigator.push(
                        context, 
                        MaterialPageRoute(builder: (context) => AddGoalScreen(
                          savingGoalService: widget.savingGoalService,
                          goal: widget.goal,),
                        ),
                      );
                      setState(() {
                        
                      });
                      
                    },
                    child: const Text('Edit'),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      widget.savingGoalService.deleteGoal(widget.goal.id);

                      Navigator.pop(context);
                    },
                    child: const Text('Delete'),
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