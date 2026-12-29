# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [05415a2] - 2026-12-29 15:11:00 IST

- **Prompt**: Phase 4 · Prompt 20/20 — Release v1.1.0+2 Polish, Cleanup & APK Build
- **Progression**: `21117ad` --> `3bd1eff` --> `05415a2`
- **Old Commit Hash**: `21117ad` (changelog commit: `3bd1eff`)
- **New Commit Hash**: `05415a2`
- **Commit Message**: `chore(release): bump version to 1.1.0+2 and fix unused test import`

### Progression Summary
- Bumped package version from `1.0.0+1` to `1.1.0+2` in `Source-Code/pubspec.yaml` and updated the About version label in `SettingsScreen`.
- Removed unused `material_ui` import from `test/home_shell_test.dart` so `flutter analyze` reports zero issues.
- Updated `apk/README.md` with release build output notes for `tripfee-1.1.0.apk`.

---

## [21117ad] - 2026-12-29 15:08:00 IST

- **Prompt**: Phase 4 · Prompt 19/20 — End-to-End Integration Test & Documentation
- **Progression**: `e61bb1a` --> `2d4db8d` --> `21117ad`
- **Old Commit Hash**: `e61bb1a` (changelog commit: `2d4db8d`)
- **New Commit Hash**: `21117ad`
- **Commit Message**: `test(integration): add HomeShell end-to-end test and update README`

### Progression Summary
- Rewrote `README.md` with complete Tripfee feature overview, architecture guide, and run/build commands.
- Added integration test in `test/home_shell_test.dart` covering AppBar sample data loading, idempotency, Cost Analytics navigation, and Reimbursement Claims navigation.

---

## [e61bb1a] - 2026-12-29 15:05:00 IST

- **Prompt**: Phase 4 · Prompt 18/20 — Sample Data Loader & AppBar Tools Menu
- **Progression**: `fe6b0cb` --> `3dff47f` --> `e61bb1a`
- **Old Commit Hash**: `fe6b0cb` (changelog commit: `3dff47f`)
- **New Commit Hash**: `e61bb1a`
- **Commit Message**: `feat(shell): add sample demo data loader and app bar tools menu`

### Progression Summary
- Created `SampleData` (`lib/data/sample_data.dart`) providing realistic offices, multi-day visits, and itemized expenses with reimbursement states.
- Added idempotent `loadSampleData()` to `TripfeeController`.
- Added an AppBar tools menu on `HomeShell` linking directly to `Cost Analytics`, `Reimbursement Claims`, `Saved Offices`, and `Load Sample Data`.
- Updated `test/settings_test.dart` scrolling assertions for the expanded settings form.

---

## [fe6b0cb] - 2026-12-29 15:02:00 IST

- **Prompt**: Phase 4 · Prompt 17/20 — Enhanced Settings Screen (Units, Profile & Backup)
- **Progression**: `b2a7f0f` --> `f54f7c0` --> `fe6b0cb`
- **Old Commit Hash**: `b2a7f0f` (changelog commit: `f54f7c0`)
- **New Commit Hash**: `fe6b0cb`
- **Commit Message**: `feat(settings): add unit/profile preferences and CSV/JSON backup controls`

### Progression Summary
- Added Distance Unit (`km`/`mi`) segmented toggle and "Default to Round Trip" switch in `SettingsScreen` (`lib/screens/settings_screen.dart`).
- Added default parking rate, tax/GST %, monthly budget limit, employee name, and department fields.
- Added "Copy CSV Export", "Copy JSON Backup", and "Restore from JSON Backup" dialog (`_RestoreBackupDialog`).

---

## [b2a7f0f] - 2026-12-29 14:59:00 IST

- **Prompt**: Phase 4 · Prompt 16/20 — CSV Export & JSON Backup/Restore Engine
- **Progression**: `f3df91d` --> `2b24de4` --> `b2a7f0f`
- **Old Commit Hash**: `f3df91d` (changelog commit: `2b24de4`)
- **New Commit Hash**: `b2a7f0f`
- **Commit Message**: `feat(export): add CSV exporter, JSON backup/restore, and claim summary metadata`

