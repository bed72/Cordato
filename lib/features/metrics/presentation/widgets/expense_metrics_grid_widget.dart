import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:cordato/features/core/presentation/formatters/money_formatter.dart';

import 'package:cordato/features/metrics/domain/entities/expense_category_metrics_entity.dart';
import 'package:cordato/features/metrics/presentation/widgets/expense_category_card_widget.dart';
import 'package:cordato/features/metrics/presentation/widgets/expense_metrics_tip_card_widget.dart';

final class const ExpenseMetricsGridWidget({
  super.key,
  required final IMoneyFormatter moneyFormatter,
  required final List<ExpenseCategoryMetricsEntity> categories,
  final double? upperHeight,
  final VoidCallback? onExpensesChanged,
  final ({DateTime from, DateTime to})? period,
  final bool isWide = false,
  final bool showCategoryTip = false,
}) extends StatelessWidget {
  static const double _spacing = 12.0;
  static const double _minimumWideCardWidth = 300.0;

  static bool supportsWideLayout(BuildContext context, double width) {
    final textScale = MediaQuery.textScalerOf(context).scale(16.0) / 16.0;
    return (width - _spacing) / 2 >=
        _minimumWideCardWidth * math.max(1.0, textScale);
  }

  bool get hasCategoryTip =>
      showCategoryTip &&
      (isWide ? categories.length.isOdd : categories.length == 1);

  List<List<Widget>> get _rows {
    final cards = [
      for (final (index, category) in categories.indexed)
        ExpenseCategoryCardWidget(
          compact: isWide || index == 0,
          period: period,
          highlighted: index == 0,
          illustrated: index == 1 && (isWide || categories.length == 2),
          formatter: moneyFormatter,
          category: category,
          onExpensesChanged: onExpensesChanged,
        ),
      if (hasCategoryTip) const ExpenseMetricsTipCardWidget(),
    ];

    if (isWide) {
      return [
        cards.take(2).toList(),
        if (cards.length > 2) cards.skip(2).toList(),
      ];
    }
    return [
      [cards.first],
      if (cards.length > 1) cards.skip(1).toList(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = _rows;
        final layout = _measureRows(context, constraints.maxWidth, rows);

        return Column(
          spacing: _spacing,
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            for (final (index, row) in rows.indexed)
              SizedBox(
                height: index == 0
                    ? math.max(layout.upperHeight, upperHeight ?? 0.0)
                    : layout.lowerHeight,
                child: Row(
                  spacing: _spacing,
                  crossAxisAlignment: .stretch,
                  children: [for (final card in row) Expanded(child: card)],
                ),
              ),
          ],
        );
      },
    );
  }

  ({double upperHeight, double lowerHeight}) buildLayout(
    BuildContext context,
    double width,
  ) => _measureRows(context, width, _rows);

  ({double upperHeight, double lowerHeight}) _measureRows(
    BuildContext context,
    double width,
    List<List<Widget>> rows,
  ) {
    final topHeight = _measureRow(context, width, rows.first);
    final bottomHeight = rows.length == 1
        ? 0.0
        : _measureRow(context, width, rows.last);
    return (
      upperHeight: topHeight,
      lowerHeight: !isWide && hasCategoryTip
          ? math.max(topHeight, bottomHeight)
          : bottomHeight,
    );
  }

  double _measureRow(BuildContext context, double width, List<Widget> row) {
    final cardWidth = row.length == 1 ? width : (width - _spacing) / 2;
    return row
        .map(
          (card) => switch (card) {
            ExpenseCategoryCardWidget() => card.buildHeightFor(
              context: context,
              width: cardWidth,
              highlighted: card.highlighted,
              category: card.category,
              formatter: card.formatter,
              illustrated: isWide && card.illustrated,
            ),
            ExpenseMetricsTipCardWidget() => card.buildHeightFor(
              context: context,
              width: cardWidth,
            ),
            _ => throw StateError(
              'Unsupported metrics card: ${card.runtimeType}',
            ),
          },
        )
        .reduce(math.max);
  }
}
