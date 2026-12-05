<p align="center">
  <img src="assets/images/logo.png" alt="Expense Tracker logo" width="110">
</p>

<h1 align="center">Expense Tracker</h1>

<p align="center">
  A simple, modern Flutter app to record your income and spending, see where your money goes, and keep a clear picture of your balance month by month.
  <br>
  Everything is stored on your phone, so it works offline.
</p>

---

## Features

- **Add income and expenses** with an amount, category, date and optional title and note.
- **Monthly balance card** with total balance, income and expenses, and arrows to move between months.
- **Quick actions** to add an expense, add income or open the reports.
- **Transactions grouped by day**, with each day's total on the right.
- **Edit** any entry, or **swipe to delete** it with a confirmation prompt and an Undo option.
- **Search** across all months by title, note or category, and **filter** by category.
- **Reports** with a donut chart of spending by category, a ranked category list, daily average spending, your biggest expense and a bar chart of the last 6 months.
- **Settings:** light, dark or system theme, your own currency, **export to CSV** (opens in Excel or Google Sheets) and delete all data.
- **About page** with a description, how to use the app and developer contact.
- **Bottom navigation bar** on every page: Home, Reports, Settings and About.
- **Custom logo, app icon and splash screen.**

## Screenshots

_Add screenshots here: create a `screenshots` folder, put your images in it, and replace this line with a table like the one below._

<!--
| Home | Reports | Settings |
|:---:|:---:|:---:|
| ![Home](screenshots/home.png) | ![Reports](screenshots/reports.png) | ![Settings](screenshots/settings.png) |
-->

## Built with

| Package | Used for |
|---|---|
| [Flutter](https://flutter.dev) | The app and its Material 3 design |
| `provider` | State management |
| `sqflite` + `path` | Local SQLite database |
| `fl_chart` | Donut and bar charts |
| `shared_preferences` | Saving theme and currency |
| `intl` | Dates and number formatting |
| `share_plus` + `path_provider` + `cross_file` | CSV export and sharing |
| `flutter_launcher_icons` + `flutter_native_splash` | App icon and splash screen |

## Run it

You need Flutter installed (see [flutter.dev/install](https://flutter.dev/install)).

```
git clone https://github.com/ranahassan007/expense_tracker.git
cd expense_tracker
flutter pub get
flutter run
```

To build an APK:

```
flutter build apk --release
```

## Project structure

```
lib/
├── main.dart                  # app start, providers
├── app.dart                   # theme and app setup
├── data/
│   └── database_helper.dart   # all SQL lives here
├── models/
│   ├── category.dart          # income and expense categories
│   └── money_entry.dart       # one income or expense
├── providers/
│   ├── entries_provider.dart  # the list of entries, search and filters
│   └── settings_provider.dart # theme and currency
├── screens/
│   ├── main_screen.dart       # bottom navigation bar
│   ├── home_screen.dart
│   ├── add_entry_screen.dart  # add and edit
│   ├── reports_screen.dart
│   ├── settings_screen.dart
│   └── about_screen.dart
├── services/
│   └── export_service.dart    # CSV export
├── utils/                     # formatting, brand constants, tab switching
└── widgets/                   # logo, balance card, entry tile, month selector
```

## What I practised

- Structuring a Flutter app into models, data, providers, screens and widgets.
- State management with `provider`.
- Storing data in a local SQLite database.
- Building charts from my own data.
- Saving settings, exporting files and sharing them.
- Nested navigation with a persistent bottom bar.
- Dark mode, custom icon and splash screen.

## Developer

Developed by **RHproductions**. GitHub: [@ranahassan007](https://github.com/ranahassan007)