### Progression Summary
- Created `ReportExporter` and `TripfeeBackupData` (`lib/core/report_exporter.dart`) with properly escaped CSV generation and schema-versioned JSON backup/restore.
- Wired `buildCsvReport`, `buildJsonBackup`, and `restoreFromJsonBackup` into `TripfeeController`.
- Enhanced `buildSummaryReport` with employee name, department, in-progress count, and reimbursement claim totals.
- Added unit tests in `test/export_backup_test.dart`.

---

## [f3df91d] - 2026-12-29 14:56:00 IST

- **Prompt**: Phase 3 · Prompt 15/20 — Enhanced Overview Dashboard
- **Progression**: `69e7872` --> `6e33e3e` --> `f3df91d`
- **Old Commit Hash**: `69e7872` (changelog commit: `6e33e3e`)
- **New Commit Hash**: `f3df91d`
- **Commit Message**: `feat(overview): add quick links, monthly budget cap, and upcoming visits`

### Progression Summary
- Added quick-navigation chips (`Analytics`, `Claims`, `Offices`) to `OverviewScreen` (`lib/screens/overview_screen.dart`).
- Added a Monthly Budget Cap card showing current month spend against `AppSettings.monthlyBudgetLimit` via `BudgetProgressBar`.
- Added an Upcoming Visits section linking directly to `VisitDetailScreen`.

---

## [69e7872] - 2026-12-29 14:53:00 IST

- **Prompt**: Phase 3 · Prompt 14/20 — Cost Analytics Screen
- **Progression**: `821b92e` --> `1d77193` --> `69e7872`
- **Old Commit Hash**: `821b92e` (changelog commit: `1d77193`)
- **New Commit Hash**: `69e7872`
- **Commit Message**: `feat(analytics): add cost analytics screen with monthly, mode, and city stats`

### Progression Summary
- Created `AnalyticsScreen` (`lib/screens/analytics_screen.dart`) showing average cost per visit, total distance, monthly spend vs budget bars (last 6 active months), transport mode breakdown, and top cities by spend.
- Added direct link card to `ClaimsScreen` summarizing pending and submitted reimbursements.
- Added widget test in `test/analytics_screen_test.dart`.

---

## [821b92e] - 2026-12-29 14:50:00 IST

- **Prompt**: Phase 3 · Prompt 13/20 — Travel Mode Comparison Screen
- **Progression**: `c8ab303` --> `bdcffce` --> `821b92e`
- **Old Commit Hash**: `c8ab303` (changelog commit: `bdcffce`)
- **New Commit Hash**: `821b92e`
- **Commit Message**: `feat(calculator): add travel mode comparison screen and apply action`

### Progression Summary
- Created `ModeComparisonScreen` (`lib/screens/mode_comparison_screen.dart`) showing side-by-side Bus, Train, Car, Cab, and Flight trip cost estimates with proportional bars, cheapest badge, and cost delta.
- Added a "Compare" button on `CalculatorScreen` to launch the comparison screen and apply the chosen travel mode rate back to the calculator.
- Added widget test in `test/mode_comparison_test.dart`.

---

## [c8ab303] - 2026-12-29 14:47:00 IST

- **Prompt**: Phase 3 · Prompt 12/20 — Trip Templates, Tax & Traveler Split in Calculator
- **Progression**: `c6bf639` --> `bc63a40` --> `c8ab303`
- **Old Commit Hash**: `c6bf639` (changelog commit: `bc63a40`)
- **New Commit Hash**: `c8ab303`
- **Commit Message**: `feat(calculator): add trip templates, tax, and traveler split controls`

### Progression Summary
- Added horizontal Trip Templates chip bar to `CalculatorScreen` (`lib/screens/calculator_screen.dart`) supporting built-in presets, custom preset saving via `_SaveTemplateDialog`, and deletion of custom presets.
- Added `Tax / GST (%)` and `Travelers` inputs, live per-person summary text, and conditional tax row in the breakdown card.
- Pre-populated calculator defaults from `AppSettings.defaultParkingRate`, `defaultTaxRatePercent`, and `autoRoundTrip`.
- Added widget test in `test/calculator_test.dart`.

