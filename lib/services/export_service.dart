import 'dart:io';
import 'package:cross_file/cross_file.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/category.dart';
import '../models/money_entry.dart';

/// Wraps a value in quotes when it contains a comma, quote or line break.
String _cell(String value) {
  final needsQuotes = value.contains(',') ||
      value.contains('"') ||
      value.contains('\n') ||
      value.contains('\r');
  return needsQuotes ? '"${value.replaceAll('"', '""')}"' : value;
}

/// Builds the CSV text (oldest entry first) that Excel / Sheets can open.
String buildCsv(List<MoneyEntry> entries) {
  final day = DateFormat('yyyy-MM-dd');
  final sorted = [...entries]..sort((a, b) => a.date.compareTo(b.date));

  final rows = <String>['Date,Type,Category,Title,Amount,Note'];
  for (final e in sorted) {
    rows.add([
      day.format(e.date),
      e.isIncome ? 'Income' : 'Expense',
      categoryById(e.categoryId).name,
      e.title,
      e.amount.toStringAsFixed(2),
      e.note,
    ].map(_cell).join(','));
  }
  return rows.join('\n');
}

/// Saves the CSV in a temporary file and opens the phone's share menu.
Future<void> exportCsv(List<MoneyEntry> entries) async {
  final folder = await getTemporaryDirectory();
  final stamp = DateFormat('yyyy-MM-dd').format(DateTime.now());
  final file = File('${folder.path}/expenses_$stamp.csv');
  // The leading \uFEFF lets Excel read special characters correctly.
  await file.writeAsString('\uFEFF${buildCsv(entries)}');

  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'text/csv')],
      subject: 'Expense Tracker export',
    ),
  );
}
