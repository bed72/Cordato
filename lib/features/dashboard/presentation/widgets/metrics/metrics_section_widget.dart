import 'package:material_ui/material_ui.dart';

import 'package:cordato/features/core/presentation/formatters/money_formatter.dart';
import 'package:cordato/features/core/presentation/extensions/context_extension.dart';

import 'package:cordato/features/metrics/domain/entities/expense_metrics_entity.dart';
import 'package:cordato/features/metrics/presentation/widgets/expense_metrics_carousel_widget.dart';
import 'package:cordato/features/metrics/presentation/widgets/expense_metrics_skeleton_widget.dart';
import 'package:cordato/features/metrics/presentation/extensions/expense_metrics_categories_extension.dart';

import 'package:cordato/features/dashboard/presentation/widgets/metrics/animated_expense_total_widget.dart';
import 'package:cordato/features/dashboard/presentation/widgets/metrics/mixins/metrics_section_state_mixin.dart';

final class const MetricsSectionWidget({
  super.key,
  required final ExpenseMetricsEntity? metrics,
  required final IMoneyFormatter moneyFormatter,
}) extends StatefulWidget {
  @override
  State<MetricsSectionWidget> createState() => _MetricsSectionWidgetState();
}

final class _MetricsSectionWidgetState extends State<MetricsSectionWidget>
    with MetricsSectionStateMixin {
  @override
  Widget build(BuildContext context) {
    final metrics = widget.metrics;
    final pages = metrics?.categories?.cardPages ?? [];

    return Padding(
      padding: const .only(top: 8.0, bottom: 20.0),
      child: Column(
        spacing: 12.0,
        crossAxisAlignment: .start,
        children: [
          Padding(
            padding: const .symmetric(horizontal: 16.0),
            child: AnimatedExpenseTotalWidget(
              key: ObjectKey(metrics),
              isLoading: metrics == null,
              cents: displayedTotalCents,
              formatter: widget.moneyFormatter,
            ),
          ),
          switch ((metrics?.total, pages)) {
            (null, _) => const Padding(
              padding: .symmetric(horizontal: 16.0),
              child: ExpenseMetricsSkeletonWidget(showTotal: false),
            ),
            (0, _) => const _MetricsMessageWidget(
              message: 'Nenhuma despesa registrada neste período.',
            ),
            (_, []) => const _MetricsMessageWidget(
              message: 'A distribuição por categoria não está disponível.',
            ),
            (_, final pages) => LayoutBuilder(
              builder: (context, constraints) {
                final isWide = ExpenseMetricsCarouselWidget.supportsWideLayout(
                  context,
                  constraints.maxWidth,
                );
                return ExpenseMetricsCarouselWidget(
                  key: ValueKey((metrics, isWide)),
                  pages: isWide ? pages.wideCardPages : pages,
                  isWide: isWide,
                  moneyFormatter: widget.moneyFormatter,
                  period: metricsPeriod,
                  onExpensesChanged: expensesChangedCallback(),
                );
              },
            ),
          },
        ],
      ),
    );
  }
}

final class const _MetricsMessageWidget({required final String message})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const .symmetric(vertical: 12.0, horizontal: 16.0),
    child: Text(
      message,
      style: context.typography.bodyMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}
