/// One income or expense. (Not called "Transaction" because the sqflite
/// package already has a class with that name.)
class MoneyEntry {
  final int? id;
  final String title;
  final double amount;
  final bool isIncome;
  final String categoryId;
  final DateTime date;
  final String note;

  const MoneyEntry({
    this.id,
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.categoryId,
    required this.date,
    this.note = '',
  });

  /// Converts the entry to a row for the database.
  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'amount': amount,
        'is_income': isIncome ? 1 : 0,
        'category_id': categoryId,
        'date': date.toIso8601String(),
        'note': note,
      };

  /// Builds an entry from a database row.
  factory MoneyEntry.fromMap(Map<String, Object?> map) => MoneyEntry(
        id: map['id'] as int?,
        title: map['title'] as String,
        amount: (map['amount'] as num).toDouble(),
        isIncome: (map['is_income'] as int) == 1,
        categoryId: map['category_id'] as String,
        date: DateTime.parse(map['date'] as String),
        note: (map['note'] as String?) ?? '',
      );
}

/// Handy totals for any list of entries: `entries.income`, `entries.expense`.
extension EntryTotals on List<MoneyEntry> {
  double get income =>
      where((e) => e.isIncome).fold<double>(0, (sum, e) => sum + e.amount);

  double get expense =>
      where((e) => !e.isIncome).fold<double>(0, (sum, e) => sum + e.amount);
}
