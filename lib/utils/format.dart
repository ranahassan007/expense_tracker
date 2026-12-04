import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Put your currency here, for example 'Rs ' or '\$ '. Leave empty for none.
const String currencySymbol = 'Rs ';

final NumberFormat _money = NumberFormat('#,##0.00');

/// 1234.5 -> 1,234.50   (negative numbers get a minus sign in front)
String formatMoney(double value) {
  final sign = value < 0 ? '-' : '';
  return '$sign$currencySymbol${_money.format(value.abs())}';
}

/// December 2026
String formatMonth(DateTime d) => DateFormat('MMMM yyyy').format(d);

/// Fri, 4 Dec 2026
String formatDay(DateTime d) => DateFormat('EEE, d MMM yyyy').format(d);

Color incomeColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF66BB6A)
        : const Color(0xFF2E7D32);

Color expenseColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFEF5350)
        : const Color(0xFFC62828);
