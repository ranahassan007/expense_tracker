import 'package:flutter/foundation.dart';
import '../data/database_helper.dart';
import '../models/category.dart';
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

  Future<void> update(MoneyEntry entry) async {
    await _db.update(entry);
    await load();
  }

  Future<void> remove(MoneyEntry entry) async {
    // Remove from the screen first, then from the database.
    _entries = _entries.where((e) => e.id != entry.id).toList();
    notifyListeners();
    await _db.delete(entry.id!);
  }

  Future<void> deleteAll() async {
    await _db.deleteAll();
    _entries = [];
    notifyListeners();
  }

  bool _inMonth(MoneyEntry e, DateTime month) =>
      e.date.year == month.year && e.date.month == month.month;

  /// Entries that match all the given filters (null / empty = no filter).
  /// The search looks at the title, the note and the category name.
  List<MoneyEntry> filtered({
    DateTime? month,
    String query = '',
    String? categoryId,
  }) {
    final q = query.trim().toLowerCase();
    return _entries.where((e) {
      if (month != null && !_inMonth(e, month)) return false;
      if (categoryId != null && e.categoryId != categoryId) return false;
      if (q.isNotEmpty) {
        final categoryName = categoryById(e.categoryId).name;
        final text = '${e.title} ${e.note} $categoryName'.toLowerCase();
        if (!text.contains(q)) return false;
      }
      return true;
    }).toList();
  }
}
