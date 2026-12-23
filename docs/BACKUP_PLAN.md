# Backup plan (23 Dec 2026)

Built: Gmail login in Settings and automatic Drive backup (`lib/features/backup`).
The Google project is described in `GOOGLE_SETUP.md`. Not built: the backup file
on the phone, the "Clear data" page, backup password.

How the built part differs from the plan below:

- Signing in is enough. There is no Restore button: the newest backup is merged
  into the phone, row by row, and the later change wins. An empty phone can never
  empty the cloud, and two phones can be used together without a question.
- A backup runs 3 seconds after a change and when the app is opened or left. One
  that fails is tried every minute while the app is open. There is no job while
  the app is closed, since nothing changes then.

Goal: every user keeps their own data, in their own Google Drive and on their
own phone. The app's owner has no server and can never see anyone's data.

## Where data lives

| Copy | Place | Survives |
| --- | --- | --- |
| 1. Live data | The app's database, as today | Restarts, updates |
| 2. Phone backup | Encrypted file in `Documents/Hisabro` | Clear data, uninstall |
| 3. Drive backup | The user's Google Drive, hidden app folder | Lost or broken phone |

- Google Drive permission: `drive.appdata` only. Hisabro sees its own hidden
  folder and nothing else in the user's Drive. Google lists it as non-sensitive.
- The app stays usable offline and without login. Login is only for backup.

## What is backed up

One file: a consistent copy of the database (`VACUUM INTO`), receipt photos,
settings, alarms and own ringtones, with a format version and checksum. Photos
are uploaded once, not in every backup.

## When

- Shortly after a change (batched), and once a day in the background.
- Drive uploads wait for internet; Wi-Fi only is a setting for photos.
- Settings > Backup shows the last good backup. Backups are silent; there is no button for them. A
  warning appears on Home when none has worked for 3 days.

## Rules that stop data loss

1. A new backup never replaces the old one. Keep 7 daily, 4 weekly and 12
   monthly copies.
2. Empty or much smaller data never replaces a good backup by itself; ask first.
3. Every backup is opened and checked before older ones are removed.
4. Restore first saves the present data, so a restore can be undone.
5. An emptied or new install offers "Restore" before anything else.
6. "Clear data" in the phone's settings opens a Hisabro page instead
   (`android:manageSpaceActivity`). To be tested on HONOR and Samsung.
7. Something deleted in the app stays in older copies until they expire.
8. "Delete all my data" in the app is the only way the app removes backups.

## Security

- Files are encrypted on the phone (AES-256-GCM) with a random key per user.
- By default the key is kept in the user's hidden Drive folder: Gmail login is
  enough to restore, on this phone or a new one.
- Optional backup password: the key is locked with it, so not even Google can
  read the data. A forgotten password cannot be reset, and the app says so.
- Without Google login, a phone backup needs a backup password.
- No analytics, no server, no copy to the owner.

What this cannot prevent: someone with the user's unlocked phone or Google
account. App lock and Google 2-step verification cover that.

## Family sharing

The hidden Drive folder cannot be shared, so family spaces need another way.
Later option: a small server that only passes on end-to-end encrypted changes.
Backup does not depend on it, so Supabase is not needed now.

## Steps

| Step | Result | Needs from owner |
| --- | --- | --- |
| A. Phone backup and restore | Encrypted file, automatic copies, Restore, Clear data page | - |
| B. Release signing key | Permanent app identity, which Google login is tied to | Keep the key safe |
| C. Gmail login and Drive | Automatic Drive backup, restore on a new phone | Google Cloud project, consent screen |
| D. Tests on real phones | Clear data, uninstall, new phone, no internet, full Drive, wrong password | - |
| E. Before Play Store | Privacy policy, data safety form, Google's app check | Website or page for the policy |

## To check while building

- While the Google project is in "Testing", at most 100 test users can log in
  and access expires every 7 days. It must be "In production" before release.
- Which verification Google asks for with only `drive.appdata`.
- Whether the hidden folder counts against the user's Drive storage.
- iOS: iCloud or the same Drive login.
