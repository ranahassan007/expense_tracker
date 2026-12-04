import 'package:flutter/foundation.dart';
import '../data/database_helper.dart';
import '../models/money_entry.dart';

/// Holds the list of entries in memory. When it changes, every screen that
/// watches it rebuilds automatically.
class EntriesProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<MoneyEntry> _entries = [];
  bool _loading = true;

  List<MoneyEntry> get entries => _entries;
  bool get loading => _loading;

  Future<void> load() async {
    _entries = await _db.getAll();
    _loading = false;
    notifyListeners();
  }

  Future<void> add(MoneyEntry entry) async {
    await _db.insert(entry);
    await load();
  }

  Future<void> remove(MoneyEntry entry) async {
    // Remove from the screen first, then from the database.
    _entries = _entries.where((e) => e.id != entry.id).toList();
    notifyListeners();
    await _db.delete(entry.id!);
  }

  bool _inMonth(MoneyEntry e, DateTime month) =>
      e.date.year == month.year && e.date.month == month.month;

  List<MoneyEntry> forMonth(DateTime month) =>
      _entries.where((e) => _inMonth(e, month)).toList();

  double totalIncome(DateTime month) => forMonth(month)
      .where((e) => e.isIncome)
      .fold<double>(0, (sum, e) => sum + e.amount);

  double totalExpense(DateTime month) => forMonth(month)
      .where((e) => !e.isIncome)
      .fold<double>(0, (sum, e) => sum + e.amount);
}
