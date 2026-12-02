import 'package:flutter_test/flutter_test.dart';

import 'package:cordato/features/core/presentation/expense_date_window.dart';

void main() {
  test('January includes August through June, regardless of selection', () {
    final window = ExpenseDateWindow(DateTime(2026, 1, 17, 12));

    expect(window.firstDay, DateTime(2025, 8));
    expect(window.lastDay, DateTime(2026, 6, 30));
    expect(window.initial(DateTime(2026, 2)), DateTime(2026, 2));
    expect(window.initial(DateTime(2025, 7)), DateTime(2025, 8));
    expect(window.initial(DateTime(2026, 7)), DateTime(2026, 6));
  });

  test('the current month and entry without a month both default to today', () {
    final window = ExpenseDateWindow(DateTime(2026, 1, 17, 12));

    expect(window.initial(null), DateTime(2026, 1, 17));
    expect(window.initial(DateTime(2026, 1)), DateTime(2026, 1, 17));
  });

  test('includes the last day of the final month in a leap year', () {
    final window = ExpenseDateWindow(DateTime(2023, 9));

    expect(window.lastMonth, DateTime(2024, 2));
    expect(window.lastDay, DateTime(2024, 2, 29));
  });

  test('an older saved date extends only the first boundary', () {
    final window = const ExpenseCalendar().windowFor(
      today: DateTime(2026, 1),
      date: DateTime(2025, 7, 16),
    );

    expect(window.firstDay, DateTime(2025, 7));
    expect(window.lastDay, DateTime(2026, 6, 30));
  });

  test('a future saved date extends through the end of its month', () {
    final window = const ExpenseCalendar().windowFor(
      today: DateTime(2026, 1),
      date: DateTime(2026, 7, 16),
    );

    expect(window.firstDay, DateTime(2025, 8));
    expect(window.lastDay, DateTime(2026, 7, 31));
  });
}
