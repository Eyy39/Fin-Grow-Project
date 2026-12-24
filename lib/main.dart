import 'package:fin_grow/screen/dashboard.dart';
import 'package:fin_grow/screen/home_screen.dart';
import 'package:fin_grow/screen/transaction_form.dart';
import 'package:fin_grow/screen/transaction_screen.dart';
import 'package:flutter/material.dart';
import 'package:fin_grow/theme/app_theme.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Dashboard(),
    ),
  );
}
