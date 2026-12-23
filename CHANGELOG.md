# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [2318d17] - 2026-12-24 04:23:36 IST

- **Progression**: `d7169b0` --> `2318d17`
- **New Commit Hash**: `2318d17`
- **Timestamp (IST)**: 2026-12-24 04:23:36 IST
- **Commit Message**: `Final integration, testing and documentation`

### Progression Summary
Completed final integration across all 25 development stages and verified navigation, data persistence, notifications, reports, and search/filtering.
Resolved all analysis diagnostics (flutter analyze: no issues), formatted all 43 Dart files, and confirmed 10/10 widget/unit tests pass.
Updated README.md and PROGRESS.md with installation commands, completed features, exact stage commit map, test results, and environment limitations.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this final integration and documentation work.
No new keylogger session log was produced for this stage, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---
## [d7169b0] - 2026-12-24 04:21:17 IST

- **Progression**: `eaa976d` --> `d7169b0`
- **New Commit Hash**: `d7169b0`
- **Timestamp (IST)**: 2026-12-24 04:21:17 IST
- **Commit Message**: `Profile, settings and UI refinement`

### Progression Summary
Completed profile editing with photo support, persistent light/dark/system theme settings, about/privacy info, and logout.
Applied consistent formatting and resolved all 20 curly-brace lint issues across screens, services, theme, and widgets.
Verified the stage with flutter analyze (no issues) and flutter test (10/10 passed).

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this profile and UI refinement work.
No new keylogger session log was produced for this stage, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---
## [eaa976d] - 2026-12-24 04:20:11 IST

- **Progression**: `fd2cc75` --> `eaa976d`
- **New Commit Hash**: `eaa976d`
- **Timestamp (IST)**: 2026-12-24 04:20:11 IST
- **Commit Message**: `Search and filtering`

### Progression Summary
Added search and filter support across dose logs, side effects, pets, and medications with pet, status, severity, and date controls.
Repaired interpolated SQL WHERE clauses in DoseLogService and corrected stock adjustments when dose status changes.
Verified the stage with flutter analyze (no issues) and flutter test (10/10 passed).

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this search and filtering work.
No new keylogger session log was produced for this stage, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---
## [fd2cc75] - 2026-12-24 04:19:13 IST

- **Progression**: `5dbbc54` --> `fd2cc75`
- **New Commit Hash**: `fd2cc75`
- **Timestamp (IST)**: 2026-12-24 04:19:13 IST
- **Commit Message**: `Medication history and reports`

### Progression Summary
Expanded medication history into a unified timeline of given, missed, and pending doses plus side-effect records.
Added loading, empty states, refresh, and direct access to veterinary PDF report generation.
Verified the stage with flutter analyze (no issues) and flutter test (10/10 passed).

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this medication history work.
No new keylogger session log was produced for this stage, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---
## [5dbbc54] - 2026-12-24 04:18:17 IST

- **Progression**: `582010e` --> `5dbbc54`
- **New Commit Hash**: `5dbbc54`
- **Timestamp (IST)**: 2026-12-24 04:18:17 IST
- **Commit Message**: `Medication report sharing and PDF generation`

### Progression Summary
Added PDF medication report generation with pet details, medications, schedules, dose logs, side effects, and veterinarian records.
Added report preview/print/share screen using pdf and printing packages, with error handling and date-range selection.
Verified PDF generation with an automated test and confirmed flutter analyze and flutter test pass.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this PDF report work.
No new keylogger session log was produced for this stage, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---
## [582010e] - 2026-12-24 04:17:04 IST

- **Progression**: `b323bbf` --> `582010e`
- **New Commit Hash**: `582010e`
- **Timestamp (IST)**: 2026-12-24 04:17:04 IST
- **Commit Message**: `Veterinarian information management`

### Progression Summary
Added veterinarian CRUD with persisted SQLite table (schema v8), model, service, and management screen.
Associated veterinarian records with pets and displayed them on individual pet profiles.
Verified the stage with flutter analyze (no issues) and flutter test (10/10 passed).

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this veterinarian management work.
No new keylogger session log was produced for this stage, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---
## [b323bbf] - 2026-12-24 04:16:05 IST

- **Progression**: `1396ae8` --> `b323bbf`
- **New Commit Hash**: `b323bbf`
- **Timestamp (IST)**: 2026-12-24 04:16:05 IST
- **Commit Message**: `Medicine refill alerts`

