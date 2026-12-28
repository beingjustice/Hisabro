import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/floating_glass.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/sheets.dart';
import '../backup_provider.dart';
import '../domain/cloud.dart';

class DeleteDataTile extends StatelessWidget {
  const DeleteDataTile({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return ListTile(
      iconColor: color,
      textColor: color,
      leading: const Icon(LucideIcons.trash2),
      title: Text('Delete all my data'.tr),
      onTap: () => showAppSheet<void>(context, const _DeleteDataSheet()),
    );
  }
}

class _DeleteDataSheet extends ConsumerStatefulWidget {
  const _DeleteDataSheet();

  @override
  ConsumerState<_DeleteDataSheet> createState() => _DeleteDataSheetState();
}

class _DeleteDataSheetState extends ConsumerState<_DeleteDataSheet> {
  bool _isDeleting = false;
  String? _error;

  Future<void> _delete() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isDeleting = true;
      _error = null;
    });
    try {
      await ref.read(backupProvider.notifier).deleteEverything();
      navigator.pop();
      messenger.showSnackBar(glassNote('All your data is deleted.'.tr));
    } catch (e) {
      debugPrint('Deleting everything failed: $e');
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _error = e == BackupProblem.offline
            ? 'No internet, so the backup in Google Drive could not be '
                      'deleted. Your data is still on this phone.'
                  .tr
            : 'Could not delete everything. Please try again.'.tr;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final email = ref.watch(backupProvider.select((b) => b.email));
    return PopScope(
      canPop: !_isDeleting,
      child: SheetForm(
        title: 'Delete all my data'.tr,
        children: [
          for (final text in [
            if (email == null) ...[
              'This deletes every entry, list, bill, receipt photo and alarm '
                      'on this phone.'
                  .tr,
              'If you have a backup in Google Drive, sign in first to delete '
                      'it too.'
                  .tr,
            ] else ...[
              'This deletes every entry, list, bill, receipt photo and alarm '
                      'on this phone, and all backups in the Google Drive of '
                      '{email}. You are signed out too.'
                  .trArgs({'email': email}),
              'If another phone uses this account, delete there too. '
                      'Otherwise it backs up its data again.'
                  .tr,
            ],
          ])
            Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (_error case final error?)
            Text(error, style: TextStyle(color: theme.colorScheme.error)),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: _isDeleting
                ? null
                : () => confirmDelete(
                    context,
                    title: 'Delete everything?'.tr,
                    message: 'This cannot be undone.'.tr,
                    onDelete: _delete,
                  ),
            child: Text(_isDeleting ? 'Deleting…'.tr : 'Delete everything'.tr),
          ),
        ],
      ),
    );
  }
}
