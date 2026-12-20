import 'package:flutter/material.dart';

class TransactionCategoryIcon extends StatelessWidget {
  final String category;
  final double radius;
  final double iconSize;
  final Color? color;

  const TransactionCategoryIcon({
    super.key,
    required this.category,
    this.radius = 24,
    this.iconSize = 21,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? Colors.teal;
    return CircleAvatar(
      radius: radius,
      backgroundColor: iconColor.withValues(alpha: 0.12),
      child: Icon(_iconFor(category), color: iconColor, size: iconSize),
    );
  }

  IconData _iconFor(String category) {
    switch (category) {
      case 'Salary':
        return Icons.payments_outlined;
      case 'Bonus':
        return Icons.card_giftcard_outlined;
      case 'Drink':
        return Icons.local_drink_outlined;
      case 'Food':
        return Icons.restaurant_outlined;
      case 'Transport':
        return Icons.directions_bus_outlined;
      case 'Shopping':
        return Icons.shopping_bag_outlined;
      case 'Bill':
        return Icons.receipt_long_outlined;
      case 'Emergency':
        return Icons.health_and_safety_outlined;
      default:
        return Icons.category_outlined;
    }
  }
}
