import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/floating_glass.dart';
import '../../core/widgets/top_bar.dart';

import '../../core/widgets/glass.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/sheets.dart';
import '../../core/l10n/l10n.dart';

/// Lets the user take or choose a photo. Returns its path, or null when they
/// did not.
Future<String?> pickPhoto(BuildContext context, {double maxSize = 1600}) async {
  final source = await showAppSheet<ImageSource>(
    context,
    SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (source, label, icon) in const [
            (ImageSource.camera, 'Take a photo', LucideIcons.camera),
            (ImageSource.gallery, 'Choose from gallery', LucideIcons.images),
          ])
            Builder(
              builder: (context) => ListTile(
                leading: Icon(icon),
                title: Text(label.tr),
                onTap: () => Navigator.pop(context, source),
              ),
            ),
        ],
      ),
    ),
  );
  if (source == null) return null;
  try {
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: maxSize,
      maxHeight: maxSize,
      imageQuality: 80,
    );
    return picked?.path;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(glassNote('Could not open the photo. Try again.'.tr));
    }
    return null;
  }
}

/// Adds, shows or removes a receipt photo.
class ReceiptField extends StatelessWidget {
  const ReceiptField({super.key, required this.photo, required this.onChanged});

  final File? photo;

  /// Called with the picked photo's path, or null when it was removed.
  final ValueChanged<String?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final path = await pickPhoto(context);
    if (path != null) onChanged(path);
  }

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    if (photo == null) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(LucideIcons.camera),
        title: Text('Add receipt photo'.tr),
        trailing: const Icon(LucideIcons.chevronRight),
        onTap: () => _pick(context),
      );
    }
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          photo,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          cacheWidth: 144,
          errorBuilder: (_, _, _) => const Icon(LucideIcons.imageOff),
        ),
      ),
      title: Text('Receipt photo'.tr),
      subtitle: Text('Tap to view'.tr),
      trailing: IconButton(
        tooltip: 'Remove receipt'.tr,
        icon: const Icon(LucideIcons.x),
        onPressed: () => onChanged(null),
      ),
      onTap: () => Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => GlassScaffold(
            appBar: TopBar(title: Text('Receipt'.tr)),
            body: Padding(
              padding: const EdgeInsets.all(Insets.sm),
              child: InteractiveViewer(
                maxScale: 6,
                child: Center(child: Image.file(photo)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
