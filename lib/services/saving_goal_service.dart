import 'package:fin_grow/exception/validation_exception.dart';
import 'package:fin_grow/models/saving_goal.dart';
import 'package:fin_grow/models/wallet.dart';


class SavingGoalService {
  final Wallet wallet;

  SavingGoalService({
    required this.wallet,
  });

  // create a saving goal
  void createSavingGoal({
    required String name,
    required double targetAmount,
    required DateTime deadline,
  }) {
    if (name.trim().isEmpty) {
      throw ValidationException('Saving goal name cannot be empty');
    }
    if (targetAmount <= 0) {
      throw ValidationException('Target amount must be greater than 0.');
    }
  

    // generate ID
    final nextNumber = int.tryParse(wallet.nextId);

    if (nextNumber == null) {
      throw ValidationException('Wallet nextId must be numeric.');

    }
    // create saving goal

    final goal = SavingGoal(
      id: wallet.nextId, 
      name: name, 
      targetAmount: targetAmount, 
      savedAmount: 0, 
      createdAt: DateTime.now(), 
      deadline: deadline,
      );

      // add goal to waallet
    wallet.savingsgoals.add(goal);
      // update id
    wallet.nextId = (nextNumber + 1).toString();

    
  }

  // find by id
  SavingGoal findGoal(String goalId) {
    for (final goal in wallet.savingsgoals){
      if (goal.id == goalId) {
        return goal;
      }
    }

    throw ValidationException('Saving goal does not exist');
  }

  // Add saving to a goal
  void addSavings(String goalId, double amount) {
    if (amount <= 0){
      throw ValidationException('Saving amount must be greater than 0');
    }

    final goal = findGoal(goalId);

    goal.savedAmount += amount;
  }
  
  // Update saving goal information
  void updateGoal({
    required String goalId,
    String? name,
    double? targetAmount,
    DateTime? deadline,
  }) {
    final goal = findGoal(goalId);
    if(name != null) {
      if(name.trim().isEmpty){
        throw ValidationException('Saving goal name cannot be empty.');
      }
       goal.name = name;
    }
    
  
    if (targetAmount != null){
      if (targetAmount <= 0) {
        throw ValidationException('Target amount must be greater than 0');
      }
      goal.targetAmount = targetAmount;
    }
    if(deadline != null){
      goal.deadline = deadline;
    }
  }

  // delete a saving goal
  void deleteGoal(String goalId) {
    final goal = findGoal(goalId);
    wallet.savingsgoals.remove(goal);
  }

  // get saving goal progress
  double getProgress(String goalId){
    final goal = findGoal(goalId);

    return goal.progressPercent;
  }

}