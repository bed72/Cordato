import 'package:material_ui/material_ui.dart';

enum RoutePane { current, previous, hidden }

final class RoutePaneObserver extends NavigatorObserver with ChangeNotifier {
  final List<Route<dynamic>> _screens = [];

  RoutePane paneOf(Route<dynamic> route) {
    if (_screens.isNotEmpty && identical(_screens.last, route)) return .current;

    return _screens.length > 1 &&
            identical(_screens[_screens.length - 2], route)
        ? .previous
        : .hidden;
  }

  bool get hasPage => _screens.isNotEmpty;
  bool get hasPreviousPage => _screens.length > 1;
  String? get currentPageName => _screens.lastOrNull?.settings.name;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route.settings is Page) {
      _screens.add(route);

      notifyListeners();
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    didRemove(route, previousRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_screens.remove(route)) notifyListeners();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute == null) return;

    final index = _screens.indexOf(oldRoute);
    if (index == -1) return;

    newRoute != null && newRoute.settings is Page
        ? _screens[index] = newRoute
        : _screens.removeAt(index);

    notifyListeners();
  }
}
