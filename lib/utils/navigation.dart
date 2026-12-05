import 'package:flutter/foundation.dart';

/// Positions of the tabs in the bottom bar.
const int tabHome = 0;
const int tabReports = 1;
const int tabSettings = 2;
const int tabAbout = 3;

/// The selected tab. Any screen can change it, for example
/// `tabNotifier.value = tabReports;` to jump to the Reports tab.
final ValueNotifier<int> tabNotifier = ValueNotifier<int>(tabHome);