---

## [c6bf639] - 2026-12-29 14:44:00 IST

- **Prompt**: Phase 3 · Prompt 11/20 — Cost Estimator Tax, Traveler Split & Mode Comparison
- **Progression**: `814f893` --> `ccfffb6` --> `c6bf639`
- **Old Commit Hash**: `814f893` (changelog commit: `ccfffb6`)
- **New Commit Hash**: `c6bf639`
- **Commit Message**: `feat(calculator): add tax, traveler split, and mode comparison logic`

### Progression Summary
- Extended `TripCostEstimate` and `CostEstimator` (`lib/core/cost_estimator.dart`) with `taxRatePercent`, `taxAmount`, `subtotal`, `travelers`, and `costPerTraveler`.
- Added `ModeComparisonOption` and `CostEstimator.compareModes()` returning sorted Bus/Train/Car/Cab/Flight estimates with cheapest-option detection.
- Updated `toNotesSummary` to include tax and per-traveler breakdowns when applicable.
- Added unit tests in `test/calculator_test.dart`.

---

## [814f893] - 2026-12-29 14:41:00 IST

- **Prompt**: Phase 2 · Prompt 10/20 — Reimbursement Claims Tracker & Shared UI Widgets
- **Progression**: `dfefd23` --> `aed087d` --> `814f893`
- **Old Commit Hash**: `dfefd23` (changelog commit: `aed087d`)
- **New Commit Hash**: `814f893`
- **Commit Message**: `feat(claims): add reimbursement claims tracker screen and shared widgets`

### Progression Summary
- Created shared `BudgetProgressBar` and `EmptyStateCard` widgets (`lib/widgets/tripfee_widgets.dart`) with near-budget and over-budget color thresholds.
- Created `ClaimsScreen` (`lib/screens/claims_screen.dart`) aggregating all expenses across visits with status summary banner, claim filter chips, filtered totals, and drill-down navigation.
- Added widget test in `test/claims_screen_test.dart`.

---

## [dfefd23] - 2026-12-29 14:38:00 IST

- **Prompt**: Phase 2 · Prompt 9/20 — Reimbursement Claims, Receipt Refs & Visit Duplication
- **Progression**: `b024ae7` --> `6e3a1d8` --> `dfefd23`
- **Old Commit Hash**: `b024ae7` (changelog commit: `6e3a1d8`)
- **New Commit Hash**: `dfefd23`
- **Commit Message**: `feat(expenses): add reimbursement claims, receipt refs, and visit duplication`

### Progression Summary
- Extended `VisitDetailScreen` (`lib/screens/visit_detail_screen.dart`) with 4-state visit status menu, tag chips, multi-day date range, and a "Duplicate visit" action.
- Added reimbursement claim summary badges, bulk claim update menu (`Pending`, `Submitted`, `Reimbursed`), tap-to-cycle claim status chips, and `paidBy` / `receiptRef` fields in `_ExpenseFormSheet`.
- Fixed `ensureVisible` before tapping "Create Visit" in `test/widget_test.dart`.
- Added widget test in `test/visit_detail_test.dart`.

---

## [b024ae7] - 2026-12-29 14:35:00 IST

- **Prompt**: Phase 2 · Prompt 8/20 — Enhanced Visits Screen (Sort, Tag Filters & Multi-Day Badges)
- **Progression**: `04601f2` --> `a4b3d17` --> `b024ae7`
- **Old Commit Hash**: `04601f2` (changelog commit: `a4b3d17`)
- **New Commit Hash**: `b024ae7`
- **Commit Message**: `feat(visits): add sorting, status/tag filters, and multi-day badges`

### Progression Summary
- Added sort menu (`Newest`, `Oldest`, `Highest Spend`, `Highest Budget`), 4-state status filters (`Planned`, `In Progress`, `Completed`, `Cancelled`), and dynamic `#tag` filter chips to `VisitsScreen`.
- Added multi-day date range and duration badge plus tag pills on visit cards, with distinct styling for cancelled status.
- Fixed `scrollUntilVisible` target in `test/visit_form_test.dart` and `test/widget_test.dart` to use the outer `ListView` scrollable.

