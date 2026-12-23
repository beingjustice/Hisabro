/// The "Web application" client ID of the app's Google Cloud project
/// (hisabro-518613). It names the app and is not a secret. Another one can be
/// given with `--dart-define=GOOGLE_CLIENT_ID=...`.
const googleServerClientId = String.fromEnvironment(
  'GOOGLE_CLIENT_ID',
  defaultValue: '815840674749-n2k058pot58k27f480a02n5s9r5dcmtl.apps.googleusercontent.com',
);
