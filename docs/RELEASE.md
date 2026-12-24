# Releases and in-app updates

A push to `main` that changes the app runs `.github/workflows/release.yml`:
analyze, tests, build, sign, then a GitHub release `v1.0.<run number>` with
`hisabro.apk` for every phone, a smaller `hisabro-<processor>.apk` for each
kind of phone, and `version.json`. Updates take the
smaller file, or only a `.patch` with what is new since one of the last three
versions (`tool/make_patch.py`). From Android 12 on Android installs it without
another question. The installed app reads the newest
`version.json` when it is opened (at most once an hour), offers the update,
checks the downloaded file and hands it to Android, which asks the user.

A push that fails a test publishes nothing. Changes to `docs/`, `site/` or
`test/` alone do not make a release.

## Signing key (once)

Android only installs an update signed with the same key as the installed app.
If the key is lost, no user can be updated any more, so keep two copies outside
this computer. It is never in git.

- `android/release.jks`, alias `hisabro`, made on 23 Dec 2026; a copy with its
  password is in `Documents/hisabro-signing-key` on the owner's computer
- `android/key.properties`: `storeFile=release.jks`, `storePassword`,
  `keyAlias=hisabro`, `keyPassword` (the same password)
- GitHub > Settings > Secrets and variables > Actions: `KEYSTORE_BASE64` and
  `KEYSTORE_PASSWORD`
- Google Auth Platform > Clients: an Android client with the SHA-1 of this key,
  or Google login does not work in the published app

An app built earlier with this computer's debug key has to be uninstalled once.

## Google Play

Play does not allow apps that update themselves. A Play version must leave out
`REQUEST_INSTALL_PACKAGES`, `UPDATE_PACKAGES_WITHOUT_USER_ACTION` and
`updaterProvider`.

## Website

`site/` is served from the `gh-pages` branch. After changing it:
`git push origin $(git subtree split --prefix=site main):refs/heads/gh-pages`
