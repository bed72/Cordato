import 'package:material_ui/material_ui.dart';

final class const RoutePaneScope({
  super.key,
  required final bool isContextPane,
  required final String? activePageName,
  required final bool sheetUsesRightPane,
  required super.child,
}) extends InheritedWidget {
  static RoutePaneScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RoutePaneScope>();

  @override
  bool updateShouldNotify(RoutePaneScope oldWidget) =>
      isContextPane != oldWidget.isContextPane ||
      sheetUsesRightPane != oldWidget.sheetUsesRightPane ||
      activePageName != oldWidget.activePageName;
}
