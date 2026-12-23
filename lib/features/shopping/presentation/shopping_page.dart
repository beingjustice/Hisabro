import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/sheets.dart';
import '../../../core/widgets/cards.dart';
import '../domain/shopping.dart';
import 'space_avatar.dart';
import '../../../core/l10n/l10n.dart';

class ShoppingPage extends ConsumerWidget {
  const ShoppingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void add() => showAppSheet<void>(context, const SpaceSheet());
    return Scaffold(
      appBar: AppBar(
        title: Text('Spaces'.tr),
        actions: [
          IconButton(
            tooltip: 'New space'.tr,
            icon: const Icon(LucideIcons.plus),
            onPressed: add,
          ),
        ],
      ),
      body: AsyncView(
        value: ref.watch(spacesProvider),
        onRetry: () => ref.invalidate(spacesProvider),
        builder: (spaces) => ListView(
          padding: const EdgeInsets.all(Insets.md),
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

class SpaceSheet extends ConsumerStatefulWidget {
  const SpaceSheet({super.key, this.id, this.name = ''});

  final String? id;
  final String name;

  @override
  ConsumerState<SpaceSheet> createState() => _SpaceSheetState();
}

class _SpaceSheetState extends ConsumerState<SpaceSheet> {
  late final _name = TextEditingController(text: widget.name.trName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SheetForm(
    title: widget.id == null ? 'New space'.tr : 'Rename space'.tr,
    children: [
      NameField(
        key: const Key('space-name'),
        controller: _name,
        hint: 'Home, office…'.tr,
      ),
      SubmitButton(
        label: 'Save space'.tr,
        onSubmit: () async {
          final repository = ref.read(shoppingRepositoryProvider);
          final id = widget.id;
          await (id == null
              ? repository.createSpace(_name.text)
              : repository.renameSpace(
                  id,
                  _name.text == widget.name.trName ? widget.name : _name.text,
                ));
          if (context.mounted) Navigator.pop(context);
        },
      ),
    ],
  );
}
