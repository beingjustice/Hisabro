import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/widgets/cards.dart';
import '../../reports/domain/month_report.dart';
import '../domain/transaction_entry.dart';
import '../../../core/l10n/l10n.dart';

IconData categoryIcon(String? key) => switch (key) {
  'groceries' => LucideIcons.shoppingBasket,
  'food' => LucideIcons.utensils,
  'transport' => LucideIcons.bus,
  'bills' => LucideIcons.receiptText,
  'home' => LucideIcons.house,
  'health' => LucideIcons.heartPulse,
  'education' => LucideIcons.graduationCap,
  'shopping' => LucideIcons.shoppingBag,
  'salary' => LucideIcons.banknote,
  'business' => LucideIcons.store,
  'gift' => LucideIcons.gift,
  _ => LucideIcons.shapes,
};

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.entry,
    this.showSpace = true,
  });

  final TransactionEntry entry;
  final bool showSpace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isTransfer = entry.type == TransactionType.transfer;
    final isReturn = entry.type == TransactionType.returned;
    final isIncome =
        entry.type == TransactionType.income ||
        entry.type == TransactionType.moneyIn;
    final account = isTransfer
        ? '${entry.accountName.trName} → ${entry.toAccountName?.trName}'
        : entry.accountName.trName;
    return ListTile(
      onTap: () => switch (entry) {
        TransactionEntry(:final debtId?) => context.push('/debts/$debtId'),
        TransactionEntry(:final shoppingListId?) => context.push(
          '/bazar-list/$shoppingListId',
        ),
        _ => context.push('/transaction', extra: entry),
      },
      leading: IconBadge(
        icon: isTransfer
            ? LucideIcons.arrowLeftRight
            : isReturn
            ? LucideIcons.undo2
            : entry.type.isDebt
            ? LucideIcons.handshake
            : categoryIcon(entry.categoryIconKey),
      ),
      title: Text(
        isTransfer
            ? 'Transfer'.tr
            : isReturn
            ? entry.type.label
            : entry.person ?? (entry.categoryName ?? 'Other'.tr).trName,
      ),
      subtitle: Text(
        [
          if (showSpace) ?entry.spaceName?.trName,
          account,
          if (entry.note.isNotEmpty) entry.note.trName,
        ].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      trailing: Text(
        Money.format(signedMinor(entry), showSign: isIncome),
        style: theme.textTheme.titleSmall?.copyWith(
          color: isIncome ? scheme.primary : scheme.onSurface,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