### Progression Summary
Added refill alerts to the dashboard backed by low-stock medications returned from DashboardService.
Connected dashboard quick actions to the daily schedule and medication detail screens.
Verified the stage with flutter analyze (no issues) and flutter test (10/10 passed).

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this refill alert work.
No new keylogger session log was produced for this stage, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---
## [1396ae8] - 2026-12-24 04:15:06 IST

- **Progression**: `7248145` --> `1396ae8`
- **New Commit Hash**: `1396ae8`
- **Timestamp (IST)**: 2026-12-24 04:15:06 IST
- **Commit Message**: `Daily medication schedule`

### Progression Summary
Added a daily medication schedule screen with date selection, pet filtering, and doses grouped by scheduled time.
Connected the medication list to daily schedule and medication detail navigation with search, status, and pet filtering.
Verified the stage with flutter analyze (no issues) and flutter test (10/10 passed).

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this daily schedule work.
No new keylogger session log was produced for this stage, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---
## [7248145] - 2026-12-24 04:14:08 IST

- **Progression**: `653f035` --> `7248145`
- **New Commit Hash**: `7248145`
- **Timestamp (IST)**: 2026-12-24 04:14:08 IST
- **Commit Message**: `Medication list and details`

### Progression Summary
Added a dedicated medication detail screen showing complete medication information, dosage schedule, dose history, and side effects.
Wired detail navigation from the medication list with editable and deletable medication actions.
Verified the stage with flutter analyze (no issues) and flutter test (10/10 passed).

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this medication detail work.
No new keylogger session log was produced for this stage, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---
## [653f035] - 2026-12-24 04:14:00 IST

- **Progression**: `653f035`
- **New Commit Hash**: `653f035`
- **Timestamp (IST)**: 2026-12-24 04:14:00 IST
- **Commit Message**: `Side-effect monitoring`

### Progression Summary
Backfilled changelog entry for the Stage 18 side-effect monitoring commit (`653f035`) which was missing from the changelog.
Added side-effect recording with pet, medication, symptoms, date/time, severity, notes, and full edit/delete support.
Included the required veterinary disclaimer and displayed side-effect history in relevant pet and medication views.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this side-effect monitoring work.
No new keylogger session log was produced for this change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---
## [d3a9a4c] - 2026-12-23 12:05:08 IST

- **Progression**: `9f3c291` --> `34bf246` --> `d3a9a4c`
- **Old Commit Hash**: `9f3c291` (changelog commit: `34bf246`)
- **New Commit Hash**: `d3a9a4c`
- **Timestamp (IST)**: `2026-12-23 12:05:08 IST`
- **Commit Message**: `Reminder settings`

### Progression Summary
Added a Reminder Settings screen to enable/disable medication reminders and configure reminder timing preferences.
Persisted reminder settings locally and applied them to notification scheduling, including lead-time offset handling.
Integrated permission request/status checks and rescheduled/canceled active medication reminders when settings change.
Kept changes scoped to Stage 17 and verified with flutter analyze and flutter test passing.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this Stage 17 reminder settings work.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [9f3c291] - 2026-12-23 11:24:10 IST

- **Progression**: `6fcb149` --> `167aef1` --> `9f3c291`
- **Old Commit Hash**: `6fcb149` (changelog commit: `167aef1`)
- **New Commit Hash**: `9f3c291`
- **Timestamp (IST)**: `2026-12-23 11:24:10 IST`
- **Commit Message**: `Create medication history screen`

### Progression Summary
Implemented a real medication history screen that loads persisted dose records from local SQLite storage.
Displayed pet/medication context, status (given/missed/skipped), scheduled date/time, and optional notes with clear status icons.
Added loading, empty-state, and pull-to-refresh behavior so history reflects actual logged dose data.
Verified the screen with flutter analyze and flutter test passing before commit.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this medication history screen work.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [6fcb149] - 2026-12-23 11:19:55 IST

- **Progression**: `90883b5` --> `d05f3b8` --> `6fcb149`
- **Old Commit Hash**: `90883b5` (changelog commit: `d05f3b8`)
- **New Commit Hash**: `6fcb149`
- **Timestamp (IST)**: `2026-12-23 11:19:55 IST`
- **Commit Message**: `Handle missed dose tracking`

### Progression Summary
Implemented real missed-dose handling by deriving scheduled doses from saved medication schedules and persisted dose records.
Automatically marks overdue due doses as missed and surfaces them on the dashboard with clear missed indicators.
Added recovery actions (mark taken/skip) that log against the scheduled dose slot and refresh dashboard stats.
Updated dose logging to support prefilled scheduled entries and verified flutter analyze and flutter test pass.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this missed-dose implementation.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [90883b5] - 2026-12-23 11:10:33 IST

