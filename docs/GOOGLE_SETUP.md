# Google login setup (owner, once)

The app needs its own Google Cloud project. No password or secret goes into the
app or to Claude; only the public "Web client ID" does.

**Done on 23 Dec 2026** in the project `hisabro-518613` (steps 1-8, still in
"Testing", one test user). A second, empty project named Hisabro (ID starting
`fine-ring-518613`) was made by mistake and is not used.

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

While the project is in "Testing", at most 100 test users can sign in and the
permission ends after 7 days, so the app asks to sign in again. Before release:
"Publish app", and add an Android client for the release key and one for the
Play Store's signing key.
