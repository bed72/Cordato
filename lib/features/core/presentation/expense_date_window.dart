abstract interface class IExpenseCalendar {
  ExpenseDateWindow windowFor({required DateTime today, DateTime? date});
}

final class ExpenseCalendar implements IExpenseCalendar {
  const ExpenseCalendar();

  @override
  ExpenseDateWindow windowFor({required DateTime today, DateTime? date}) =>
      ExpenseDateWindow(today, date: date);
}

final class ExpenseDateWindow(DateTime today, {DateTime? date}) {
  static const _side = 5;

  final _today = DateTime(today.year, today.month, today.day);
  final _saved = date == null ? null : DateTime(date.year, date.month);

  DateTime get current => DateTime(_today.year, _today.month);
  DateTime get lastDay => DateTime(lastMonth.year, lastMonth.month + 1, 0);

  DateTime get firstDay {
    final first = DateTime(_today.year, _today.month - _side);
    final saved = _saved;

    return saved != null && saved.isBefore(first) ? saved : first;
  }

  DateTime get lastMonth {
    final last = DateTime(_today.year, _today.month + _side);
    final saved = _saved;

    return saved != null && saved.isAfter(last) ? saved : last;
  }

  DateTime clamp(DateTime date) {
    final month = DateTime(date.year, date.month);
    if (month.isBefore(firstDay)) return firstDay;
    if (month.isAfter(lastMonth)) return lastMonth;

    return month;
  }

  DateTime initial(DateTime? selectedMonth) {
    final month = clamp(selectedMonth ?? current);

    return month == current ? _today : month;
  }
}
