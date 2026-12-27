import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../features/accounts/presentation/accounts_page.dart';
import '../features/bills/presentation/bills_page.dart';
import '../features/budgets/presentation/budgets_page.dart';
import '../features/debts/presentation/debt_detail_page.dart';
import '../features/debts/presentation/debt_form_page.dart';
import '../features/debts/presentation/debts_page.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/goals/presentation/goals_page.dart';
import '../features/reports/presentation/report_page.dart';
import '../features/settings/presentation/privacy_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/update/update_sheet.dart';
import '../features/shopping/presentation/shopping_list_page.dart';
import '../features/shopping/presentation/shopping_page.dart';
import '../features/shopping/presentation/space_page.dart';
import '../features/transactions/domain/transaction_entry.dart';
import '../features/transactions/presentation/transaction_form_page.dart';
import '../features/transactions/presentation/transactions_page.dart';
import '../core/l10n/l10n.dart';
import '../core/widgets/clear_glass.dart';
import '../core/widgets/motion.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>();
  StatefulShellBranch branch(String path, Widget page) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => page)],
  );
  final router = GoRouter(
    navigatorKey: rootKey,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => _AppShell(shell: shell),
        branches: [
          branch('/', const DashboardPage()),
          branch('/spaces', const ShoppingPage()),
          branch('/transactions', const TransactionsPage()),
          branch('/settings', const SettingsPage()),
        ],
      ),
      for (final (path, page) in [
        ('/accounts', const AccountsPage()),
        ('/transfer', const TransactionFormPage.transfer()),
        ('/bills', const BillsPage()),
        ('/goals', const GoalsPage()),
        ('/privacy', const PrivacyPage()),
      ])
        GoRoute(
          path: path,
          parentNavigatorKey: rootKey,
          builder: (_, _) => page,
        ),
      GoRoute(
        path: '/report',
        parentNavigatorKey: rootKey,
        builder: (_, state) => ReportPage(month: state.extra as DateTime?),
      ),
      GoRoute(
        path: '/space/:id',
        parentNavigatorKey: rootKey,
        builder: (_, state) => SpacePage(id: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'add',
            parentNavigatorKey: rootKey,
            builder: (_, state) => TransactionFormPage(
              spaceId: state.pathParameters['id'],
              startWithIncome: state.extra == true,
            ),
          ),
          GoRoute(
            path: 'return',
            parentNavigatorKey: rootKey,
            builder: (_, state) => TransactionFormPage(
              spaceId: state.pathParameters['id'],
              returnMinor: state.extra as int? ?? 0,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/bazar-list/:id',
        parentNavigatorKey: rootKey,
        builder: (_, state) =>
            ShoppingListPage(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/budgets',
        parentNavigatorKey: rootKey,
        builder: (_, _) => const BudgetsPage(),
      ),
      GoRoute(
        path: '/debts',
        parentNavigatorKey: rootKey,
        builder: (_, _) => const DebtsPage(),
        routes: [
          GoRoute(
            path: 'new',
            parentNavigatorKey: rootKey,
            builder: (_, _) => const DebtFormPage(),
          ),
          GoRoute(
            path: ':id',
            parentNavigatorKey: rootKey,
            builder: (_, state) =>
                DebtDetailPage(id: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/transaction',
        parentNavigatorKey: rootKey,
        builder: (_, state) =>
            TransactionFormPage(existing: state.extra as TransactionEntry?),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _AppShell extends StatelessWidget {
  const _AppShell({required this.shell});

  final StatefulNavigationShell shell;
  static const _height = 66.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget item(int index, String label, IconData icon) => Expanded(
      child: _NavItem(
        label: label,
        icon: icon,
        isSelected: shell.currentIndex == index,
        onTap: () =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
      ),
    );
    return Scaffold(
      // Pages scroll under the floating menu.
      extendBody: true,
      body: UpdatePrompt(
        child: _TabFade(index: shell.currentIndex, child: shell),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ClearGlass(
            radius: _height / 2,
            child: SizedBox(
              height: _height,
              child: Stack(
                children: [
                  AnimatedAlign(
                    duration: motion(context, 280),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment(shell.currentIndex * 2 / 3 - 1, 0),
                    child: FractionallySizedBox(
                      widthFactor: 1 / 4,
                      heightFactor: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(_height / 2),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      item(0, 'Home'.tr, LucideIcons.house),
                      item(1, 'Spaces'.tr, LucideIcons.layoutGrid),
                      item(2, 'Activity'.tr, LucideIcons.receiptText),
                      item(3, 'Settings'.tr, LucideIcons.settings),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabFade extends StatefulWidget {
  const _TabFade({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<_TabFade>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, value: 1);
  late final _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );

  @override
  void didUpdateWidget(_TabFade old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _controller
      ..duration = motion(context, 180)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface;
    final halo = ClearGlass.halo(context);
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkResponse(
        onTap: onTap,
        // The moving capsule shows the tap.
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 4,
          children: [
            Icon(icon, size: 24, color: color, shadows: halo),
            Text(
              label,
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                shadows: halo,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