- **Progression**: `8d1525d` --> `453e883` --> `90883b5`
- **Old Commit Hash**: `8d1525d` (changelog commit: `453e883`)
- **New Commit Hash**: `90883b5`
- **Timestamp (IST)**: `2026-12-23 11:10:33 IST`
- **Commit Message**: `Add medication dose logging`

### Progression Summary
Added real dose logging with a persisted dose_records table/model for given, skipped, and missed medication events.
Built a log-dose sheet to capture status, timestamp, and optional notes from the Medications screen.
Updated dose logging service to store records in SQLite and decrement remaining inventory when a dose is marked given.
Refreshed medication data after logging and verified flutter analyze and flutter test pass.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this dose logging implementation.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [8d1525d] - 2026-12-23 10:51:09 IST

- **Progression**: `c6b7ba5` --> `f4d3058` --> `8d1525d`
- **Old Commit Hash**: `c6b7ba5` (changelog commit: `f4d3058`)
- **New Commit Hash**: `8d1525d`
- **Timestamp (IST)**: `2026-12-23 10:51:09 IST`
- **Commit Message**: `Add medication inventory tracking`

### Progression Summary
Added real medication inventory tracking with persisted total/remaining quantities and a configurable low-stock threshold.
Extended the local database/schema and medication model/service to store and validate inventory updates safely per user.
Updated medication add/edit and list screens to show remaining stock, highlight low-stock warnings, and support quick stock updates.
Verified the inventory flow with flutter analyze and flutter test passing.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this inventory tracking work.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [c6b7ba5] - 2026-12-23 10:43:57 IST

- **Progression**: `9153f0e` --> `467153d` --> `c6b7ba5`
- **Old Commit Hash**: `9153f0e` (changelog commit: `467153d`)
- **New Commit Hash**: `c6b7ba5`
- **Timestamp (IST)**: `2026-12-23 10:43:57 IST`
- **Commit Message**: `Add medication reminder notifications`

### Progression Summary
Integrated local medication reminder notifications using flutter_local_notifications with timezone initialization and Android permission/receiver setup.
Scheduled reminders from saved medication schedules (daily/weekly/custom times) and linked notification content to the selected pet and medication.
Rescheduled notifications on medication edit and canceled them on medication delete to keep reminders aligned with real data.
Added required Android manifest/Gradle desugaring config and verified flutter analyze and flutter test pass.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this notification implementation work.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [9153f0e] - 2026-12-23 10:33:05 IST

- **Progression**: `f653e7d` --> `560719d` --> `9153f0e`
- **Old Commit Hash**: `f653e7d` (changelog commit: `560719d`)
- **New Commit Hash**: `9153f0e`
- **Timestamp (IST)**: `2026-12-23 10:33:05 IST`
- **Commit Message**: `Implement medication scheduling`

### Progression Summary
Added real medication scheduling fields (frequency type, reminder times, selected days) to the medication model and local SQLite schema.
Upgraded the Add/Edit Medication flow with time picking, multi-time schedules, weekly/custom day selection, and schedule validation.
Persisted schedule data through the existing medication service so saved records keep their configured timing.
Updated medication list display to show the stored schedule summary; flutter analyze and flutter test pass.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this medication scheduling implementation.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [f653e7d] - 2026-12-23 10:26:43 IST

- **Progression**: `890ab4a` --> `79cf69c` --> `f653e7d`
- **Old Commit Hash**: `890ab4a` (changelog commit: `79cf69c`)
- **New Commit Hash**: `f653e7d`
- **Timestamp (IST)**: `2026-12-23 10:26:43 IST`
- **Commit Message**: `Add medication registration`

### Progression Summary
Added a user-scoped medications SQLite table and Medication model/service for real CRUD storage linked to pets.
Built an Add/Edit Medication form with pet selection, validation, dosage/quantity checks, and start/end date controls.
Updated Medications screen to list saved medications from the database with edit and delete actions.
Kept records tied to the signed-in user and selected pet relationships; flutter analyze and flutter test pass.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this medication registration work.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [890ab4a] - 2026-12-23 10:21:55 IST

- **Progression**: `7b4b89a` --> `588e41b` --> `890ab4a`
- **Old Commit Hash**: `7b4b89a` (changelog commit: `588e41b`)
- **New Commit Hash**: `890ab4a`
- **Timestamp (IST)**: `2026-12-23 10:21:55 IST`
- **Commit Message**: `Support multiple pet profiles`

