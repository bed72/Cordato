import 'package:cordato/features/user/domain/entities/user_entity.dart';
import 'package:cordato/features/core/domain/entities/errors_entity.dart';
import 'package:cordato/features/core/presentation/expense_date_window.dart';
import 'package:cordato/features/expense/domain/entities/expense_page_entity.dart';
import 'package:cordato/features/metrics/domain/entities/expense_metrics_entity.dart';
import 'package:cordato/features/dashboard/presentation/enums/dashboard_phase_enum.dart';

final class DashboardState({
  required final ExpenseDateWindow _dateWindow,
  final UserEntity? user,
  final DateTime? _selectedMonth,
  final ExpensePageEntity? expenses,
  final ErrorsEntity? financialError,
  final ExpenseMetricsEntity? metrics,
  final bool hasNoExpenseHistory = false,
  final DashboardPhaseEnum phase = .loading,
}) {
  bool get canRetry => phase == .failure;
  bool get canRefresh => phase == .ready;
  bool get isLoading => phase == .loading;
  bool get hasFinancialError => phase == .failure;
  DateTime get currentMonth => _dateWindow.current;
  DateTime get selectedMonth => _selectedMonth ?? currentMonth;
  bool get canGoForward =>
      phase == .ready && selectedMonth.isBefore(_dateWindow.lastMonth);
  bool get canGoBack =>
      phase == .ready && selectedMonth.isAfter(_dateWindow.firstDay);
  bool get isEmpty =>
      phase == .ready && expenses?.items.isEmpty == true && metrics?.total == 0;
}
