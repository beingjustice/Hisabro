import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cards.dart';
import '../domain/shopping.dart';

/// A person for the Personal space, and the first letter for the others.
class SpaceAvatar extends StatelessWidget {
  const SpaceAvatar({super.key, required this.space});

  final ShoppingSpace space;

  @override
  Widget build(BuildContext context) {
    if (!space.isDefault) {
      return IconBadge(text: space.name.trName, active: true);
    }
    final scheme = AppTheme.personal(Theme.of(context)).colorScheme;
    return CustomPaint(
      size: const Size.square(42),
      painter: _PersonPainter(
        background: scheme.secondaryContainer,
        person: scheme.primary,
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