### Progression Summary
Added persisted per-user pet selection so multiple pets can be managed without mixing records.
Updated dashboard data loading to read real pet records and filter medication/dose counts by the selected pet when chosen.
Added a dashboard pet selector (All pets or a specific pet) with contextual overview text and refresh-safe selection handling.
Kept user-scoped storage boundaries intact and verified flutter analyze and flutter test pass.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this multi-pet management work.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [7b4b89a] - 2026-12-23 10:16:46 IST

- **Progression**: `f715688` --> `7ced14b` --> `7b4b89a`
- **Old Commit Hash**: `f715688` (changelog commit: `7ced14b`)
- **New Commit Hash**: `7b4b89a`
- **Timestamp (IST)**: `2026-12-23 10:16:46 IST`
- **Commit Message**: `Implement pet profile management`

### Progression Summary
Added a pet profile screen showing photo, details, age/weight, allergies, conditions, notes, and an active-medications section.
Extended pet persistence with user-scoped get/update/delete operations and a safe active-medication lookup for future medication data.
Enabled editing from the existing Add Pet form by pre-filling fields and saving updates to the local database.
Added delete confirmation and wired My Pets list rows to open profiles and refresh after changes; analyze/tests pass.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log captures VS Code /commit prompts and extension shortcut activity, not this pet profile implementation work.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [f715688] - 2026-12-23 10:11:52 IST

- **Progression**: `1f86d87` --> `4fd8dcb` --> `f715688`
- **Old Commit Hash**: `1f86d87` (changelog commit: `4fd8dcb`)
- **New Commit Hash**: `f715688`
- **Timestamp (IST)**: `2026-12-23 10:11:52 IST`
- **Commit Message**: `Add pet registration feature`

### Progression Summary
Added real pet registration with a SQLite pets table (user-scoped) and a Pet model/service for saving and listing pets.
Built an Add Pet form with required validation, DOB/age handling, weight checks, and optional fields for allergies, conditions, and notes.
Integrated image_picker so users can attach an optional pet photo stored locally and shown in the pet list.
Updated My Pets to load saved pets from storage and refresh after adding, with analyze/tests passing.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and extension shortcut activity, not this pet registration implementation.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [1f86d87] - 2026-12-23 10:03:51 IST

- **Progression**: `9bae5fd` --> `bfbbd69` --> `1f86d87`
- **Old Commit Hash**: `9bae5fd` (changelog commit: `bfbbd69`)
- **New Commit Hash**: `1f86d87`
- **Timestamp (IST)**: `2026-12-23 10:03:51 IST`
- **Commit Message**: `Build PawPulse dashboard`

### Progression Summary
Built a real PawPulse dashboard that loads user-scoped stats from local storage and shows a personalized greeting.
Added at-a-glance cards for pets, active medications, due today, completed doses, and missed doses with refresh/retry handling.
Displayed meaningful empty states and quick actions that navigate to pets, medications, history, and profile sections.
Used safe DB-backed counts so the dashboard works with real data now and expands as later pet/medication tables are added.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log records VS Code /commit prompts and C/C++ shortcut activity, not this dashboard implementation work.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [9bae5fd] - 2026-12-23 10:00:43 IST

- **Progression**: `8e5a513` --> `7da1946` --> `9bae5fd`
- **Old Commit Hash**: `8e5a513` (changelog commit: `7da1946`)
- **New Commit Hash**: `9bae5fd`
- **Timestamp (IST)**: `2026-12-23 10:00:43 IST`
- **Commit Message**: `Implement user authentication screens`

### Progression Summary
Implemented real local authentication with a SQLite-backed user table and salted SHA-256 password hashing (no fake login).
Added registration and login screens with required-field/email/password validation, password visibility toggles, and clear error handling.
Persisted the signed-in session on device and updated Profile to show account details, login/sign-up actions, and logout confirmation.
Added auth/data service foundations for user-scoped records and verified flutter analyze and flutter test pass.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log contains VS Code /commit prompts and C/C++ shortcut activity, not this authentication implementation work.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [8e5a513] - 2026-12-23 09:53:41 IST

- **Progression**: `cd39cc6` --> `041ffa4` --> `8e5a513`
- **Old Commit Hash**: `cd39cc6` (changelog commit: `041ffa4`)
- **New Commit Hash**: `8e5a513`
- **Timestamp (IST)**: `2026-12-23 09:53:41 IST`
- **Commit Message**: `Add welcome and onboarding screen`

