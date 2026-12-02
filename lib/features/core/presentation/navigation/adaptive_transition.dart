import 'package:material_ui/material_ui.dart';
import 'package:flutter_modular/flutter_modular.dart' show PageTransition;

import 'package:cordato/features/core/presentation/navigation/route_pane_scope.dart';
import 'package:cordato/features/core/presentation/navigation/route_pane_layout.dart';
import 'package:cordato/features/core/presentation/navigation/route_pane_observer.dart';

final class const AdaptiveTransition({final String? name})
    extends PageTransition {
  @override
  Page<void> buildPage(LocalKey key, Widget child) =>
      _AdaptivePage(key: key, name: name, child: child);
}

final class const _AdaptivePage({
  required super.key,
  required super.name,
  required final Widget child,
}) extends Page<void> {
  @override
  Route<void> createRoute(BuildContext context) => PageRouteBuilder<void>(
    settings: this,
    opaque: false,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (context, animation, _) {
      final page = ModalRoute.settingsOf(context) as _AdaptivePage;
      final observer = Navigator.of(context).widget.observers
          .whereType<RoutePaneObserver>()
          .firstOrNull;

      return observer == null
          ? page.child
          : _RoutePaneWidget(
              observer: observer,
              animation: animation,
              child: page.child,
            );
    },
  );
}

final class const _RoutePaneWidget({
  required final RoutePaneObserver observer,
  required final Animation<double> animation,
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)!;
    final media = MediaQuery.of(context);
    final reduceMotion = media.disableAnimations || media.reduceMotion;

    return ListenableBuilder(
      listenable: Listenable.merge([observer, animation]),
      child: child,
      builder: (context, page) {
        final pane = observer.paneOf(route);
        final isLeaving =
            !reduceMotion && pane == .hidden && animation.status == .reverse;
        final layout =
            (observer.hasPreviousPage || (isLeaving && observer.hasPage))
            ? RoutePaneLayout.split(media)
            : null;
        final isCurrent = pane == .current;
        final isContextPane = pane == .previous && layout != null;
        final isVisible = isCurrent || isContextPane || isLeaving;
        final bounds = switch (layout) {
          final layout? when isContextPane => layout.left,
          final layout? when isCurrent || isLeaving => layout.right,
          _ => Offset.zero & media.size,
        };
        final progress = reduceMotion || isContextPane
            ? 1.0
            : Curves.easeOutCubic.transform(animation.value);

        return Offstage(
          offstage: !isVisible,
          child: TickerMode(
            enabled: isVisible,
            child: ExcludeFocus(
              excluding: !isCurrent,
              child: ExcludeSemantics(
                excluding: !isCurrent,
                child: IgnorePointer(
                  ignoring: !isCurrent,
                  child: Stack(
                    fit: .expand,
                    children: [
                      Positioned.fromRect(
                        rect: bounds,
                        child: ClipRect(
                          child: Transform.translate(
                            offset: Offset(12.0 * (1.0 - progress), 0),
                            child: Opacity(
                              opacity: progress,
                              child: MediaQuery(
                                data: RoutePaneLayout.mediaFor(media, bounds),
                                child: RoutePaneScope(
                                  isContextPane: isContextPane,
                                  sheetUsesRightPane:
                                      isCurrent && observer.hasPreviousPage,
                                  activePageName: isContextPane
                                      ? observer.currentPageName
                                      : null,
                                  child: page!,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