---

## [04601f2] - 2026-12-29 14:32:00 IST

- **Prompt**: Phase 2 · Prompt 7/20 — Enhanced Visit Form (Saved Office Picker, Return Date & Tags)
- **Progression**: `19e85b9` --> `4587677` --> `04601f2`
- **Old Commit Hash**: `19e85b9` (changelog commit: `4587677`)
- **New Commit Hash**: `04601f2`
- **Commit Message**: `feat(visits): add office preset picker, return date, status, and tags to form`

### Progression Summary
- Added a "Quick-fill from saved office" dropdown in `VisitFormScreen` (`lib/screens/visit_form_screen.dart`) when creating a visit with saved offices available.
- Added return date picker with clear action and live trip duration indicator for multi-day visits.
- Replaced binary status toggle with 4-state `ChoiceChip` selector (`Planned`, `In Progress`, `Completed`, `Cancelled`) and added preset visit tag `FilterChip` selectors.
- Added widget test in `test/visit_form_test.dart`.

---

## [19e85b9] - 2026-12-29 14:30:00 IST

- **Prompt**: Phase 2 · Prompt 6/20 — Saved Offices Directory Screen & Form
- **Progression**: `b479369` --> `595a2f8` --> `19e85b9`
- **Old Commit Hash**: `b479369` (changelog commit: `595a2f8`)
- **New Commit Hash**: `19e85b9`
- **Commit Message**: `feat(offices): add saved offices directory screen and visit pre-fill`

### Progression Summary
- Created `OfficesScreen` (`lib/screens/offices_screen.dart`) with search, favorite star toggle, add/edit bottom sheet, delete confirmation, and quick "Plan Visit" action.
- Extended `VisitFormScreen` with optional `initialOffice` parameter to pre-fill office name, city, default distance, transport mode, and notes.
- Added a "Saved Offices" shortcut button beside the search bar on `VisitsScreen`.
- Added widget test in `test/offices_screen_test.dart`.

---

## [b479369] - 2026-12-29 14:27:00 IST

- **Prompt**: Phase 1 · Prompt 5/20 — Cost Preset Templates Model & Storage
- **Progression**: `2f1ab60` --> `a75f09f` --> `b479369`
- **Old Commit Hash**: `2f1ab60` (changelog commit: `a75f09f`)
- **New Commit Hash**: `b479369`
- **Commit Message**: `feat(templates): add trip templates, storage, and monthly aggregates`

### Progression Summary
- Created `TripTemplate` model (`lib/models/trip_template.dart`) with 4 built-in presets (`Local Day Visit`, `Regional Drive`, `Overnight Audit`, `3-Day Client Onsite`).
- Extended `VisitStorage` (`SharedPreferencesVisitStorage` and `InMemoryVisitStorage`) to persist and clear custom templates.
- Added template CRUD, `monthlySpendFor`, `monthlyBudgetFor`, reimbursement totals, and `bulkUpdateReimbursementStatus` to `TripfeeController`.
- Added unit tests in `test/trip_template_test.dart`.

---

## [2f1ab60] - 2026-12-29 14:24:00 IST

- **Prompt**: Phase 1 · Prompt 4/20 — Enhanced AppSettings & Formatters
- **Progression**: `187fa20` --> `b9e6eef` --> `2f1ab60`
- **Old Commit Hash**: `187fa20` (changelog commit: `b9e6eef`)
- **New Commit Hash**: `2f1ab60`
- **Commit Message**: `feat(settings): extend app settings and formatter utilities`

### Progression Summary
- Added `DistanceUnit` (`km`, `mi`) and extended `AppSettings` with `defaultParkingRate`, `monthlyBudgetLimit`, `defaultTaxRatePercent`, `autoRoundTrip`, `distanceUnit`, `employeeName`, and `department` fields with backward-compatible JSON serialization.
- Added `distance` unit conversion, `compactDateRange`, `percent`, and `csvEscape` helpers to `Formatters`.
- Fixed stale snapshot assertion in `test/office_location_test.dart` after toggling favorite state.
- Added unit tests in `test/settings_model_test.dart`.

---

