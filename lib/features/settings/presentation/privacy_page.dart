import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/top_bar.dart';

import '../../../core/widgets/glass.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';

/// Keep the same facts as `site/privacy.html`.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GlassScaffold(
      appBar: TopBar(title: Text('Privacy policy'.tr)),
      body: SelectionArea(
        child: PageList(
          padding: const EdgeInsets.fromLTRB(
            Insets.md,
            Insets.sm,
            Insets.md,
            Insets.xl,
          ),
          children: [
            for (final (title, body) in L10n.isBangla ? _bangla : _english) ...[
              if (title != null)
                Padding(
                  padding: const EdgeInsets.only(
                    top: Insets.lg,
                    bottom: Insets.sm,
                  ),
                  child: Text(title, style: text.titleMedium),
                ),
              Text(body, style: text.bodyLarge),
            ],
            const SizedBox(height: Insets.lg),
            Text(
              'Last updated: {date}'.trArgs({
                'date': formatDate('d MMMM yyyy', DateTime(2026, 12, 24)),
              }),
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

const _english = [
  (
    null,
    'Your data stays on your phone and, if you sign in, in your own Google '
        'Drive. We have no server, and we do not receive or see your data. '
        'Hisabro has no ads and no analytics.',
  ),
  (
    'What the app keeps',
    'What you enter, such as income, expenses, bazar lists, bills, savings '
        'and debts, with the names and notes you type. Also the receipt photos, '
        'space pictures and alarm sounds you add, and your settings.\n\n'
        'This is saved in the app\'s private storage. If Google\'s own phone '
        'backup is on in your phone\'s settings, Android may include it there.',
  ),
  (
    'Google sign-in and Drive',
    'Signing in is optional and used only for backup. Your email address is '
        'saved on your phone, to know whose Drive to use. Hisabro can use only '
        'its own hidden folder in your Drive and cannot see your other '
        'files.\n\n'
        'Backups are encrypted before upload. The key is kept in the same '
        'hidden folder, so that signing in is enough to get your data back. '
        'Anyone who can use your Google account may be able to read your '
        'backup, so keep that account safe.\n\n'
        'Hisabro follows the Google API Services User Data Policy, including '
        'the Limited Use requirements.',
  ),
  (
    'Sharing',
    'We do not sell or share your data. A report leaves the app only when you '
        'choose to share it.',
  ),
  (
    'Updates',
    'The app asks GitHub whether there is a new version and downloads it from '
        'there when you choose to update. Nothing you enter is sent, but like '
        'any website, GitHub sees your internet address.',
  ),
  (
    'Phone permissions',
    'Internet is for sign-in, backup and updates. Notifications and alarms are for '
        'your reminders. The camera and photos are used only when you add a '
        'receipt or a picture for a space. For the app lock, your phone checks '
        'your fingerprint or face, and the app never receives it. Only a '
        'scrambled form of your Hisabro PIN is kept, and it is not in the '
        'Google Drive backup.',
  ),
  (
    'Deleting your data',
    '"Delete all my data" in Settings deletes everything on that phone and, '
        'when you are signed in, all backups in your Drive. Another phone '
        'that uses the same account keeps its own data and backs it up again, '
        'so delete there too.\n\n'
        'Otherwise, data stays on your phone until you clear the app\'s data '
        'or uninstall it. In Drive, some older backups are kept for up to about a year, so '
        'something you delete can remain there for a while.\n\n'
        'Without the app, you can delete the backups too: open Google '
        'Drive on the web and choose Settings, Manage apps, Hisabro, Options, '
        'Delete hidden app data.\n\n'
        'We hold none of your data, so we cannot delete or recover it for you.',
  ),
  ('Children', 'Hisabro is not directed at children under 13.'),
  ('Contact', 'sbhdiary@gmail.com'),
];

const _bangla = [
  (
    null,
    'আপনার হিসাব থাকে আপনার ফোনে, আর লগইন করলে আপনার নিজের গুগল ড্রাইভে। '
        'আমাদের কোনো সার্ভার নেই, আপনার তথ্য আমরা পাই না বা দেখি না। অ্যাপে '
        'কোনো বিজ্ঞাপন বা নজরদারি নেই।',
  ),
  (
    'অ্যাপ যা রাখে',
    'আপনার লেখা আয়, খরচ, বাজারের তালিকা, বিল, সঞ্চয় ও দেনা-পাওনা, সঙ্গে '
        'আপনার লেখা নাম ও নোট। আপনার দেওয়া রসিদ ও স্পেসের ছবি, '
        'অ্যালার্মের সুর ও সেটিংসও থাকে।\n\n'
        'এগুলো ফোনে অ্যাপের নিজস্ব জায়গায় থাকে। ফোনের সেটিংসে গুগলের ফোন '
        'ব্যাকআপ চালু থাকলে অ্যান্ড্রয়েড সেখানেও এর কপি রাখতে পারে।',
  ),
  (
    'গুগল লগইন ও ড্রাইভ',
    'লগইন ঐচ্ছিক, আর শুধু ব্যাকআপের জন্য। কার ড্রাইভে ব্যাকআপ যাবে তা বোঝার '
        'জন্য আপনার ইমেইল ফোনে রাখা হয়। Hisabro আপনার ড্রাইভে শুধু নিজের '
        'লুকানো ফোল্ডার ব্যবহার করতে পারে, অন্য কোনো ফাইল দেখতে পারে না।\n\n'
        'পাঠানোর আগে ব্যাকআপ এনক্রিপ্ট করা হয়। শুধু লগইন করেই যেন হিসাব ফিরে '
        'পাওয়া যায়, তাই চাবিটিও একই লুকানো ফোল্ডারে থাকে। কেউ আপনার গুগল '
        'অ্যাকাউন্টে ঢুকতে পারলে ব্যাকআপ পড়তে পারে, তাই অ্যাকাউন্টটি নিরাপদ '
        'রাখুন।\n\n'
        'Hisabro, Google API Services User Data Policy ও এর Limited Use '
        'শর্ত মেনে চলে।',
  ),
  (
    'শেয়ার',
    'আমরা আপনার তথ্য বিক্রি বা শেয়ার করি না। আপনি নিজে রিপোর্ট শেয়ার করলে '
        'তবেই তা অ্যাপের বাইরে যায়।',
  ),
  (
    'আপডেট',
    'নতুন ভার্সন এসেছে কি না অ্যাপ তা গিটহাব থেকে দেখে, আর আপনি চাইলে সেখান '
        'থেকেই নামায়। আপনার লেখা কিছু পাঠানো হয় না। তবে যেকোনো ওয়েবসাইটের '
        'মতো গিটহাব আপনার ইন্টারনেট ঠিকানা দেখতে পায়।',
  ),
  (
    'ফোনের অনুমতি',
    'ইন্টারনেট লাগে লগইন, ব্যাকআপ ও আপডেটের জন্য। নোটিফিকেশন ও অ্যালার্ম মনে করিয়ে '
        'দেওয়ার জন্য। ক্যামেরা ও ছবি শুধু রসিদ বা স্পেসের ছবি যোগ করার সময় '
        'ব্যবহার হয়। অ্যাপ লকের আঙুলের ছাপ বা মুখ যাচাই করে আপনার ফোন, অ্যাপ '
        'তা পায় না। Hisabro-র পিন সরাসরি রাখা হয় না, আর তা ড্রাইভের ব্যাকআপেও '
        'যায় না।',
  ),
  (
    'তথ্য মুছে ফেলা',
    'সেটিংসে "আমার সব তথ্য মুছুন" চাপলে ওই ফোনের সবকিছু মুছে যায়, আর লগইন করা '
        'থাকলে ড্রাইভের সব ব্যাকআপও। একই অ্যাকাউন্টের অন্য ফোনে হিসাব থেকে যায় '
        'ও আবার ব্যাকআপ হয়, তাই সেখানেও মুছুন।\n\n'
        'না মুছলে, অ্যাপের ডেটা মুছে ফেলা বা আনইনস্টল করা পর্যন্ত তথ্য ফোনে থাকে। ড্রাইভে '
        'কিছু পুরোনো ব্যাকআপ প্রায় এক বছর পর্যন্ত থাকে, তাই মুছে ফেলা কিছু '
        'সেখানে কিছুদিন থেকে যেতে পারে।\n\n'
        'অ্যাপ ছাড়াও ব্যাকআপ মোছা যায়: ওয়েবে Google '
        'Drive খুলে Settings, Manage apps, Hisabro, Options, Delete hidden app '
        'data চাপুন।\n\n'
        'আপনার তথ্য আমাদের কাছে নেই, তাই আমরা তা মুছে দিতে বা ফিরিয়ে দিতে '
        'পারি না।',
  ),
  ('শিশু', 'Hisabro ১৩ বছরের কম বয়সী শিশুদের জন্য তৈরি নয়।'),
  ('যোগাযোগ', 'sbhdiary@gmail.com'),
];
