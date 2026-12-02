import 'package:material_ui/material_ui.dart';

import 'package:cordato/features/core/presentation/themes/radius_theme.dart';
import 'package:cordato/features/core/presentation/navigation/route_pane_scope.dart';

import 'package:cordato/features/core/presentation/widgets/toast/toast.dart';
import 'package:cordato/features/core/presentation/widgets/toast/toast_notifier.dart';
import 'package:cordato/features/core/presentation/widgets/toast/toast_provider_widget.dart';

extension BuildContextCommonExtension on BuildContext {
  double get height => MediaQuery.of(this).size.height;

  bool get isDark => Theme.of(this).brightness == .dark;

  bool get isContextPane => RoutePaneScope.of(this)?.isContextPane ?? false;

  bool get sheetUsesRightPane =>
      RoutePaneScope.of(this)?.sheetUsesRightPane ?? false;

  String? get activePageName => RoutePaneScope.of(this)?.activePageName;

  ColorScheme get colors => Theme.of(this).colorScheme;

  TargetPlatform get platform => Theme.of(this).platform;

  TextTheme get typography => Theme.of(this).textTheme;
  CornerRadiusToken get radius =>
      Theme.of(this).extension<CornerRadiusToken>()!;

  ToastNotifier get toast => ToastProviderWidget.of(this);

  void dismissKeyboard() => FocusScope.of(this).unfocus();

  void showToast({
    required String title,
    Duration? duration,
    String? description,
    ToastAction? action,
    ToastVariant variant = .info,
  }) => toast.show(
    title: title,
    action: action,
    variant: variant,
    duration: duration,
    description: description,
  );
}
