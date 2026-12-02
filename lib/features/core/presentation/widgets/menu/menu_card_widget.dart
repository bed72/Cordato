import 'package:material_ui/material_ui.dart';

import 'package:cordato/features/core/presentation/extensions/context_extension.dart';

final class const MenuCardWidget({
  super.key,
  required final List<Widget> children,
  final Color? backgroundColor,
  final bool showDividers = true,
  final EdgeInsetsGeometry itemPadding = const .symmetric(horizontal: 16.0),
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: .antiAlias,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: context.radius.cornerRadius100,
        border: .all(color: context.colors.outlineVariant),
      ),
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            Padding(padding: itemPadding, child: child),
            if (showDividers && index < children.length - 1)
              Divider(height: 1.0, color: context.colors.outlineVariant),
          ],
        ],
      ),
    );
  }
}
