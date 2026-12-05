import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/entries_provider.dart';
import '../providers/settings_provider.dart';
import '../services/export_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const List<String> _currencies = [
    '', r'$', '€', '£', '¥', '₹', 'Rs', 'PKR', 'SAR', 'AED',
  ];
  static const String _customChoice = '__custom__';

  bool _exporting = false;

  Future<void> _pickCurrency() async {
    final settings = context.read<SettingsProvider>();
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Currency',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in _currencies)
                    ChoiceChip(
                      label: Text(c.isEmpty ? 'None' : c),
                      showCheckmark: false,
                      selected: settings.currency == c,
                      onSelected: (_) => Navigator.pop(ctx, c),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Custom'),
                    onPressed: () => Navigator.pop(ctx, _customChoice),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (choice == null) return;
    if (choice == _customChoice) {
      if (!mounted) return;
      final custom = await showDialog<String>(
        context: context,
        builder: (_) => const _CustomCurrencyDialog(),
      );
      if (custom != null) await settings.setCurrency(custom);
    } else {
      await settings.setCurrency(choice);
    }
  }

  Future<void> _export() async {
    final entries = context.read<EntriesProvider>().entries;
    final messenger = ScaffoldMessenger.of(context);
    if (entries.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Nothing to export yet.')),
      );
      return;
    }
    setState(() => _exporting = true);
    try {
      await exportCsv(entries);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Export failed: $e')));
    }
    if (mounted) setState(() => _exporting = false);
  }

  Future<void> _deleteAll() async {
    final provider = context.read<EntriesProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final count = provider.entries.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all data?'),
        content: Text(
          count == 0
              ? 'There is nothing to delete.'
              : 'This permanently deletes all $count entries. '
                  'It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          if (count > 0)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
                foregroundColor: Theme.of(ctx).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete everything'),
            ),
        ],
      ),
    );
    if (confirmed != true) return;
    await provider.deleteAll();
    messenger.showSnackBar(const SnackBar(content: Text('All data deleted.')));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          // ---- Appearance ----
          const _SectionTitle('Appearance'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_rounded),
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_rounded),
                      label: Text('Dark'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.phone_android_rounded),
                      label: Text('System'),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (s) => settings.setThemeMode(s.first),
                ),
              ),
            ),
          ),

          // ---- Currency ----
          const _SectionTitle('Currency'),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: const _IconBox(Icons.attach_money_rounded),
              title: const Text(
                'Currency symbol',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                settings.currency.isEmpty ? 'None' : settings.currency,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _pickCurrency,
            ),
          ),

          // ---- Data ----
          const _SectionTitle('Data'),
          Card(
            child: Column(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: const _IconBox(Icons.file_download_rounded),
                  title: const Text(
                    'Export to CSV',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Open in Excel or Google Sheets'),
                  trailing: _exporting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Icon(Icons.ios_share_rounded),
                  onTap: _exporting ? null : _export,
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: _IconBox(
                    Icons.delete_forever_rounded,
                    background: scheme.errorContainer,
                    foreground: scheme.onErrorContainer,
                  ),
                  title: Text(
                    'Delete all data',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: scheme.error,
                    ),
                  ),
                  subtitle: const Text('Removes every entry from this phone'),
                  onTap: _deleteAll,
                ),
              ],
            ),
          ),

          // ---- About ----
          const _SectionTitle('About'),
          const Card(
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: _IconBox(Icons.account_balance_wallet_rounded),
              title: Text(
                'Expense Tracker',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('Version 1.0.0'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  final IconData icon;
  final Color? background;
  final Color? foreground;
  const _IconBox(this.icon, {this.background, this.foreground});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: background ?? scheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: foreground ?? scheme.onPrimaryContainer),
    );
  }
}

/// Small dialog to type your own currency symbol or code.
class _CustomCurrencyDialog extends StatefulWidget {
  const _CustomCurrencyDialog();

  @override
  State<_CustomCurrencyDialog> createState() => _CustomCurrencyDialogState();
}

class _CustomCurrencyDialogState extends State<_CustomCurrencyDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Custom currency'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 5,
        decoration: const InputDecoration(
          labelText: 'Symbol or code',
          hintText: 'For example: USD',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
