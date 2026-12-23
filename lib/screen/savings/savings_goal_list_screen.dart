import 'package:flutter/material.dart';
import 'package:fin_grow/services/saving_goal_service.dart';
import 'package:fin_grow/screen/savings/add_goal_screen.dart';
import 'package:fin_grow/screen/savings/add_savings_screen.dart';
import 'package:fin_grow/screen/savings/savings_goal_details_screen.dart';

class SavingsGoalListScreen extends StatefulWidget {
  const SavingsGoalListScreen({super.key, required this.savingGoalService});

  final SavingGoalService savingGoalService;

  @override
  State<SavingsGoalListScreen> createState() => _SavingsGoalListScreenState();
}

class _SavingsGoalListScreenState extends State<SavingsGoalListScreen> {
  @override
  Widget build(BuildContext context) {
    final goals = widget.savingGoalService.wallet.savingsgoals;

    // calculate the total amount
    double totalSaved = 0;
    goals.forEach((goal){
      totalSaved += goal.savedAmount;
    });


    return Scaffold(
      appBar: AppBar(
        title: const Text('Savings Goals', style: TextStyle(fontWeight: FontWeight.bold),
        ),
        //actions: [
          // Add goal
          // IconButton(
          //   onPressed: () async{
          //     await Navigator.push(
          //       context, 
          //       MaterialPageRoute(builder: (context) => AddGoalScreen(
          //         savingGoalService: widget.savingGoalService),
          //       ),
          //     );
          //       setState(() {
                  
          //       });
              
          //   }, 
          //   icon: const Icon(Icons.add),
          //   tooltip: 'Add Goal',
          // ),

          
        //],
      ),
      

      body:Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // summary card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL SAVED',
                      style: TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 8,),
                    Text(
                      '\$${totalSaved.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold,),
                    ),
                    const SizedBox(height: 8,),
                    Text('${goals.length} Goals'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24,),
            // goal section heading
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('My Goals', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),

                Text('${goals.length} Goals'),
              ],
            ),
            const SizedBox(height: 12,),

            // goal or empty state
            Expanded(
              child: goals.isEmpty ? 
                    const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.savings_outlined, size: 60,),
                          SizedBox(height: 12,),
                          Text('No saving goal yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),),
                          SizedBox(height: 4,),

                          Text(
                            'Start creating your first savings goal!',
                          )
                        ],
                      ),
                    )
                    : ListView.builder(
                      itemCount: goals.length,
                      itemBuilder: (context, index){
                        final goal = goals[index];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            onTap: () async {
                              await Navigator.push(
                                context, 
                                MaterialPageRoute(builder: (context) => SavingsGoalDetailsScreen(
                                  goal: goal, 
                                  savingGoalService: widget.savingGoalService),
                                ),
                              );
                              setState(() {
                                
                              });
                            },
                            title: Text(
                              goal.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),

                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 12,),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Progress'),
                                    Text('${goal.progressPercent.toStringAsFixed(0)}%')
                                  ],
                                ),

                                const SizedBox(height: 8,),

                                LinearProgressIndicator(
                                  value: goal.progressPercent /100,
                                  minHeight: 8,
                                  borderRadius: BorderRadius.circular(10),
                                ),

                                const SizedBox(height: 12,),

                                // save and target amounts
                                Text(
                                  '\$${goal.savedAmount.toStringAsFixed(2)}'
                                  '/ \$${goal.targetAmount.toStringAsFixed(2)}',
                                ),

                                // remaining
                                Text(
                                  '\$${goal.remainingAmount.toStringAsFixed(2)} left',
                                  style: const TextStyle(fontSize: 12),
                                ),

                                const SizedBox(height: 8,),

                                Text('Deadline: ''${goal.deadline.day}/''${goal.deadline.month}''${goal.deadline.year}',
                                  style: const TextStyle(fontSize: 12),
                                ),


                              ],
                            ),

                            contentPadding: const EdgeInsets.all(16),
                          ),
                        );
                      }
                      ),
             ),
             SizedBox(height: 16,),

             // saving goal button
             SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (context) => AddGoalScreen(
                      savingGoalService: widget.savingGoalService,
                     
                      ),
                    ),
                  );
                  setState(() {
                    
                  });
                }, 
                child: const Text('Create Saving Goal'),
              ),
             ),
          ],
        ),
      )
    );
  }
}