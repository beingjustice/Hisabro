# Hisabro roadmap

Every phase ends with a working app installed on a phone.

| Phase | What it adds | Needs from owner |
| --- | --- | --- |
| 1. Core (done) | Accounts, income, expense, transfer, dashboard, themes | - |
| 2. Planning money (done) | Lend and borrow with repayments and due dates; monthly category budgets | - |
| 3. Household (done) | Bazar spaces with dated shopping lists, recurring bills with reminders, savings goals | - |
| 4a. Backup (done) | Gmail login, automatic backup in the user's own Drive: `BACKUP_PLAN.md`, `GOOGLE_SETUP.md` | - |
| 4b. Family | Sharing spaces with family, end-to-end encrypted | A small server |
| 5. Reports and safety (done before 4) | Charts, PDF and Excel export, receipt photos, fingerprint lock | - |
| 6. Release | App icon, Bangla language, release signing, Play Store build | Play Console account |
| Later | Receipt OCR, voice entry, iOS | - |

## Rules
- All money movement lives in one ledger (`transactions`), so balances have one source of truth.
- Money is stored as integer poisha.
- The app works offline; the cloud is a sync layer on top of the local database.
- Rows are soft-deleted and marked `pendingSync` so phase 4 can upload them.
- Every schema change ships with a migration test.

## Decisions from 23 Dec 2026

- Income and expenses are recorded only inside a space. "Personal" always
  exists and cannot be deleted; deleting another space moves its entries there.
- Bought bazar items become an expense on their own, paid from the account last
  used in that space. Groceries cannot be typed in as a plain entry.
- Total balance = what is in all accounts. Editing an account's current balance
  moves its opening balance and keeps the history.
- Tabs: Home, Spaces, Activity, Settings. Accounts are under Settings.
- Home shows the charts (six months, by category, spending by space). The Report
  page keeps month browsing and PDF/Excel export.
- Every option picker is a bottom sheet (`SelectField`), never a dropdown menu.
- The look follows iOS: a clear glass menu, frosted sheets, sliding pages and
  date wheels, built on Material 3 with Lucide icons.
- The app icon is an H monogram (done, was part of Phase 6).
- `tool/screens_test.dart` renders the main screens to PNG files for review.
- Languages: English and Bangla (Settings > Language, default is the phone's).
  Code keeps the English text and looks up Bangla in `lib/core/l10n/bangla.dart`
  with `.tr`; `test/language_test.dart` fails when a text has no Bangla.
  Bangla is set in Kalpurush (OFL, in `assets/fonts`), Latin text in Roboto.
- Each space has its own money: its income minus its expenses. An expense that
  needs more than the space has is refused (`AppDatabase.spendFrom`). Opening
  balances and debts belong to Personal, so all spaces together equal all
  accounts. Home shows the Personal balance and the total expense of all spaces.
- Settings > Alarm opens a sheet with every alarm: once, every day or chosen
  days, label, sound, vibration, ring time, snooze, and delete after it rings (once only).
  The time of bill and debt reminders is set there too. Alarms are saved in
  preferences and rung by insistent notifications with Snooze and Stop buttons.
  Opening the app also stops a ringing alarm. The user's own ringtones are copied
  into the app and shared with the system through `AlarmSoundProvider`.
  `SCHEDULE_EXACT_ALARM` is allowed by the user; without it Android may ring
  late. On iOS they are plain notifications for now.
