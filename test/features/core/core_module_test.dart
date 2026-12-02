import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:cordato/features/core/core_module.dart';
import 'package:cordato/features/core/infrastructure/clients/database/database_client.dart';
import 'package:cordato/features/core/infrastructure/clients/widget_client.dart';
import 'package:cordato/features/core/infrastructure/clients/share/share_client.dart';
import 'package:cordato/features/core/presentation/expense_date_window.dart';
import 'package:cordato/features/core/presentation/formatters/date_formatter.dart';
import 'package:cordato/features/core/presentation/formatters/money_formatter.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  late ModularBootstrap boot;

  setUp(() {
    boot = bootstrapModule(coreModule);
  });

  tearDown(() {
    boot.injector.dispose();
  });

  test('formatters resolve as shared capabilities without feature routes', () {
    final money = boot.injector.get<IMoneyFormatter>();
    final date = boot.injector.get<IDateFormatter>();

    expect(boot.injector.get<IMoneyFormatter>(), same(money));
    expect(boot.injector.get<IDateFormatter>(), same(date));
    expect(boot.routes.routes, isEmpty);
  });

  test('native widget client resolves before any feature route', () {
    final client = boot.injector.get<IWidgetClient>();

    expect(client, isA<WidgetClient>());
    expect(boot.injector.get<IWidgetClient>(), same(client));
  });

  test('the shared expense calendar uses the date of each request', () {
    final calendar = boot.injector.get<IExpenseCalendar>();

    expect(boot.injector.get<IExpenseCalendar>(), same(calendar));
    expect(
      calendar.windowFor(today: DateTime(2026, 1)).lastMonth,
      DateTime(2026, 6),
    );
    expect(
      calendar.windowFor(today: DateTime(2026, 2)).lastMonth,
      DateTime(2026, 7),
    );
  });

  test(
    'sharing resolves lazily as a shared capability without platform calls',
    () {
      final client = boot.injector.get<IShareClient>();

      expect(client, isA<ShareClient>());
      expect(boot.injector.get<IShareClient>(), same(client));
    },
  );

  test(
    'database resolves as a shared lazy client without opening storage',
    () async {
      final database = boot.injector.get<DatabaseClient>();

      try {
        expect(boot.injector.get<DatabaseClient>(), same(database));
        expect(boot.routes.routes, isEmpty);
      } finally {
        await database.close();
      }
    },
  );
}
