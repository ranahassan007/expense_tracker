import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/entries_provider.dart';
import 'providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Saved settings: if reading them fails the app still starts with defaults.
  try {
    await appSettings.load();
  } catch (e) {
    debugPrint('Could not load settings: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EntriesProvider()..load()),
        ChangeNotifierProvider.value(value: appSettings),
      ],
      child: const ExpenseTrackerApp(),
    ),
  );
}
