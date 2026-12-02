import 'package:material_ui/material_ui.dart';

import 'package:cordato/features/core/presentation/widgets/bounce_widget.dart';
import 'package:cordato/features/core/presentation/widgets/icons/icon_widget.dart';
import 'package:cordato/features/core/presentation/extensions/context_extension.dart';

final class const MenuItemWidget({
  super.key,
  required final String label,
  final double height = 56.0,
  final double spacing = 16.0,
  final bool showChevron = true,
  final double disabledOpacity = 1.0,
  final String? value,
  final bool? selected,
  final IconData? icon,
  final Widget? leading,
  final Widget? trailing,
  final String? description,
  final VoidCallback? onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final content = Opacity(
      opacity: onPressed == null ? disabledOpacity : 1.0,
      child: _MenuItemContentWidget(
        label: label,
        value: value,
        height: height,
        spacing: spacing,
        leading: leading,
        trailing: trailing,
        description: description,
        showChevron: showChevron,
        icon: icon,
      ),
    );

    return Semantics(
      label: description == null ? label : '$label, $description',
      value: value,
      button: true,
      selected: selected,
      enabled: onPressed != null,
      child: ExcludeSemantics(
        child: onPressed == null
            ? content
            : BounceWidget.withOnPress(onPress: onPressed, child: content),
      ),
    );
  }
}

final class const _MenuItemContentWidget({
  required final String label,
  required final double height,
  required final double spacing,
  required final bool showChevron,
  required final String? value,
  required final IconData? icon,
  required final Widget? leading,
  required final Widget? trailing,
  required final String? description,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final content = Row(
      spacing: spacing,
      children: [
        if (leading case final leading?)
          leading
        else if (icon case final icon?)
          IconWidget(
            icon: icon,
            size: 24.0,
            color: context.colors.onSurfaceVariant,
          ),
        _MenuItemLabelWidget(
          label: label,
          description: description,
          expand: value == null,
        ),
        if (value case final value?) _MenuItemValueWidget(value: value),
        ?trailing,
        if (showChevron)
          IconWidget(
            size: 24.0,
            icon: Icons.chevron_right,
            color: context.colors.onSurfaceVariant,
          ),
      ],
    );
    return description == null
        ? SizedBox(height: height, child: content)
        : ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: content,
          );
  }
}

final class const _MenuItemLabelWidget({
  required final bool expand,
  required final String label,
  required final String? description,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      maxLines: 1,
      overflow: .ellipsis,
      style: context.typography.bodyMedium?.copyWith(
        color: context.colors.onSurface,
      ),
    );

    final content = description == null
        ? text
        : Column(
            spacing: 4.0,
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              text,
              Text(
                description!,
                maxLines: 1,
                overflow: .ellipsis,
                style: context.typography.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          );
    return expand ? Expanded(child: content) : content;
  }
}

final class const _MenuItemValueWidget({required final String value})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Expanded(
    child: Text(
      value,
      maxLines: 1,
      textAlign: .end,
      overflow: .ellipsis,
      style: context.typography.bodyMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}
