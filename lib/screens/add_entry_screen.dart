import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/money_entry.dart';
import '../providers/entries_provider.dart';
import '../utils/format.dart';

/// Adds a new entry, or edits [entry] when one is given.
class AddEntryScreen extends StatefulWidget {
  final MoneyEntry? entry;

  /// For a new entry: open on the Income tab instead of Expense.
  final bool startAsIncome;

  const AddEntryScreen({super.key, this.entry, this.startAsIncome = false});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _note = TextEditingController();

  bool _isIncome = false;
  late Category _category;
  late DateTime _date;
  String? _error;

  bool get _editing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    if (e != null) {
      _isIncome = e.isIncome;
      _category = categoryById(e.categoryId);
      _date = DateTime(e.date.year, e.date.month, e.date.day);
      _amount.text = _plainAmount(e.amount);
      _title.text = e.title;
      _note.text = e.note;
    } else {
      final now = DateTime.now();
      _date = DateTime(now.year, now.month, now.day);
      _isIncome = widget.startAsIncome;
      _category = categoriesFor(income: _isIncome).first;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  /// 12.0 -> "12", 12.5 -> "12.50"
  String _plainAmount(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Enter an amount greater than 0.');
      return;
    }
    final title = _title.text.trim().isEmpty ? _category.name : _title.text.trim();

    final entry = MoneyEntry(
      id: widget.entry?.id,
      title: title,
      amount: amount,
      isIncome: _isIncome,
      categoryId: _category.id,
      date: _date,
      note: _note.text.trim(),
    );

    final provider = context.read<EntriesProvider>();
    if (_editing) {
      await provider.update(entry);
    } else {
      await provider.add(entry);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final provider = context.read<EntriesProvider>();
    final entry = widget.entry!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this entry?'),
        content: Text('"${entry.title}" will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await provider.remove(entry);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final categories = categoriesFor(income: _isIncome);
    final kind = _isIncome ? 'income' : 'expense';

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Edit $kind' : 'Add $kind'),
        actions: [
          if (_editing)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.arrow_upward_rounded),
                  label: Text('Expense'),
                ),
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.arrow_downward_rounded),
                  label: Text('Income'),
                ),
              ],
              selected: {_isIncome},
              onSelectionChanged: (s) => setState(() {
                _isIncome = s.first;
                _category = categoriesFor(income: _isIncome).first;
              }),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _amount,
            autofocus: !_editing,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              labelText: 'Amount',
              prefixIcon: const Icon(Icons.payments_rounded),
              prefixText: currencyPrefix().isEmpty ? null : currencyPrefix(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Title (optional)',
              prefixIcon: Icon(Icons.edit_rounded),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Category',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in categories)
                ChoiceChip(
                  avatar: Icon(c.icon, size: 18, color: c.color),
                  label: Text(c.name),
                  showCheckmark: false,
                  selected: _category.id == c.id,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 22),
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_month_rounded),
            label: Text(formatDay(_date)),
            onPressed: _pickDate,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _note,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 22),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            icon: const Icon(Icons.check_rounded),
            label: Text(_editing ? 'Save changes' : 'Save'),
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
