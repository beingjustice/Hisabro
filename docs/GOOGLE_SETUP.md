# Google login setup (owner, once)

The app needs its own Google Cloud project. No password or secret goes into the
app or to Claude; only the public "Web client ID" does.

**Done on 23 Dec 2026** in the project `hisabro-518613` and published ("In
production") on 24 Dec 2026, so any Google account can sign in. Google asks for
no verification because `drive.appdata` is not sensitive. The app's name and
logo on the sign-in page still need "Verify branding" (Branding page). The first
try on 24 Dec 2026 failed because the website was not registered to the owner. It
is now verified in Search Console with the `google-site-verification` tag in
`site/index.html` (keep that tag). Google asks to wait 24 hours, so on 25 Dec 2026
or later: Branding > View issues > "I have fixed the issues" > Proceed.

A second, empty project named Hisabro (ID starting
`fine-ring-518613`) was made by mistake and was deleted on 24 December 2026.

1. Open https://console.cloud.google.com, sign in, create a project "Hisabro".
2. APIs & Services > Library > "Google Drive API" > Enable.
3. Google Auth Platform > Get started: app name Hisabro, your email as support
   and contact, audience **External**.
4. Data access > Add scopes > `.../auth/drive.appdata` only.
5. Audience > Test users > add every Gmail that will try the app.
6. Clients > Create client > **Android**:
   - Package name: `com.hisabro.hisabro`
   - SHA-1 (this PC's debug key):
     `7D:48:98:5B:8E:B8:DD:DC:9E:DC:45:EF:4E:D0:C6:8C:64:CA:59:EA`
7. Clients > Create client > **Web application**, name "Hisabro server ID", no
   addresses. Copy its **Client ID** (ends in `.apps.googleusercontent.com`).
   The client secret is not needed; do not share it.
8. Put the Client ID in `lib/features/backup/data/google_config.dart`.

The release key has its own Android client, "Hisabro Android release". A Play
Store version needs one more, with the SHA-1 of Play's signing key.
