import 'package:flutter/material.dart';

class BalanceCard extends StatelessWidget {
  final double balance;
  final double income;
  final double expense;

  const BalanceCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        // Background gradient
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2EAD59),
            Color(0xFF167D43),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        // Soft green shadow
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Balance',
                style: TextStyle(
                  color: Color(0xFFD6EDE4),
                  fontSize: 13,
                ),
              ),
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white24,
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Total balance
          Text(
            MoneyFormatter.format(balance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: 20),
          // Income and Expense
          Row(
            children: [
              const Icon(
                Icons.arrow_downward_rounded,
                color: Color(0xFFB9F6D0),
                size: 16,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '${MoneyFormatter.format(income)} in',
                  style: const TextStyle(
                    color: Color(0xFFD6EDE4),
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              const Icon(
                Icons.arrow_upward_rounded,
                color: Color(0xFFFFD0D0),
                size: 16,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '${MoneyFormatter.format(expense)} out',
                  style: const TextStyle(
                    color: Color(0xFFD6EDE4),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MoneyFormatter {
  const MoneyFormatter._();

  static String format(double value) {
    final sign = value.isNegative ? '-' : '';
    return '$sign\$${value.abs().toStringAsFixed(2)}';
  }
}
