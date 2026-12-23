import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/cards.dart';
import '../../transactions/domain/transaction_entry.dart';
import '../data/excel_report.dart';
import '../data/pdf_report.dart';
import '../domain/month_report.dart';
import 'charts.dart';
import '../../../core/l10n/l10n.dart';

class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({super.key, this.month});

  final DateTime? month;

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  final _current = DateTime(DateTime.now().year, DateTime.now().month);
  late var _month = widget.month ?? _current;

  /// Last month shown in the trend chart.
  late var _windowEnd = _current;
  bool _busy = false;

  void _select(DateTime month) => setState(() {
    _month = month;
    final start = DateTime(_windowEnd.year, _windowEnd.month - trendMonths + 1);
    if (month.isBefore(start)) {
      _windowEnd = DateTime(month.year, month.month + trendMonths - 1);
    } else if (month.isAfter(_windowEnd)) {
      _windowEnd = month;
    }
  });

  Future<void> _share(
    String extension,
    String mimeType,
    Future<Uint8List> Function() build,
  ) async {
    setState(() => _busy = true);
    try {
      final folder = await getTemporaryDirectory();
      final name = 'Hisabro-${DateFormat('yyyy-MM').format(_month)}.$extension';
      final file = File(p.join(folder.path, name));
      await file.writeAsBytes(await build(), flush: true);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path, mimeType: mimeType)]),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not make the file. Try again.'.tr)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Report'.tr)),
    body: SafeArea(
      child: AsyncView(
        value: ref.watch(transactionsProvider),
        onRetry: () => ref.invalidate(transactionsProvider),
        builder: _content,
      ),
    ),
  );

  Widget _content(List<TransactionEntry> all) {
    final theme = Theme.of(context);
    final trend = recentMonths(_windowEnd, all);
    final report = trend.firstWhere((r) => r.month == _month);
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month'.tr,
              icon: const Icon(LucideIcons.chevronLeft),
              onPressed: () => _select(DateTime(_month.year, _month.month - 1)),
            ),
            Expanded(
              child: Text(
                formatDate('MMMM yyyy', _month),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Next month'.tr,
              icon: const Icon(LucideIcons.chevronRight),
              onPressed: _month.isBefore(_current)
                  ? () => _select(DateTime(_month.year, _month.month + 1))
                  : null,
            ),
          ],
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(Insets.md),
            children: [
              PaddedCard(
                child: Row(
                  children: [
                    for (final (label, minor) in [
                      ('Income', report.incomeMinor),
                      ('Spent', report.expenseMinor),
                      ('Left', report.netMinor),
                    ])
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label.tr, style: theme.textTheme.bodySmall),
                            FittedBox(
                              child: Text(
                                Money.format(minor),
                                key: Key('report-$label'),
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: Insets.sm),
              PaddedCard(
                child: TrendChart(
                  months: trend,
                  selected: _month,
                  onSelect: _select,
                ),
              ),
              const SizedBox(height: Insets.sm),
              PaddedCard(
                child: SpendBars(
                  title: 'Spending by category'.tr,
                  spends: report.categories,
                  total: report.expenseMinor,
                  empty: 'Nothing spent this month.'.tr,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(Insets.md),
          child: Row(
            spacing: Insets.sm,
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _share(
                          'pdf',
                          'application/pdf',
                          () => buildPdfReport(report),
                        ),
                  icon: const Icon(LucideIcons.fileText),
                  label: const Text('PDF'),
                ),
              ),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _share(
                          'xlsx',
                          'application/vnd.openxmlformats-officedocument'
                              '.spreadsheetml.sheet',
                          () async => buildExcelReport(report),
                        ),
                  icon: const Icon(LucideIcons.sheet),
                  label: const Text('Excel'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
