import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'package:cordato/features/root/presentation/bloc/widget_sync_bloc.dart';
import 'package:cordato/features/root/presentation/bloc/widget_launch_bloc.dart';
import 'package:cordato/features/root/presentation/bloc/widget_launch_state.dart';
import 'package:cordato/features/root/presentation/mixins/app_widget_state_mixin.dart';

import 'package:cordato/features/core/presentation/themes/themes.dart';
import 'package:cordato/features/core/presentation/widgets/toast/toast_provider_widget.dart';

final class const AppWidget({
  super.key,
  required final GlobalKey<NavigatorState> navigatorKey,
  required final WidgetSyncBloc Function() widgetSyncBloc,
  required final WidgetLaunchBloc Function() widgetLaunchBloc,
}) extends StatefulWidget {
  @override
  State<AppWidget> createState() => _AppWidgetState();
}

final class _AppWidgetState extends State<AppWidget> with AppWidgetStateMixin {
  @override
  Widget build(BuildContext context) {
    final routerConfig = ModularApp.routerConfigOf(context);

    return BlocListener<WidgetLaunchBloc, WidgetLaunchState>(
      bloc: widgetLaunchBloc,
      listener: (_, state) => handleWidgetLaunch(state),
      child: MaterialApp.router(
        title: 'Cordato',
        themeMode: .system,
        theme: Themes.light,
        darkTheme: Themes.dark,
        routerConfig: routerConfig,
        locale: const Locale('pt', 'BR'),
        debugShowCheckedModeBanner: kDebugMode,
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => ToastProviderWidget(
          child: ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
