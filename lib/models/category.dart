import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isIncome;
  const Category(this.id, this.name, this.icon, this.color,
      {this.isIncome = false});
}

const List<Category> allCategories = [
  // Expenses
  Category('food', 'Food', Icons.restaurant_rounded, Color(0xFFEF6C00)),
  Category('transport', 'Transport', Icons.directions_bus_rounded, Color(0xFF1E88E5)),
  Category('shopping', 'Shopping', Icons.shopping_bag_rounded, Color(0xFF8E24AA)),
  Category('bills', 'Bills', Icons.receipt_long_rounded, Color(0xFFE53935)),
  Category('health', 'Health', Icons.favorite_rounded, Color(0xFFD81B60)),
  Category('fun', 'Entertainment', Icons.movie_rounded, Color(0xFF00897B)),
  Category('education', 'Education', Icons.school_rounded, Color(0xFF3949AB)),
  Category('other_expense', 'Other expense', Icons.category_rounded, Color(0xFF757575)),
  // Income
  Category('salary', 'Salary', Icons.payments_rounded, Color(0xFF2E7D32), isIncome: true),
  Category('business', 'Business', Icons.storefront_rounded, Color(0xFF00838F), isIncome: true),
  Category('gift', 'Gift', Icons.card_giftcard_rounded, Color(0xFFF9A825), isIncome: true),
  Category('other_income', 'Other income', Icons.savings_rounded, Color(0xFF558B2F), isIncome: true),
];

Category categoryById(String id) => allCategories.firstWhere(
      (c) => c.id == id,
      orElse: () => allCategories.first,
    );

List<Category> categoriesFor({required bool income}) =>
    allCategories.where((c) => c.isIncome == income).toList();
