
import 'package:flutter_test/flutter_test.dart';
import 'package:fin_grow/models/wallet.dart';
import 'package:fin_grow/models/saving_goal.dart';
import 'package:fin_grow/services/saving_goal_service.dart';
import 'package:fin_grow/exception/validation_exception.dart';

void main() {
  late Wallet wallet;
  late SavingGoalService service;

  setUp(() {
    wallet = Wallet(
      categories: [],
      transactions: [],
      budgets: [],
      savingsgoals: [],
      nextId: '1',
    );

    service = SavingGoalService(wallet: wallet);
  });

  // Test 1: Create a goal and add savings
  test('Create goal and add savings', () {
    service.createSavingGoal(
      name: 'New Laptop',
      targetAmount: 2000,
      deadline: DateTime(2027, 6, 30),
    );

    final goal = service.findGoal('1');

    service.addSavings('1', 500);

    expect(goal.savedAmount, 500);
    expect(goal.remainingAmount, 1500);
    expect(goal.progressPercent, 25);
  });

  // Test 2: Reject an empty goal name
  test('Reject missing goal name', () {
    expect(
      () => service.createSavingGoal(
        name: '',
        targetAmount: 0,
        deadline: DateTime(2027, 6, 30),
      ),
      throwsA(isA<ValidationException>()),
    );
  });

  // Test 3: Reject zero or negative target amount
  test('Reject non-positive target amount', () {
    expect(
      () => service.createSavingGoal(
        name: 'New Laptop',
        targetAmount: 0,
        deadline: DateTime(2027, 6, 30),
      ),
      throwsA(isA<ValidationException>()),
    );

    expect(
      () => service.createSavingGoal(
        name: 'New Laptop',
        targetAmount: -100,
        deadline: DateTime(2027, 6, 30),
      ),
      throwsA(isA<ValidationException>()),
    );
  });

  // Test 4: Reject zero or negative savings
  test('Reject zero or negative savings', () {
    service.createSavingGoal(
      name: 'New Laptop',
      targetAmount: 2000,
      deadline: DateTime(2027, 6, 30),
    );

    expect(
      () => service.addSavings('1', 0),
      throwsA(isA<ValidationException>()),
    );

    expect(
      () => service.addSavings('1', -100),
      throwsA(isA<ValidationException>()),
    );
  });

  // Test 5: Progress is exactly 100% when target is reached
  test('Progress is 100% when target is reached', () {
    service.createSavingGoal(
      name: 'New Laptop',
      targetAmount: 2000,
      deadline: DateTime(2027, 6, 30),
    );

    service.addSavings('1', 2000);

    final goal = service.findGoal('1');

    expect(goal.progressPercent, 100);
    expect(goal.isCompleted, true);
    expect(goal.remainingAmount, 0);
  });

  // Test 6: Progress never goes above 100%
  test('Progress never exceeds 100%', () {
    service.createSavingGoal(
      name: 'New Laptop',
      targetAmount: 2000,
      deadline: DateTime(2027, 6, 30),
    );

    service.addSavings('1', 2500);

    final goal = service.findGoal('1');

    expect(goal.progressPercent, 100);
    expect(goal.isCompleted, true);
    expect(goal.remainingAmount, 0);
  });

  // Test 7: Update and delete a saving goal
  test('Update and delete a saving goal', () {
    service.createSavingGoal(
      name: 'New Laptop',
      targetAmount: 2000,
      deadline: DateTime(2027, 6, 30),
    );

    service.updateGoal(
      goalId: '1',
      targetAmount: 3000,
    );

    final updatedGoal = service.findGoal('1');

    expect(updatedGoal.targetAmount, 3000);

    service.deleteGoal('1');

    expect(
      () => service.findGoal('1'),
      throwsA(isA<ValidationException>()),
    );

    expect(wallet.savingsgoals, isEmpty);
  });
}
