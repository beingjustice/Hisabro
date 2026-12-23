import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/core/l10n/l10n.dart';
import 'package:hisabro/features/settings/presentation/privacy_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(() => L10n.isBangla = false);

  for (final (isBangla, contact, date) in [
    (false, 'Contact', 'Last updated: 24 December 2026'),
    (true, 'যোগাযোগ', 'সর্বশেষ হালনাগাদ: ২৪ ডিসেম্বর ২০২৬'),
  ]) {
    testWidgets('privacy policy reads to the end, Bangla: $isBangla', (
      tester,
    ) async {
      L10n.isBangla = isBangla;
      await tester.pumpWidget(const MaterialApp(home: PrivacyPage()));
      await tester.scrollUntilVisible(
        find.text(date),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(contact), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
