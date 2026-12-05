import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/money_entry.dart';
import '../providers/entries_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/brand.dart';
import '../utils/format.dart';
import '../utils/navigation.dart';
import '../widgets/app_logo.dart';
import '../widgets/entry_tile.dart';
import '../widgets/summary_card.dart';
import 'add_entry_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _month;
  final TextEditingController _searchController = TextEditingController();
  bool _searching = false;
  String _query = '';
  String? _categoryId; // null = all categories

  bool get _hasQuery => _query.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _changeMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  void _toggleSearch() {
    setState(() {
      if (_searching) {
        _searching = false;
        _query = '';
        _searchController.clear();
      } else {
        _searching = true;
      }
    });
  }

  /// Asks before an entry is deleted by swiping. Cancel slides it back.
  Future<bool> _confirmDelete(MoneyEntry entry) async {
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
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  void _delete(MoneyEntry entry) {
    final provider = context.read<EntriesProvider>();
    provider.remove(entry);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${entry.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => provider.add(entry),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EntriesProvider>();
    // Watching the settings makes amounts refresh when the currency changes.
    context.watch<SettingsProvider>();

    // While searching, look at ALL months; otherwise only the chosen month.
    final entries = provider.filtered(
      month: _hasQuery ? null : _month,
      query: _query,
      categoryId: _categoryId,
    );
    final isFiltering = _hasQuery || _categoryId != null;
    final count = entries.length;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 16,
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Search title, note or category',
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(size: 38),
                  const SizedBox(width: 12),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        appName,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
        actions: [
          IconButton(
            onPressed: _toggleSearch,
            icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(const AddEntryScreen()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add'),
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
              children: [
                if (!_searching) const _Greeting(),
                SummaryCard(
                  income: entries.income,
                  expense: entries.expense,
                  periodLabel: _hasQuery
                      ? '$count ${count == 1 ? 'result' : 'results'} · all months'
                      : formatMonth(_month),
                  onPrevious: _hasQuery ? null : () => _changeMonth(-1),
                  onNext: _hasQuery ? null : () => _changeMonth(1),
                ),
                if (!_searching) ...[
                  const SizedBox(height: 16),
                  _QuickActions(
                    onExpense: () => _open(const AddEntryScreen()),
                    onIncome: () => _open(const AddEntryScreen(startAsIncome: true)),
                    onReports: () => tabNotifier.value = tabReports,
                  ),
                ],
                const SizedBox(height: 18),
                _CategoryFilter(
                  selected: _categoryId,
                  onSelected: (id) => setState(() => _categoryId = id),
                ),
                const SizedBox(height: 20),
                _SectionHeader(
                  title: 'Transactions',
                  trailing: '$count ${count == 1 ? 'entry' : 'entries'}',
                ),
                const SizedBox(height: 12),
                if (entries.isEmpty)
                  _EmptyState(isFiltering: isFiltering)
                else
                  ..._buildEntryList(entries),
              ],
            ),
    );
  }

  /// Entries grouped under a header for each day, with that day's total.
  List<Widget> _buildEntryList(List<MoneyEntry> entries) {
    final groups = <DateTime, List<MoneyEntry>>{};
    for (final entry in entries) {
      final day = DateTime(entry.date.year, entry.date.month, entry.date.day);
      groups.putIfAbsent(day, () => []).add(entry);
    }

    final widgets = <Widget>[];
    groups.forEach((day, items) {
      widgets.add(_DayHeader(day: day, net: items.income - items.expense));
      for (final entry in items) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Dismissible(
              key: ValueKey(entry.id),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) => _confirmDelete(entry),
              onDismissed: (_) => _delete(entry),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.delete_rounded,
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
              child: EntryTile(
                entry: entry,
                onTap: () => _open(AddEntryScreen(entry: entry)),
              ),
            ),
          ),
        );
      }
    });
    return widgets;
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? 'Good morning'
        : now.hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            formatDay(now),
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Three big buttons: add an expense, add income, open the reports.
class _QuickActions extends StatelessWidget {
  final VoidCallback onExpense;
  final VoidCallback onIncome;
  final VoidCallback onReports;
  const _QuickActions({
    required this.onExpense,
    required this.onIncome,
    required this.onReports,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.arrow_upward_rounded,
            label: 'Expense',
            color: expenseColor(context),
            onTap: onExpense,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickAction(
            icon: Icons.arrow_downward_rounded,
            label: 'Income',
            color: incomeColor(context),
            onTap: onIncome,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickAction(
            icon: Icons.pie_chart_rounded,
            label: 'Reports',
            color: Theme.of(context).colorScheme.primary,
            onTap: onReports,
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String trailing;
  const _SectionHeader({required this.title, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const Spacer(),
          Text(
            trailing,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Row of chips to show only one category. Tap the chosen one again to clear.
class _CategoryFilter extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onSelected;
  const _CategoryFilter({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All'),
              showCheckmark: false,
              selected: selected == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final c in allCategories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(c.icon, size: 18, color: c.color),
                label: Text(c.name),
                showCheckmark: false,
                selected: selected == c.id,
                onSelected: (_) => onSelected(selected == c.id ? null : c.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  final DateTime day;
  final double net; // income minus expenses of that day
  const _DayHeader({required this.day, required this.net});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final label = day == today
        ? 'Today'
        : day == yesterday
            ? 'Yesterday'
            : formatDay(day);

    final scheme = Theme.of(context).colorScheme;
    final netColor = net > 0
        ? incomeColor(context)
        : net < 0
            ? expenseColor(context)
            : scheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Text(
            '${net > 0 ? '+' : ''}${formatMoney(net)}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: netColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isFiltering;
  const _EmptyState({required this.isFiltering});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFiltering
                  ? Icons.search_off_rounded
                  : Icons.account_balance_wallet_rounded,
              size: 44,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            isFiltering
                ? 'No matching entries.'
                : 'No entries this month.\nTap Add to record one.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.4,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