### Progression Summary
Added a first-run PawPulse onboarding flow with three benefit pages, page indicators, Skip, and Next/Get Started actions.
Connected onboarding to persisted local app preferences so completion is remembered across launches without fake data.
Added Log in and Sign up entry points that route into the main shell Profile tab and enabled initial tab selection.
Updated tests for onboarding completion and fixed duplicate FAB hero tags; flutter analyze and flutter test pass.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log captures VS Code /commit and extension shortcut activity, not this onboarding implementation work.
No new keylogger session log was produced for this 2026-12-23 change, so it does not corroborate these edits.
Only .gitkeep is tracked in setup/keylogger/Windows/logs/; session .log files remain untracked.

---

## [cd39cc6] - 2026-12-23 09:19:38 IST

- **Progression**: `c42c8ed` --> `cd39cc6`
- **Old Commit Hash**: `c42c8ed`
- **New Commit Hash**: `cd39cc6`
- **Timestamp (IST)**: `2026-12-23 09:19:38 IST`
- **Commit Message**: `Implement main app navigation`

### Progression Summary
Added a Material 3 bottom-navigation shell (Dashboard, My Pets, Medications, History, Profile) with state-preserving IndexedStack routing.
Created real screen entry points with branded empty states and quick actions for pets, medications, history, and profile.
Replaced the counter-demo home with PawPulseApp launching MainShell while keeping the existing PawPulse theme and reusable components.
Updated widget tests for navigation/tab switching and confirmed flutter analyze and flutter test pass.

### Keylogger Report
Newest keylogger file is setup/keylogger/Windows/logs/2026-12-21__15-02-41.log (2.8 KB) from an earlier 2026-12-21 session.
That log shows VS Code /commit prompts and C/C++ extension shortcuts, not this navigation implementation work.
No new keylogger session log was produced for this 2026-12-23 change, so the log does not corroborate it.
Only .gitkeep is tracked in the logs folder; session .log files remain untracked.

---

## [f292f94] - 2026-12-22 20:38:12 IST

- **Progression**: `b99ab53` --> `8464d9d` --> `f292f94`
- **Old Commit Hash**: `b99ab53` (changelog commit: `8464d9d`)
- **New Commit Hash**: `f292f94`
- **Timestamp (IST)**: `2026-12-22 20:38:12 IST`
- **Commit Message**: `Add PawPulse branding and theme`

### Progression Summary
Introduced a reusable PawPulse visual identity on the existing material_ui Material 3 design system: soft teal, white and airy light surfaces with coral accents.
Added theme tokens and styles (lib/theme/) plus light and dark ThemeData with rounded cards, pill buttons, teal iconography, navigation bar, chips and typography.
Added a paw-inspired PawPulseLogo built from simple canvas shapes and reusable components (PawPulseCard, PawPulsePrimaryButton, PawPulseIconBadge, PawPulseCareTile, PawPulseSectionHeader).
Restyled the home screen with branded hero and daily-care tiles while keeping the counter demo intact; updated web theme colors and expanded widget tests, with analyze, test and Chrome run passing.

### Keylogger Report
Newest log in setup/keylogger/Windows/logs/ remains 2026-12-21__15-02-41.log (2.8 KB) from the previous session.
It contains VS Code /commit attempts and C/C++ extension shortcuts, unrelated to this branding and theme work on 2026-12-22.
No new keylogger session was generated for commit f292f94, so the log does not corroborate these edits.
Only .gitkeep is tracked in the logs folder; session .log files stay ignored by Git.

---

## [b99ab53] - 2026-12-22 20:18:43 IST

- **Progression**: `0bc95d4` --> `b99ab53`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `b99ab53`
- **Timestamp (IST)**: `2026-12-22 20:18:43 IST`
- **Commit Message**: `Initial PawPulse project configuration`

### Progression Summary
Added the Flutter Android/Web project scaffold under Source-Code/ (34 files) on Flutter 3.50.3 / Dart 3.14.3 with material_ui, cupertino_icons and flutter_lints.
Preserved the Common Template counter demo, Material 3 deep-purple seed theme, and widget smoke test without removing template functionality.
Updated the application name and metadata to PawPulse in pubspec.yaml, MaterialApp title/home page, Android manifest label, web index.html and web manifest.json.
Verified flutter analyze (no issues), flutter test (1 passed) and flutter run -d chrome --web-port=8080 on the original and configured project.

### Keylogger Report
Latest file in setup/keylogger/Windows/logs/ is 2026-12-21__15-02-41.log (2.8 KB), from the previous session on 2026-12-21.
It records VS Code /commit attempts and C/C++ extension shortcuts, not the PawPulse configuration work done on 2026-12-22.
No newer keylogger log was generated for this commit, so the log does not corroborate these edits.
Only .gitkeep is tracked in the logs folder; session .log files remain ignored by Git.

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
