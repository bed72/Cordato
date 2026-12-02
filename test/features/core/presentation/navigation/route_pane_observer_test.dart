import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cordato/features/core/presentation/navigation/route_pane_observer.dart';

void main() {
  late RoutePaneObserver observer;

  setUp(() => observer = RoutePaneObserver());
  tearDown(() => observer.dispose());

  test('each push uses the immediate predecessor and back restores it', () {
    final dashboard = _route('/dashboard');
    final settings = _route('/settings');
    final profile = _route('/user');
    final editProfile = _route('/user/edit');

    observer.didPush(dashboard, null);
    expect(observer.hasPreviousPage, isFalse);
    expect(observer.paneOf(dashboard), RoutePane.current);

    observer.didPush(settings, dashboard);
    observer.didPush(profile, settings);
    observer.didPush(editProfile, profile);

    expect(observer.paneOf(dashboard), RoutePane.hidden);
    expect(observer.paneOf(settings), RoutePane.hidden);
    expect(observer.paneOf(profile), RoutePane.previous);
    expect(observer.paneOf(editProfile), RoutePane.current);
    expect(observer.currentPageName, '/user/edit');

    observer.didPop(editProfile, profile);

    expect(observer.paneOf(settings), RoutePane.previous);
    expect(observer.paneOf(profile), RoutePane.current);
    expect(observer.paneOf(editProfile), RoutePane.hidden);
    expect(observer.currentPageName, '/user');
  });

  test(
    'creation and editing can share a path without sharing a pane identity',
    () {
      final dashboard = _route('/dashboard');
      final creation = _route('/expense');
      final expenses = _route('/expenses');
      final editing = _route('/expense');

      observer.didPush(dashboard, null);
      observer.didPush(creation, dashboard);
      expect(observer.paneOf(dashboard), RoutePane.previous);
      expect(observer.paneOf(creation), RoutePane.current);

      observer.didPop(creation, dashboard);
      observer.didPush(expenses, dashboard);
      observer.didPush(editing, expenses);

      expect(observer.paneOf(expenses), RoutePane.previous);
      expect(observer.paneOf(editing), RoutePane.current);
      expect(observer.paneOf(creation), RoutePane.hidden);
    },
  );

  test('imperative overlays never occupy a pane or change its predecessor', () {
    final dashboard = _route('/dashboard');
    final expense = _route('/expense');
    final sheet = RawDialogRoute<void>(
      pageBuilder: (_, _, _) => const SizedBox.shrink(),
    );

    observer.didPush(dashboard, null);
    observer.didPush(expense, dashboard);
    observer.didPush(sheet, expense);

    expect(observer.paneOf(sheet), RoutePane.hidden);
    expect(observer.paneOf(dashboard), RoutePane.previous);
    expect(observer.paneOf(expense), RoutePane.current);

    observer.didPop(sheet, expense);

    expect(observer.paneOf(expense), RoutePane.current);
  });

  test('replacements and removals clear stale predecessors', () {
    final dashboard = _route('/dashboard');
    final settings = _route('/settings');
    final help = _route('/information/help');

    observer.didPush(dashboard, null);
    observer.didPush(settings, dashboard);
    observer.didReplace(newRoute: help, oldRoute: settings);

    expect(observer.paneOf(settings), RoutePane.hidden);
    expect(observer.paneOf(help), RoutePane.current);
    expect(observer.paneOf(dashboard), RoutePane.previous);

    observer.didRemove(dashboard, null);

    expect(observer.hasPreviousPage, isFalse);
    expect(observer.paneOf(help), RoutePane.current);
  });
}

Route<void> _route(String path) {
  final page = MaterialPage<void>(name: path, child: const SizedBox.shrink());

  return MaterialPageRoute<void>(settings: page, builder: (_) => page.child);
}
