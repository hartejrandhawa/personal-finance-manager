import 'package:flutter/material.dart';

class MonthlyExpense {
  final String month;
  final double amount;

  MonthlyExpense(this.month, this.amount);
}

class CategoryExpense {
  final String category;
  final double amount;
  final Color color;

  CategoryExpense(this.category, this.amount, this.color);
}

