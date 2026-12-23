import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../backup/backup_provider.dart';
import '../domain/shopping.dart';

const personAvatar = 'person';
const letterAvatar = 'letter';

/// The pictures to choose from. The keys are stored, so they must not change.
const spaceIcons = {
  'home': LucideIcons.house,
  'family': LucideIcons.users,
  'baby': LucideIcons.baby,
  'office': LucideIcons.briefcase,
  'shop': LucideIcons.store,
  'building': LucideIcons.building2,
  'farm': LucideIcons.sprout,
  'school': LucideIcons.graduationCap,
  'health': LucideIcons.stethoscope,
  'car': LucideIcons.car,
  'travel': LucideIcons.plane,
  'food': LucideIcons.utensils,
  'savings': LucideIcons.piggyBank,
  'heart': LucideIcons.heart,
};

/// Blue for the Personal space and green for the others, unless the user chose
/// another colour.
Accent accentOf(ShoppingSpace space) =>
    Accent.values.asNameMap()[space.color] ??
    (space.isDefault ? Accent.blue : Accent.green);

/// The space's own photo or chosen picture. Without one, a person for the
/// Personal space and the first letter for the others.
class SpaceAvatar extends ConsumerWidget {
  const SpaceAvatar({
    super.key,
    required this.space,
    this.photo,
    this.size = 42,
  });

  final ShoppingSpace space;

  /// Shown in place of the space's own, before it is saved.
  final File? photo;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = AppTheme.tinted(
      accentOf(space),
      theme.brightness,
    ).colorScheme;
    var file = photo;
    if (space.photoName case final name? when file == null) {
      // On a new phone the photo arrives a little after the space.
      ref.watch(backupProvider.select((b) => b.lastAt));
      file = ref.watch(receiptStoreProvider)?.file(name);
      if (file != null && !file.existsSync()) file = null;
    }
    if (file != null) {
      return ClipOval(
        child: Image.file(
          file,
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
          errorBuilder: (_, _, _) => _drawn(theme, scheme),
        ),
      );
    }
    return _drawn(theme, scheme);
  }

  Widget _drawn(ThemeData theme, ColorScheme scheme) {
    final icon = spaceIcons[space.avatar];
    final isPerson =
        space.avatar == personAvatar ||
        (space.isDefault && icon == null && space.avatar != letterAvatar);
    if (isPerson) {
      return CustomPaint(
        size: Size.square(size),
        painter: _PersonPainter(
          background: scheme.secondaryContainer,
          person: scheme.primary,
        ),
      );
    }
    final name = space.name.trName.trim();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        shape: BoxShape.circle,
      ),
      child: icon != null
          ? Icon(icon, size: size * 0.48, color: scheme.primary)
          : Text(
              name.isEmpty ? '?' : name.characters.first.toUpperCase(),
              textScaler: TextScaler.noScaling,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.primary,
                fontSize: size * 0.4,
                height: 1.2,
              ),
            ),
    );
  }
}

class _PersonPainter extends CustomPainter {
  const _PersonPainter({required this.background, required this.person});

  final Color background;
  final Color person;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final circle = Path()..addOval(Offset.zero & size);
    canvas
      ..drawPath(circle, Paint()..color = background)
      ..clipPath(circle);
    final paint = Paint()
      ..color = person
      ..isAntiAlias = true;
    canvas
      ..drawCircle(
        center.translate(0, -size.height * 0.11),
        size.width * 0.17,
        paint,
      )
      ..drawOval(
        Rect.fromCenter(
          center: center.translate(0, size.height * 0.41),
          width: size.width * 0.64,
          height: size.height * 0.56,
        ),
        paint,
      );
  }

  @override
  bool shouldRepaint(_PersonPainter old) =>
      old.background != background || old.person != person;
}
