import 'package:material_ui/material_ui.dart';

import 'package:cordato/features/core/presentation/extensions/context_extension.dart';
import 'package:cordato/features/core/presentation/navigation/route_pane_layout.dart';
import 'package:cordato/features/core/presentation/widgets/bottom_sheets/bottom_sheet_scaffold_widget.dart';

Future<T?> showBottomSheetWidget<T>({
  required BuildContext context,
  required Widget child,
  String? title,
  String? subtitle,
  bool enableDrag = true,
  double topMargin = 32.0,
  bool useSafeArea = true,
  bool isDismissible = true,
  bool useRootNavigator = true,
  EdgeInsetsGeometry? contentPadding,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final localizations = MaterialLocalizations.of(context);

  return navigator.push(
    _PaneBottomSheetRoute<T>(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      usesRightPane: context.sheetUsesRightPane,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      barrierLabel: localizations.scrimLabel,
      barrierOnTapHint: localizations.scrimOnTapHint(
        localizations.bottomSheetLabel,
      ),
      modalBarrierColor: Theme.of(context).bottomSheetTheme.modalBarrierColor,
      enableDrag: enableDrag,
      useSafeArea: useSafeArea,
      isDismissible: isDismissible,
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: context.height - topMargin),
        child: BottomSheetScaffoldWidget(
          title: title,
          subtitle: subtitle,
          contentPadding: contentPadding,
          child: child,
        ),
      ),
    ),
  );
}

final class _PaneBottomSheetRoute<T>({
  required final bool usesRightPane,
  required super.builder,
  required super.capturedThemes,
  required super.barrierLabel,
  required super.barrierOnTapHint,
  required super.modalBarrierColor,
  required super.enableDrag,
  required super.useSafeArea,
  required super.isDismissible,
  required super.isScrollControlled,
  required super.backgroundColor,
}) extends ModalBottomSheetRoute<T> {
  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final media = MediaQuery.of(context);
    final layout = usesRightPane ? RoutePaneLayout.split(media) : null;
    final bounds = layout?.right ?? (Offset.zero & media.size);

    return Padding(
      padding: EdgeInsets.only(left: bounds.left),
      child: MediaQuery(
        data: RoutePaneLayout.mediaFor(media, bounds),
        child: Builder(
          builder: (context) =>
              super.buildPage(context, animation, secondaryAnimation),
        ),
      ),
    );
  }
}
