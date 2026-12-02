import 'package:material_ui/material_ui.dart';

import 'package:cordato/features/core/presentation/widgets/bounce_widget.dart';
import 'package:cordato/features/core/presentation/widgets/icons/icon_widget.dart';
import 'package:cordato/features/core/presentation/extensions/context_extension.dart';

final class const ExpensesFiltersWidget({
  super.key,
  final String? periodLabel,
  final String? categoryLabel,
  final VoidCallback? onRemovePeriod,
  final VoidCallback? onRemoveCategory,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: .horizontal,
      primary: false,
      padding: const .symmetric(horizontal: 16.0),
      child: Row(
        spacing: 8.0,
        children: [
          if (categoryLabel case final label?)
            _ExpenseFilterChipWidget(
              label: label,
              onDeleted: onRemoveCategory,
              removalLabel: 'Remover filtro de categoria: $label',
            ),
          if (periodLabel case final label?)
            _ExpenseFilterChipWidget(
              label: label,
              onDeleted: onRemovePeriod,
              removalLabel: 'Remover filtro de período: $label',
            ),
        ],
      ),
    );
  }
}

final class const _ExpenseFilterChipWidget({
  required final String label,
  required final String removalLabel,
  required final VoidCallback? onDeleted,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final foreground = onDeleted == null
        ? context.colors.onSurfaceVariant
        : context.colors.primary;

    final chip = InputChip(
      side: .none,
      onDeleted: onDeleted,
      visualDensity: .standard,
      deleteIconColor: foreground,
      isEnabled: onDeleted != null,
      materialTapTargetSize: .padded,
      deleteButtonTooltipMessage: removalLabel,
      disabledColor: context.colors.surfaceContainerHighest,
      deleteIcon: const IconWidget(icon: Icons.close, size: 18.0),
      backgroundColor: context.colors.primary.withValues(alpha: 0.15),
      shape: RoundedRectangleBorder(
        borderRadius: context.radius.cornerRadius050,
      ),
      label: DefaultTextStyle(
        softWrap: false,
        overflow: .visible,
        style:
            context.typography.labelLarge?.copyWith(color: foreground) ??
            TextStyle(color: foreground),
        child: Text(label),
      ),
    );

    return onDeleted == null ? chip : BounceWidget.withoutOnPress(child: chip);
  }
}