## [187fa20] - 2026-12-29 14:21:00 IST

- **Prompt**: Phase 1 · Prompt 3/20 — Saved Offices & Locations Directory Model
- **Progression**: `47093fe` --> `0ccf57b` --> `187fa20`
- **Old Commit Hash**: `47093fe` (changelog commit: `0ccf57b`)
- **New Commit Hash**: `187fa20`
- **Commit Message**: `feat(offices): add saved office directory model, storage, and CRUD`

### Progression Summary
- Created `OfficeLocation` model (`lib/models/office_location.dart`) with address, default distance, transport mode, contact person, notes, and favorite flag.
- Extended `VisitStorage` (`SharedPreferencesVisitStorage` and `InMemoryVisitStorage`) to persist and clear saved offices.
- Added office CRUD, favorite sorting/toggling, and lookup helpers to `TripfeeController`.
- Added unit tests in `test/office_location_test.dart`.

---

## [47093fe] - 2026-12-29 14:18:00 IST

- **Prompt**: Phase 1 · Prompt 2/20 — Visit Trip Duration, Status Lifecycle & Return Date
- **Progression**: `d2eeb77` --> `c93deec` --> `47093fe`
- **Old Commit Hash**: `d2eeb77` (changelog commit: `c93deec`)
- **New Commit Hash**: `47093fe`
- **Commit Message**: `feat(models): add multi-day dates, tags, and visit status lifecycle`

### Progression Summary
- Extended `VisitStatus` with `inProgress` and `cancelled`, icons, and `isActive` helper in `lib/models/office_visit.dart`.
- Added optional `endDate`, `tags`, `effectiveEndDate`, `durationDays`, `isMultiDay`, `isUpcoming`, `costPerDay`, and `clearEndDate` support with backward-compatible JSON serialization.
- Added `inProgressCount`, `cancelledCount`, `upcomingVisits`, `allTags`, `setVisitStatus`, and `duplicateVisit` to `TripfeeController`.
- Added unit tests in `test/visit_lifecycle_test.dart`.

---

## [d2eeb77] - 2026-12-29 14:15:00 IST

- **Prompt**: Phase 1 · Prompt 1/20 — Reimbursement Status & Metadata on Expenses
- **Progression**: `077ad39` --> `d2eeb77`
- **Old Commit Hash**: `077ad39`
- **New Commit Hash**: `d2eeb77`
- **Commit Message**: `feat(models): add expense reimbursement status and receipt metadata`

### Progression Summary
- Added `ReimbursementStatus` enum (`pending`, `submitted`, `reimbursed`, `nonReimbursable`) with `label`, `icon`, `isReimbursable`, and cycling `next` helpers in `lib/models/expense.dart`.
- Extended `VisitExpense` with `reimbursementStatus`, `receiptRef`, and `paidBy` fields plus backward-compatible JSON serialization.
- Added reimbursement aggregation getters (`reimbursableExpenses`, `pendingReimbursementTotal`, `submittedReimbursementTotal`, `reimbursedTotal`, `nonReimbursableTotal`) on `OfficeVisit`.
- Added unit tests in `test/expense_model_test.dart`.

---

## [Phase 4] - 2026-12-29

- **Phase**: Phase 4 — Settings, Summary Export & Final Polish
- **Commit Message**: `feat(phase-4): add settings, report export, clear data, and tests`
- **Repository**: `https://github.com/madumitha26j24-ship-it/tripfee01.git`

### Summary
- Built `SettingsScreen` (`lib/screens/settings_screen.dart`) with:
  - Currency selector (`INR ₹`, `USD $`, `EUR €`, `GBP £`, `JPY ¥`).
  - Live `System` / `Light` / `Dark` theme mode switcher.
  - Editable default calculator rates (`ratePerKm` and `dailyMealAllowance`) with validation.
  - Cost summary report preview dialog and one-tap clipboard copy for expense claims.
  - Confirmation-guarded Clear All Data reset action.
  - About Tripfee card (`1.0.0`, offline-first local storage).
- Wired `SettingsScreen` into `HomeShell`, replacing the final placeholder tab so all four tabs are fully functional.
- Added Phase 4 widget tests (`test/settings_test.dart`).

