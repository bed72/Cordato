import 'package:cordato/features/metrics/domain/entities/expense_category_metrics_entity.dart';

extension ExpenseMetricsCategoriesExtension
    on List<ExpenseCategoryMetricsEntity> {
  List<List<ExpenseCategoryMetricsEntity>> get cardPages {
    final visible = indexed.where((entry) => entry.$2.total > 0).toList()
      ..sort((a, b) {
        final amountOrder = b.$2.total.compareTo(a.$2.total);
        return amountOrder == 0 ? a.$1.compareTo(b.$1) : amountOrder;
      });
    return [
      for (int start = 0; start < visible.length; start += 3)
        [for (final entry in visible.skip(start).take(3)) entry.$2],
    ];
  }
}

extension ExpenseMetricsPagesExtension
    on List<List<ExpenseCategoryMetricsEntity>> {
  List<List<ExpenseCategoryMetricsEntity>> get wideCardPages {
    final categories = expand((page) => page).toList();
    return [
      for (int start = 0; start < categories.length; start += 4)
        categories.skip(start).take(4).toList(),
    ];
  }

  bool showsCategoryTipAt(int index, {bool isWide = false}) =>
      isNotEmpty &&
      index == length - 1 &&
      (isWide
          ? this[index].length.isOdd
          : length > 1 && this[index].length == 1);
}
