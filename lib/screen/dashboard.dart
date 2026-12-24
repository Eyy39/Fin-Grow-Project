import 'package:fin_grow/models/transaction.dart';
import 'package:fin_grow/models/wallet.dart';
import 'package:fin_grow/screen/budgets/budget_screen.dart';
import 'package:fin_grow/screen/budgets/budget_warning.dart';
import 'package:fin_grow/services/summary_service.dart';
import 'package:fin_grow/widget/bottom_nav.dart';
import 'package:fin_grow/screen/home_screen.dart';
import 'package:fin_grow/screen/transaction_screen.dart';
import 'package:flutter/material.dart';
import 'package:fin_grow/screen/savings/savings_goal_list_screen.dart';
import 'package:fin_grow/data/sample_wallet.dart';
import 'package:fin_grow/services/saving_goal_service.dart';
import 'package:fin_grow/screen/financial_summary/financial_summary_screen.dart';


class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();

}

class _DashboardState extends State<Dashboard> {
  int selectedIndex = 0;
  List<Transaction> get transactions => wallet.transactions;

  // store the wallet thhat contains the sample saving_goal.
  final Wallet wallet = createSampleWallet();

  //create the servisce using wallet
  late final SavingGoalService savingGoalService = SavingGoalService(wallet: wallet);
  late final SummaryService summaryService =SummaryService(wallet: wallet);

  Future<void> addTransaction(Transaction newTransaction) async {
    
    setState(() {
      transactions.add(newTransaction);
    });
    await showBudgetWarning(context, wallet, newTransaction);
  }

  void goToHome() {
    setState(() {
      selectedIndex = 0;
    });
  }
  Future<void> transactionChanged(Transaction? transaction) async{
    setState(() {
    });
    if(transaction != null){
      await showBudgetWarning(context, wallet, transaction);
    }
  }

  @override
  Widget build(BuildContext context) {
    // List of screens matching your 4 bottom nav tabs
    final List<Widget> pages = [
      HomeScreen(
        transactions: transactions, 
        summaryService: summaryService,
        savingGoalService: savingGoalService,
        onAddTransaction: addTransaction,
        onGoHome: goToHome,
        onTransactionChanged: transactionChanged,),

      TransactionScreen(
        transactions: transactions,
        onAddTransaction: addTransaction,
        onGoHome: goToHome,
        onTransactionChanged: transactionChanged,
        isFromDrawer: false,
      ),
      BudgetScreen(wallet: wallet, onGoHome: goToHome),
      // Display the savings goals screen
      SavingsGoalListScreen(savingGoalService: savingGoalService),
      //const Scaffold(body: Center(child: Text('Goal'))),
    ];

    return Scaffold(
      // Shows the currently selected page
      body: IndexedStack(index: selectedIndex, children: pages),

      bottomNavigationBar: BottomNav(
        currentIndex: selectedIndex,
        onTap: (int index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }
}