### Verification
- `flutter analyze`: No issues found!
- `flutter test`: All 10 tests passed.

---

## [Phase 3] - 2026-12-29

- **Phase**: Phase 3 — Cost Calculator & Dashboard Overview
- **Commit Message**: `feat(phase-3): add trip cost calculator and overview dashboard`
- **Repository**: `https://github.com/madumitha26j24-ship-it/tripfee01.git`

### Summary
- Added `CostEstimator` and `TripCostEstimate` (`lib/core/cost_estimator.dart`) calculating round-trip distance, travel, meal, lodging, parking/tolls, misc buffer, total cost, and cost per day.
- Built `CalculatorScreen` (`lib/screens/calculator_screen.dart`) with live itemized breakdown, Settings default rate loading, reset action, and `_SaveEstimateDialog` to save estimates directly as planned office visits (fixed controller disposal lifecycle bug caught by widget testing).
- Built `OverviewScreen` (`lib/screens/overview_screen.dart`) with total spend vs budget banner, visit count metrics, quick actions, proportional spending-by-category bars, and recent office visits list.
- Wired `OverviewScreen` and `CalculatorScreen` into `HomeShell`.
- Added unit and widget tests (`test/calculator_test.dart`).

### Verification
- `flutter analyze`: No issues found!
- `flutter test`: All 9 tests passed.

---

## [Phase 2] - 2026-12-29

- **Phase**: Phase 2 — Office Visit CRUD & Expense Tracking
- **Commit Message**: `feat(phase-2): add visit CRUD, search/filter, and itemized expense tracking`
- **Repository**: `https://github.com/madumitha26j24-ship-it/tripfee01.git`

### Summary
- Added `TripfeeController` (`lib/state/tripfee_controller.dart`) managing visits, expenses, settings, dashboard aggregates, persistence, and summary report generation.
- Built `VisitsScreen` (`lib/screens/visits_screen.dart`) with search, status filter chips (`All`, `Planned`, `Completed`), budget progress cards, and empty states.
- Built `VisitFormScreen` (`lib/screens/visit_form_screen.dart`) for creating and editing office visits with validation, date picker, transport mode, and status toggle.
- Built `VisitDetailScreen` (`lib/screens/visit_detail_screen.dart`) with budget vs actual summary, quick status toggle, edit/delete confirmation dialogs, and an itemized expense modal sheet (add/edit/delete expenses).
- Updated `HomeShell` and `TripfeeApp` to wire live `TripfeeController` state and `SharedPreferencesVisitStorage`.
- Added unit and widget tests (`test/controller_test.dart`, updated `test/widget_test.dart`).
- Updated Git remote `origin` to `https://github.com/madumitha26j24-ship-it/tripfee01.git`.

### Verification
- `flutter analyze`: No issues found!
- `flutter test`: All 6 tests passed.

---

## [Phase 1] - 2026-12-29

- **Phase**: Phase 1 — Project Scaffold, Theme & Core Architecture
- **Commit Message**: `feat(phase-1): scaffold tripfee app with models, theme, storage, and shell`

### Summary
- Scaffolded the Flutter application (`tripfee`, Android & Web platforms) inside `Source-Code/` using `--no-overwrite` to preserve `Source-Code/README.md`.
- Added `shared_preferences` for offline-first local storage.
- Created Material 3 light and dark theme (`lib/core/app_theme.dart`) and currency/date/distance formatters (`lib/core/formatters.dart`).
- Added core data models: `ExpenseCategory`, `VisitExpense`, `VisitStatus`, `TransportMode`, `OfficeVisit`, `CurrencyOption`, and `AppSettings`.
- Added `VisitStorage` interface with `SharedPreferencesVisitStorage` and `InMemoryVisitStorage` implementations (`lib/data/visit_storage.dart`).
- Built initial 4-tab `HomeShell` (`Overview`, `Visits`, `Calculator`, `Settings`) and updated app branding in Android and Web configs.
- Added unit and widget tests (`test/widget_test.dart`).

### Verification
- `flutter analyze`: No issues found!
- `flutter test`: All 3 tests passed.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
