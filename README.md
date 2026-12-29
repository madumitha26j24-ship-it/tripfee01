# Tripfee – Office Visit Cost Planner

An offline-first Flutter application for planning office visits, estimating travel expenses, comparing transport modes, tracking reimbursement claims, and exporting reports.

## Features

- **Overview Dashboard**: Live total spend vs budget progress, monthly budget cap alert, upcoming visits, category spend breakdown, and quick-access chips.
- **Office Visits & Expense Tracking**: Full CRUD for single-day and multi-day visits, 4-state status lifecycle (`Planned`, `In Progress`, `Completed`, `Cancelled`), tags, sorting, search/filtering, visit duplication, and itemized expenses with reimbursement status, receipt references, and paid-by metadata.
- **Saved Offices Directory**: Store frequent branches and client sites with default distance, transport mode, contact details, notes, and favorites for one-tap visit pre-filling.
- **Trip Cost Calculator**: Round-trip distance, rate/km, meals, lodging, parking/tolls, misc buffer, tax/GST %, multi-traveler split, built-in and custom trip templates, and direct save-as-visit flow.
- **Travel Mode Comparison**: Side-by-side Bus, Train, Car, Cab, and Flight estimate comparison with cheapest badge and cost deltas.
- **Cost Analytics**: Average cost per visit, total distance, monthly spend vs budget trends, transport mode breakdown, and top cities by spend.
- **Reimbursement Claims Tracker**: Cross-visit expense claim summary (`Pending`, `Submitted`, `Reimbursed`, `Non-reimbursable`) with filtering and bulk updates.
- **Export, Backup & Settings**: Plain-text claim summary report, CSV export, schema-versioned JSON backup & restore, currency selector, distance unit toggle (`km`/`mi`), theme mode (`System`/`Light`/`Dark`), employee profile metadata, and one-tap sample data loader.

## Running & Building

All Flutter commands run from `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter build apk --release
```

## Architecture

- `lib/core/` — Theme (`app_theme.dart`), formatters (`formatters.dart`), estimator (`cost_estimator.dart`), exporter (`report_exporter.dart`).
- `lib/models/` — `OfficeVisit`, `VisitExpense`, `OfficeLocation`, `TripTemplate`, `AppSettings`.
- `lib/data/` — `VisitStorage` (`SharedPreferencesVisitStorage` & `InMemoryVisitStorage`) and `SampleData`.
- `lib/state/` — `TripfeeController` (`ChangeNotifier`).
- `lib/widgets/` — Shared `BudgetProgressBar` and `EmptyStateCard`.
- `lib/screens/` — `HomeShell`, `OverviewScreen`, `VisitsScreen`, `VisitFormScreen`, `VisitDetailScreen`, `OfficesScreen`, `ClaimsScreen`, `CalculatorScreen`, `ModeComparisonScreen`, `AnalyticsScreen`, `SettingsScreen`.

## Repository

`https://github.com/madumitha26j24-ship-it/tripfee01.git`
