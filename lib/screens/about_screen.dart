import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/brand.dart';
import '../widgets/app_logo.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const List<String> _features = [
    'Income & expenses',
    'Categories',
    'Search & filters',
    'Reports & charts',
    'Light & dark theme',
    'Your own currency',
    'CSV export',
    'Works offline',
  ];

  static const List<(IconData, String, String)> _steps = [
    (
      Icons.add_circle_rounded,
      'Add an entry',
      'Tap Add, or Expense / Income under the balance card. Enter the amount, '
          'choose a category and a date, then tap Save. The title and note are optional.',
    ),
    (
      Icons.calendar_month_rounded,
      'Browse months',
      'Use the arrows on the balance card to move between months. Entries are '
          'grouped by day, with each day\'s total on the right.',
    ),
    (
      Icons.swipe_rounded,
      'Edit or delete',
      'Tap an entry to change it. Swipe it to the left to delete it, and tap '
          'Undo if it was a mistake.',
    ),
    (
      Icons.search_rounded,
      'Search and filter',
      'Tap the magnifier to search all months by title, note or category. Use '
          'the category chips to see just one category.',
    ),
    (
      Icons.pie_chart_rounded,
      'Reports',
      'Tap Reports for spending by category, your daily average, your biggest '
          'expense and a chart of the last 6 months.',
    ),
    (
      Icons.settings_rounded,
      'Settings',
      'Choose a Light, Dark or System theme, set your currency, export your '
          'entries to a CSV file, or delete all data.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // ---- Header ----
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                colors: heroColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: heroColors.first.withValues(alpha: 0.30),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                const AppLogo(size: 84, ring: true),
                const SizedBox(height: 16),
                const Text(
                  appName,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Version $appVersion',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                ),
                const SizedBox(height: 10),
                Text(
                  'Know where your money goes.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white.withValues(alpha: 0.95),
                  ),
                ),
              ],
            ),
          ),

          // ---- About this app ----
          const _SectionTitle('About this app'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Expense Tracker helps you record your daily income and '
                    'spending in seconds, see where your money goes, and keep a '
                    'clear picture of your balance month by month. Everything is '
                    'stored on your phone, so it works without internet and your '
                    'data stays with you.',
                    style: TextStyle(fontSize: 15, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final feature in _features)
                        Chip(
                          label: Text(feature),
                          visualDensity: VisualDensity.compact,
                          backgroundColor: scheme.primaryContainer,
                          side: BorderSide.none,
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ---- How to use ----
          const _SectionTitle('How to use'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
              child: Column(
                children: [
                  for (final step in _steps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _IconBox(step.$1),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step.$2,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  step.$3,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.45,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ---- Developer ----
          const _SectionTitle('About the developer'),
          const Card(
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: _IconBox(Icons.code_rounded),
              title: Text(
                'Developed by',
                style: TextStyle(fontSize: 13),
              ),
              subtitle: Text(
                developerName,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ),

          // ---- Contact ----
          const _SectionTitle('Contact'),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: _IconBox(
                Icons.email_rounded,
                background: scheme.secondaryContainer,
                foreground: scheme.onSecondaryContainer,
              ),
              title: const Text('Email', style: TextStyle(fontSize: 13)),
              subtitle: const Text(
                developerEmail,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              trailing: const Icon(Icons.copy_rounded, size: 20),
              onTap: () {
                Clipboard.setData(const ClipboardData(text: developerEmail));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Email copied')),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text('© $developerName', style: TextStyle(fontSize: 13)),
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
