import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/navigation.dart';
import 'about_screen.dart';
import 'home_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';

/// Holds the bottom navigation bar. Each tab has its own Navigator, so pages
/// opened from a tab (Add, Edit, ...) show inside it and the bottom bar stays
/// visible on every page.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = tabNotifier.value;

  final List<GlobalKey<NavigatorState>> _navKeys =
      List.generate(4, (_) => GlobalKey<NavigatorState>());

  @override
  void initState() {
    super.initState();
    tabNotifier.addListener(_syncTab);
  }

  @override
  void dispose() {
    tabNotifier.removeListener(_syncTab);
    super.dispose();
  }

  /// Another screen asked for a different tab.
  void _syncTab() {
    if (tabNotifier.value != _index) {
      setState(() => _index = tabNotifier.value);
    }
  }

  Widget _tab(int i, Widget root) {
    return Navigator(
      key: _navKeys[i],
      onGenerateRoute: (settings) => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => root,
      ),
    );
  }

  /// Back button: close the open page first, then go to Home, then exit.
  void _handleBack(bool didPop, Object? result) {
    if (didPop) return;
    final nav = _navKeys[_index].currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
    } else if (_index != tabHome) {
      tabNotifier.value = tabHome;
    } else {
      SystemNavigator.pop();
    }
  }

  void _onTabSelected(int i) {
    if (i == _index) {
      // Tapping the current tab again goes back to its first page.
      _navKeys[i].currentState?.popUntil((route) => route.isFirst);
    }
    tabNotifier.value = i;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _handleBack,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            _tab(tabHome, const HomeScreen()),
            _tab(tabReports, ReportsScreen(initialMonth: DateTime.now())),
            _tab(tabSettings, const SettingsScreen()),
            _tab(tabAbout, const AboutScreen()),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _onTabSelected,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.pie_chart_outline_rounded),
              selectedIcon: Icon(Icons.pie_chart_rounded),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
            NavigationDestination(
              icon: Icon(Icons.info_outline_rounded),
              selectedIcon: Icon(Icons.info_rounded),
              label: 'About',
            ),
          ],
        ),
      ),
    );
  }
}
