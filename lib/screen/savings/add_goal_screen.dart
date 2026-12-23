import 'package:fin_grow/models/saving_goal.dart';
import 'package:flutter/material.dart';
import 'package:fin_grow/services/saving_goal_service.dart';

class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key, required this.savingGoalService, this.goal});

  final SavingGoalService savingGoalService;
  final SavingGoal? goal;

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen>{
  // name goal input
    final TextEditingController nameController = TextEditingController();

  // target amount input
  final TextEditingController amountController =TextEditingController();

  // store selected deadline
  DateTime? selectedDeadline;

 @override
 void initState(){
  super.initState();

  // check if editing or existing
  if(widget.goal != null){
    nameController.text = widget.goal!.name;
    amountController.text = widget.goal!.targetAmount.toString();
    selectedDeadline = widget.goal!.deadline;
  }
 }
  

  @override
  void dispose() {
    nameController.dispose();
    amountController.dispose();
    super.dispose();
  }

  // open date picker
  Future<void> selectDeadline() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context, 
      initialDate: DateTime.now(),
      firstDate: DateTime.now(), 
      lastDate: DateTime(2100),
    );

    // update slected date if user choose
    if(pickedDate != null){
      setState(() {
        selectedDeadline = pickedDate;
      });
    }
  }

  // validate input and create a new saving goal func
  void saveGoal() {
    final name = nameController.text.trim();
    final amount = double.tryParse(amountController.text);

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a goal name')),
      );
      return;
    }

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid target amount')),
      );
      return;
    }

    if (selectedDeadline == null){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a deadline')),
      );
      return;
    }

    if(widget.goal == null){
      // create a new savings goal.
      widget.savingGoalService.createSavingGoal(
        name: name, 
        targetAmount: amount, 
        deadline: selectedDeadline!);
    } else {
      // update existing saving goal
      widget.savingGoalService.updateGoal(
        goalId: widget.goal!.id,
        name: name,
        targetAmount: amount,
        deadline: selectedDeadline!);
    }

    Navigator.pop(context);

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Savings Goal'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Goal Name', style: TextStyle(fontWeight: FontWeight.bold),),

            const SizedBox(height: 8,),

            // input goal name
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: 'Enter goal name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20,),

            // target amount
            const Text('Target Amount', style: TextStyle(fontWeight: FontWeight.bold),),

            const SizedBox(height: 8,),

            // input target amount
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true,),
              decoration: const InputDecoration(
                hintText: 'Enter target amount',
                prefixText: '\$',
                border: OutlineInputBorder(),


              ),
            ),

            const SizedBox(height: 20,),

            //deadline label.

            const Text('Deadline', style: TextStyle(fontWeight: FontWeight.bold,),),

            const SizedBox(height: 8,),

            // Button
            OutlinedButton.icon(
              onPressed: selectDeadline, 
              icon: const Icon(Icons.calendar_today),
              label: Text(
                selectedDeadline == null ?
                  'Select Deadline': '${selectedDeadline!.day}/' '${selectedDeadline!.month}' '${selectedDeadline!.year}',
              ),
            ),

            const Spacer(),
            // Save button
            Row(
              children:[ 
                Expanded(
                  child: OutlinedButton(
                    onPressed: (){
                      Navigator.pop(context);
                    }, 
                    child: const Text('Cancel'),
                  ),
                ),
                SizedBox(width: 12,),
                Expanded(
                
                  child: ElevatedButton(
                    onPressed: saveGoal,
                    child: const Text('Save Goal'),
                  ),
                ),
              ]
            ),
          ],
        ),),
    );
  }
}