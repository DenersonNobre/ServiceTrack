import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import '../modules/auth/auth_context.dart';
import '../modules/checklists/ui/checklists_routes.dart';
import '../modules/customers/ui/customers_routes.dart';
import '../modules/home/home_context.dart';
import '../modules/profile/ui/profile_routes.dart';
import '../modules/reports/ui/reports_routes.dart';
import '../modules/schedule/ui/schedule_routes.dart';
import '../modules/settings/ui/settings_routes.dart';
import '../modules/work_orders/ui/work_orders_routes.dart';
import 'app_controller.dart';
import 'app_services.dart';
import 'routes/app_router.dart';
import 'theme/app_theme.dart';

/// Root composition module for the standalone ServiceTrack application.
class AppModule implements IKortexAppModule {
  AppModule({
    this.database,
    AppServices? services,
    this.navigatorKey,
    AppController? controller,
    KortexRouter? router,
  }) : _services =
           controller?.services ??
           services ??
           AppServices.fromDatabase(database: database),
       controller = controller,
       router = router ?? controller?.router ?? AppRouter.createRouter() {
    if (controller != null &&
        router != null &&
        !identical(router, controller.router)) {
      throw ArgumentError.value(
        router,
        'router',
        'Deve ser a mesma instância usada pelo controller.',
      );
    }

    final db = _services.database;
    authContext = AuthContext.fromServices(_services);
    homeContext = db == null
        ? null
        : HomeContext.fromDatabase(
            db,
            documentCipher: _services.documentCipher,
          );
    appRouter = AppRouter(
      router: this.router,
      authContext: authContext,
      homeRoutes: homeContext,
      customersRoutes: db == null ? null : CustomersRoutes.fromDatabase(db),
      workOrdersRoutes: db == null
          ? null
          : WorkOrdersRoutes.fromDatabase(
              database: db,
              locationService: _services.locationService,
              documentCipher: _services.documentCipher,
            ),
      profileRoutes: db == null ? null : ProfileRoutes.standard(),
      checklistsRoutes: db == null ? null : ChecklistsRoutes.fromDatabase(db),
      settingsRoutes: db == null ? null : SettingsRoutes.fromDatabase(db),
      scheduleRoutes: db == null
          ? null
          : ScheduleRoutes.fromDatabase(
              db,
              documentCipher: _services.documentCipher,
            ),
      reportsRoutes: db == null
          ? null
          : ReportsRoutes.fromDatabase(
              database: db,
              documentCipher: _services.documentCipher,
            ),
    );
  }

  final SqliteProvider? database;
  final GlobalKey<NavigatorState>? navigatorKey;
  final AppServices _services;
  final AppController? controller;
  late final AuthContext authContext;
  late final HomeContext? homeContext;

  /// Router instance shared with the application controller and pages.
  final KortexRouter router;
  late final AppRouter appRouter;

  @override
  CoreProviders get coreProviders => [
    KortexProvider<AppRouter>.value(value: appRouter),
    KortexProvider<KortexRouter>.value(value: router),
    KortexProvider<AppServices>.value(value: _services),
    if (database ?? _services.database case final SqliteProvider db)
      KortexProvider<SqliteProvider>.value(value: db),
    KortexProvider<AppController>(
      create: (_) =>
          controller ??
          AppController(
            services: _services,
            navigatorKey: navigatorKey,
            router: router,
          ),
      dispose: (instance) {
        if (controller == null) {
          instance.dispose();
        }
      },
    ),
  ];

  @override
  List<IKortexModule> get modules => [
    authContext,
    if (homeContext case final HomeContext home) home,
  ];

  @override
  KortexProvider<T> bind<T extends Object>(
    T Function(IKortexScopeReader scope) create,
  ) => KortexProvider<T>(create: create);

  @override
  Widget buildApp(BuildContext context) {
    return KortexWatch(
      builder: (context, _) {
        final appController = context.watchKortex<AppController>();
        return MaterialApp.router(
          title: 'ServiceTrack',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: appController.themeMode.value,
          routerConfig: router.goRouter,
        );
      },
    );
  }
}
