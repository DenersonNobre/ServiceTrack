import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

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
  }

  final SqliteProvider? database;
  final GlobalKey<NavigatorState>? navigatorKey;
  final AppServices _services;
  final AppController? controller;

  /// Router instance shared with the application controller and pages.
  final KortexRouter router;

  @override
  CoreProviders get coreProviders => [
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
  List<IKortexModule> get modules => const [];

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
