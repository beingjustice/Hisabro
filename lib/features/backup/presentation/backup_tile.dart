import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/sheets.dart';
import '../../alarms/presentation/alarm_form.dart';
import '../backup_provider.dart';
import '../domain/cloud.dart';

String _status(BackupState backup) {
  if (backup.isFirst) return 'Getting your data…'.tr;
  if (backup.notice case final problem?) return describeProblem(problem);
  final at = backup.lastAt;
  if (at == null) return 'Not backed up yet'.tr;
  return 'Backed up {time}'.trArgs({
    'time':
        '${formatDate('d MMM', at)}, '
        '${formatTime(at.hour * 60 + at.minute)}',
  });
}

/// Signing in is all there is to do: data comes and goes by itself after it.
Future<void> _signIn(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
  final account = ref.read(cloudAccountProvider);
  if (account == null) {
    say('Google sign-in is not ready yet.'.tr);
    return;
  }
  final notifier = ref.read(backupProvider.notifier);
  try {
    final email = await account.signIn();
    if (email == null) {
      say('Sign-in was cancelled.'.tr);
      return;
    }
    final owner = await notifier.otherOwner(email);
    if (owner != null) {
      if (!context.mounted) return;
      final add = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Add this phone’s data?'.tr),
          content: Text(
            'The data on this phone is from {owner}. If you continue, it is '
                    'added to {email} too.'
                .trArgs({'owner': owner, 'email': email}),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel'.tr),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Continue'.tr),
            ),
          ],
        ),
      );
      if (add != true) {
        await account.signOut();
        return;
      }
    }
    await notifier.start(email);
  } catch (e) {
    debugPrint('Google sign-in failed: $e');
    say('Could not sign in. Please try again.'.tr);
    return;
  }
  // Alarms that came from the other phone need this phone's permission.
  if (context.mounted && ref.read(alarmsProvider).any((a) => a.isOn)) {
    await requestAlarmAccess(ref);
  }
}

class BackupTile extends ConsumerStatefulWidget {
  const BackupTile({super.key});

  @override
  ConsumerState<BackupTile> createState() => _BackupTileState();
}

class _BackupTileState extends ConsumerState<BackupTile> {
  bool _signingIn = false;

  Future<void> _start() async {
    setState(() => _signingIn = true);
    await _signIn(context, ref);
    if (mounted) setState(() => _signingIn = false);
  }

  @override
  Widget build(BuildContext context) {
    final backup = ref.watch(backupProvider);
    final email = backup.email;
    final isBusy = _signingIn || backup.isFirst;
    final needsSignIn = email == null || backup.problem == BackupProblem.signIn;
    return ListTile(
      leading: Icon(
        email == null
            ? LucideIcons.cloud
            : backup.notice == null
            ? LucideIcons.cloudCheck
            : LucideIcons.cloudAlert,
      ),
      title: Text(
        email ?? 'Sign in with Google'.tr,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        email == null
            ? 'Keeps your data in your own Google Drive'.tr
            : _status(backup),
        style: backup.notice == null
            ? null
            : TextStyle(color: Theme.of(context).colorScheme.error),
      ),
      trailing: isBusy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(LucideIcons.chevronRight),
      onTap: isBusy
          ? null
          : needsSignIn
          ? _start
          : () => showAppSheet<void>(context, const _BackupSheet()),
    );
  }
}

class _BackupSheet extends ConsumerStatefulWidget {
  const _BackupSheet();

  @override
  ConsumerState<_BackupSheet> createState() => _BackupSheetState();
}

class _BackupSheetState extends ConsumerState<_BackupSheet> {
  String? _error;
  bool _isLeaving = false;

  Future<void> _signOut({required bool erase}) async {
    final navigator = Navigator.of(context);
    setState(() {
      _isLeaving = true;
      _error = null;
    });
    try {
      await ref.read(backupProvider.notifier).signOut(erase: erase);
      navigator.pop();
    } on BackupProblem catch (e) {
      if (mounted) {
        setState(() {
          _isLeaving = false;
          _error =
              '${'Nothing was removed, because the backup did not finish.'.tr} '
              '${describeProblem(e)}';
        });
      }
    }
  }

  Future<void> _confirmErase() => confirmDelete(
    context,
    title: 'Remove data from this phone?'.tr,
    message:
        'It is backed up first and stays in your Google Drive. Sign in to get '
                'it back.'
            .tr,
    onDelete: () => _signOut(erase: true),
  );

  @override
  Widget build(BuildContext context) {
    final backup = ref.watch(backupProvider);
    final theme = Theme.of(context);
    return SheetForm(
      title: 'Google backup'.tr,
      children: [
        Text(
          '${backup.email ?? ''}\n${_error ?? _status(backup)}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: _error == null && backup.notice == null
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.error,
          ),
        ),
        Text(
          'Everything you write is saved to your Google Drive by itself. On a '
                  'new phone, just sign in to get it back.'
              .tr,
          style: theme.textTheme.bodyMedium,
        ),
        CardGroup(
          children: [
            ListTile(
              enabled: !_isLeaving,
              leading: const Icon(LucideIcons.logOut),
              trailing: _isLeaving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              title: Text('Sign out'.tr),
              subtitle: Text('Data stays on this phone. Backup stops.'.tr),
              onTap: () => _signOut(erase: false),
            ),
            ListTile(
              enabled: !_isLeaving,
              leading: const Icon(LucideIcons.smartphone),
              title: Text('Sign out and remove data'.tr),
              subtitle: Text('Before giving this phone to someone else.'.tr),
              onTap: _confirmErase,
            ),
          ],
        ),
      ],
    );
  }
}
