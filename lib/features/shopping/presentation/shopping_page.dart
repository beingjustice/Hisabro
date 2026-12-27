import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/top_bar.dart';

import '../../../core/widgets/glass.dart';
import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/sheets.dart';
import '../../../core/widgets/cards.dart';
import '../domain/shopping.dart';
import 'space_avatar.dart';
import 'space_sheet.dart';
import '../../../core/l10n/l10n.dart';

class ShoppingPage extends ConsumerWidget {
  const ShoppingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void add() => showAppSheet<void>(context, const SpaceSheet());
    return GlassScaffold(
      appBar: TopBar(
        title: Text('Spaces'.tr),
        actions: [
          BarButton(
            tooltip: 'New space'.tr,
            icon: const Icon(LucideIcons.plus),
            onPressed: add,
          ),
        ],
      ),
      body: AsyncView(
        value: ref.watch(spacesProvider),
        onRetry: () => ref.invalidate(spacesProvider),
        builder: (spaces) => PageList(
          children: [
            CardGroup(children: [for (final s in spaces) _SpaceTile(space: s)]),
          ],
        ),
      ),
    );
  }
}

class _SpaceTile extends StatelessWidget {
  const _SpaceTile({required this.space});

  final ShoppingSpace space;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: () => context.push('/space/${space.id}'),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Insets.md,
        vertical: Insets.xs,
      ),
      leading: SpaceAvatar(space: space),
      title: Text(space.name.trName),
      subtitle: Text(
        'Spent this month {amount}'.trArgs({
          'amount': Money.format(space.monthMinor),
        }),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            Money.format(space.balanceMinor),
            key: Key('balance-${space.name}'),
            style: theme.textTheme.titleSmall?.copyWith(
              color: space.balanceMinor < 0 ? theme.colorScheme.error : null,
            ),
          ),
          Text('Left'.tr, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
