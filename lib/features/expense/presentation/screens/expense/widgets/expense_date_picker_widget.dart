import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import 'package:cordato/features/core/presentation/expense_date_window.dart';
import 'package:cordato/features/core/presentation/extensions/context_extension.dart';
import 'package:cordato/features/core/presentation/widgets/buttons/elevated_button_widget.dart';

final class const ExpenseDatePickerWidget({
  super.key,
  required final DateTime date,
  required final ExpenseDateWindow dateWindow,
}) extends StatefulWidget {
  @override
  State<ExpenseDatePickerWidget> createState() =>
      _ExpenseDatePickerWidgetState();
}

final class _ExpenseDatePickerWidgetState
    extends State<ExpenseDatePickerWidget> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final window = widget.dateWindow;
    final date = DateUtils.dateOnly(widget.date);
    _selectedDate =
        date.isBefore(window.firstDay) || date.isAfter(window.lastDay)
        ? window.initial(date)
        : date;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      left: false,
      right: false,
      child: SizedBox(
        height: 424.0,
        child: Column(
          spacing: 16.0,
          children: [
            Expanded(
              child: SfDateRangePicker(
                view: .month,
                selectionMode: .single,
                showNavigationArrow: true,
                selectionShape: .rectangle,
                initialDisplayDate: _selectedDate,
                initialSelectedDate: _selectedDate,
                maxDate: widget.dateWindow.lastDay,
                minDate: widget.dateWindow.firstDay,
                selectionColor: context.colors.primary,
                backgroundColor: context.colors.surface,
                todayHighlightColor: context.colors.primary,
                selectionTextStyle: context.typography.bodyMedium?.copyWith(
                  color: context.colors.onPrimary,
                ),
                headerStyle: DateRangePickerHeaderStyle(
                  backgroundColor: context.colors.surface,
                  textStyle: context.typography.titleMedium?.copyWith(
                    fontWeight: .w600,
                    color: context.colors.onSurface,
                  ),
                ),
                monthCellStyle: DateRangePickerMonthCellStyle(
                  textStyle: context.typography.bodyMedium?.copyWith(
                    color: context.colors.onSurface,
                  ),
                  todayTextStyle: context.typography.bodyMedium?.copyWith(
                    color: context.colors.primary,
                  ),
                  leadingDatesTextStyle: context.typography.bodyMedium
                      ?.copyWith(
                        color: context.colors.onSurfaceVariant.withValues(
                          alpha: .7,
                        ),
                      ),
                  trailingDatesTextStyle: context.typography.bodyMedium
                      ?.copyWith(
                        color: context.colors.onSurfaceVariant.withValues(
                          alpha: .7,
                        ),
                      ),
                ),
                monthViewSettings: DateRangePickerMonthViewSettings(
                  firstDayOfWeek: 1,
                  showTrailingAndLeadingDates: true,
                  viewHeaderStyle: DateRangePickerViewHeaderStyle(
                    textStyle: context.typography.labelMedium?.copyWith(
                      fontWeight: .w600,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                onSelectionChanged: _selectDate,
              ),
            ),
            SizedBox(
              width: .infinity,
              child: ElevatedButtonWidget(label: 'Selecionar', onTap: _confirm),
            ),
          ],
        ),
      ),
    );
  }

  void _selectDate(DateRangePickerSelectionChangedArgs arguments) {
    final value = arguments.value;
    if (value is! DateTime) return;

    setState(() => _selectedDate = DateUtils.dateOnly(value));
  }

  void _confirm() => Navigator.pop(context, _selectedDate);
}
