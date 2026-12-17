import 'package:fin_grow/models/transaction.dart';
import 'package:fin_grow/screen/bottom_nav.dart';
import 'package:fin_grow/screen/home_screen.dart';
import 'package:fin_grow/screen/transaction_screen.dart';
import 'package:flutter/material.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int selectedIndex = 0;
  final List<Transaction> transactions = [];

  void addTransaction(Transaction newTransaction) {
    setState(() {
      transactions.add(newTransaction);
    });
  }

  @override
  Widget build(BuildContext context) {
    // List of screens matching your 4 bottom nav tabs
    final List<Widget> pages = [
      HomeScreen(transactions: transactions),
      TransactionScreen(
        transactions: transactions,
        onAddTransaction: addTransaction,
      ),
      const Scaffold(body: Center(child: Text('Budget'))),
      const Scaffold(body: Center(child: Text('Goal'))),
    ];

    return Scaffold(
      // Shows the currently selected page
      body: pages[selectedIndex],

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
