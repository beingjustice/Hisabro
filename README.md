<p align="center">
  <img src="docs/images/icon.png" width="96" alt="Hisabro icon">
</p>

<h1 align="center">Hisabro</h1>

<p align="center">
  Personal and family money tracker for Android, in English and Bangla.<br>
  Your data stays on your phone and in your own Google Drive.
</p>

<p align="center">
  <a href="https://github.com/beingjustice/Hisabro/releases/latest"><b>Download</b></a> ·
  <a href="https://beingjustice.github.io/Hisabro/">Website</a> ·
  <a href="https://beingjustice.github.io/Hisabro/privacy.html">Privacy policy</a>
</p>

<p align="center">
  <a href="https://github.com/beingjustice/Hisabro/actions/workflows/release.yml"><img src="https://github.com/beingjustice/Hisabro/actions/workflows/release.yml/badge.svg" alt="Release status"></a>
</p>

| Home | A space | Bazar list | Report |
| --- | --- | --- | --- |
| <img src="docs/images/home.png" width="200" alt="Home with the balance, bills due and this month's totals"> | <img src="docs/images/space.png" width="200" alt="The Basha space with its own money and bazar lists"> | <img src="docs/images/bazar.png" width="200" alt="A bazar list with prices and a total"> | <img src="docs/images/report.png" width="200" alt="Monthly report with charts and PDF and Excel buttons"> |

| Personal | Dark | বাংলা |
| --- | --- | --- |
| <img src="docs/images/personal.png" width="200" alt="The blue Personal space"> | <img src="docs/images/home-dark.png" width="200" alt="Home in dark mode"> | <img src="docs/images/home-bangla.png" width="200" alt="Home in Bangla"> |

## Features

- **Spaces:** keep Personal, Home and Office apart, each with its own money.
  Personal is blue and cannot spend more than it has. Leftover bazar money can be
  returned, and comes off that space's income.
- **Bazar lists:** write what to buy, add prices, and the total becomes an
  expense by itself.
- **Planning:** monthly budgets, repeating bills, savings goals, and money you
  lent or borrowed.
- **Several lists a day:** morning and evening bazar stay apart, and one list or
  the whole day becomes a bill to print, or to save and share as PDF, PNG or JPG.
- **Reports:** charts by month, category and space, exported as PDF or Excel.
- **Alarms:** your own times, days, ringtone and snooze.
- **Backup:** sign in with Google and it runs by itself. A new phone gets
  everything back.
- **Delete all my data:** clears the phone and the backup in Google Drive.
- **App lock:** your own PIN, fingerprint or face, or all of them.
- Works without internet, in light and dark.

## Install

1. On your Android phone, download `hisabro.apk` from the
   [latest release](https://github.com/beingjustice/Hisabro/releases/latest).
2. Open the file and allow the installation when Android asks.

After that, the app itself offers new versions. Signing in with Google is
optional and only for backup.

## Privacy

There is no Hisabro server, no ads and no analytics. A backup is encrypted on
the phone and goes to a hidden folder in the user's own Google Drive. The app
cannot see any other file there. The key is kept in the same folder, so whoever
can use that Google account can restore the backup.

## Development

You need Flutter 3.50 and the Android SDK.

```sh
flutter pub get
flutter run
```

Before a push:

```sh
flutter analyze
flutter test
```

Built with Flutter, Riverpod, GoRouter, Freezed and Drift (SQLite). The code is
grouped by feature:

| Folder | What is in it |
| --- | --- |
| `lib/app` | App start, routes and shared providers |
| `lib/core` | Database, money, language, theme, notifications, shared widgets |
| `lib/features` | One folder per feature, such as `shopping`, `bills` or `backup` |
| `tool/screens_test.dart` | Draws the main screens to image files |
| `site` | The website |

A push to `main` that changes the app is tested, signed and published as a new
release.

More detail: [roadmap and decisions](docs/PLAN.md) ·
[backup](docs/BACKUP_PLAN.md) · [Google setup](docs/GOOGLE_SETUP.md) ·
[releases](docs/RELEASE.md)

## বাংলায়

Hisabro দিয়ে ব্যক্তিগত ও পরিবারের আয়-খরচ, বাজারের তালিকা, বিল, সঞ্চয় ও
দেনা-পাওনার হিসাব রাখা যায়। ইন্টারনেট ছাড়াই চলে। Google দিয়ে লগইন করলে
আপনার নিজের Google Drive-এ ব্যাকআপ থাকে, তাই ফোন বদলালেও হিসাব ফিরে আসে।
আপনার হিসাব আমরা দেখতে পাই না।
