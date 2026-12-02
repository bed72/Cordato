import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_modular/flutter_modular.dart' show ModularNavigationX;

import 'package:cordato/features/core/presentation/enums/route_enum.dart';
import 'package:cordato/features/core/presentation/formatters/date_formatter.dart';
import 'package:cordato/features/core/presentation/formatters/money_formatter.dart';
import 'package:cordato/features/core/presentation/extensions/context_extension.dart';
import 'package:cordato/features/core/presentation/widgets/buttons/text_button_widget.dart';

import 'package:cordato/features/dashboard/presentation/screens/bloc/dashboard_bloc.dart';
import 'package:cordato/features/dashboard/presentation/screens/bloc/dashboard_event.dart';
import 'package:cordato/features/dashboard/presentation/widgets/expenses/expenses_empty_widget.dart';

import 'package:cordato/features/expense/domain/entities/expense_entity.dart';
import 'package:cordato/features/expense/domain/entities/expense_page_entity.dart';

import 'package:cordato/features/expense/presentation/screens/expenses/widgets/expense_item_widget.dart';
import 'package:cordato/features/expense/presentation/screens/expenses/widgets/expenses_skeleton_widget.dart';

final class const ExpensesSectionWidget({
  super.key,
  required final int limit,
  required final ExpensePageEntity? page,
  required final IDateFormatter dateFormatter,
  required final IMoneyFormatter moneyFormatter,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = page?.items;
    final isContextPane = context.isContextPane;

    return _RecentExpensesContentWidget(
      onOpenExpenses: isContextPane || items == null || items.isEmpty
          ? null
          : () => _openExpenses(context),
      child: switch (items) {
        null => ExpensesSkeletonWidget(count: limit),
        [] => const ExpensesEmptyWidget(),
        final expenses => _RecentExpenseItemsWidget(
          expenses: expenses,
          limit: limit,
          dateFormatter: dateFormatter,
          moneyFormatter: moneyFormatter,
        ),
      },
    );
  }

  Future<void> _openExpenses(BuildContext context) async {
    if (ModalRoute.of(context)?.isCurrent == false) return;
    final bloc = context.read<DashboardBloc>();
    final month = bloc.state.selectedMonth;
    await context.pushNamed(
      RouteEnum.expenses.path,
      arguments: (
        from: DateTime(month.year, month.month),
        to: DateTime(month.year, month.month + 1, 0),
      ),
    );
    if (context.mounted &&
        !bloc.isClosed &&
        identical(context.read<DashboardBloc>(), bloc)) {
      bloc.add(DashboardExpensesChanged());
    }
  }
}

final class const _RecentExpensesContentWidget({
  required final VoidCallback? onOpenExpenses,
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    spacing: 8.0,
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    children: [
      Padding(
        padding: const .symmetric(horizontal: 16.0),
        child: Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Despesas recentes',
                  style: context.typography.titleMedium?.copyWith(
                    fontWeight: .w600,
                    color: context.colors.onSurface,
                  ),
                ),
              ),
            ),
            if (onOpenExpenses case final onTap?)
              TextButtonWidget(label: 'Ver tudo', onTap: onTap),
          ],
        ),
      ),
      child,
    ],
  );
}

final class const _RecentExpenseItemsWidget({
  required final List<ExpenseEntity> expenses,
  required final int limit,
  required final IDateFormatter dateFormatter,
  required final IMoneyFormatter moneyFormatter,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    children: [
      for (final expense in expenses.take(limit))
        ExpenseItemWidget(
          key: ValueKey(expense.id),
          category: expense.category,
          description: expense.description,
          formattedDate: dateFormatter.formatLongDate(expense.occurredOn),
          formattedValue: moneyFormatter.formatCents(expense.cents.cents),
        ),
    ],
  );
}
