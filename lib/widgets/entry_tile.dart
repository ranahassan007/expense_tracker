import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/money_entry.dart';
import '../utils/format.dart';

/// One row in the list: category icon, title and amount. Tap to edit.
class EntryTile extends StatelessWidget {
  final MoneyEntry entry;
  final VoidCallback? onTap;
  const EntryTile({super.key, required this.entry, this.onTap});

  @override
  Widget build(BuildContext context) {
    final category = categoryById(entry.categoryId);
    final amountColor =
        entry.isIncome ? incomeColor(context) : expenseColor(context);

    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: category.color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(category.icon, color: category.color),
        ),
        title: Text(
          entry.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          entry.note.isEmpty ? category.name : '${category.name} • ${entry.note}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          '${entry.isIncome ? '+' : '-'}${formatMoney(entry.amount)}',
          style: TextStyle(
            color: amountColor,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
