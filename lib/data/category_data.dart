import 'package:fin_grow/models/category.dart';
import 'package:fin_grow/models/transaction_type.dart';

List<Category> categories = [
  Category(categoryId: 'C001',categoryName: 'Salary',type: TransactionType.income,),
  Category(categoryId: 'C002',categoryName: 'Bonus',type: TransactionType.income,),

  Category(categoryId: 'C003', categoryName: 'Drink', type: TransactionType.expense),
  Category(categoryId: 'C004', categoryName: 'Food', type: TransactionType.expense),
  Category(categoryId: 'C005', categoryName: 'Transport', type: TransactionType.expense),
  Category(categoryId: 'C006', categoryName: 'Shopping', type: TransactionType.expense),
  Category(categoryId: 'C007', categoryName: 'Bill', type: TransactionType.expense),
  Category(categoryId: 'C007', categoryName: 'Emergency', type: TransactionType.expense),

];
