import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/entries_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    // The provider holds all entries and is available to every screen.
    ChangeNotifierProvider(
      create: (_) => EntriesProvider()..load(),
      child: const ExpenseTrackerApp(),
    ),
  );
}
