import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import '../core/security/aes_gcm_document_at_rest_cipher.dart';
import '../core/security/document_at_rest_cipher_port.dart';
import '../modules/auth/data/biometric/.index.dart';
import '../modules/auth/data/credential_store/.index.dart';
import '../modules/auth/auth_context.dart';
import '../modules/auth/domain/ports/.index.dart';
import '../modules/checklists/data/checklist_answer_sqlite_repository.dart';
import '../modules/checklists/data/checklist_template_sqlite_repository.dart';
import '../modules/checklists/ui/checklists_routes.dart';
import '../modules/customers/ui/customers_routes.dart';
import '../modules/home/home_context.dart';
import '../modules/profile/ui/profile_routes.dart';
import '../modules/reports/ui/reports_routes.dart';
import '../modules/schedule/ui/schedule_routes.dart';
import '../modules/settings/ui/settings_routes.dart';
import '../modules/work_orders/ui/work_orders_routes.dart';
import '../modules/work_orders/data/geolocator_location_service.dart';
import '../modules/work_orders/domain/ports/location_service_port.dart';
import 'adapters/checklist_proof_adapter.dart';
import 'app_controller.dart';
import 'routes/app_router.dart';
import 'theme/app_theme.dart';

const Object _useDefaultDocumentCipher = Object();

/// Root composition module for the standalone ServiceTrack application.
class AppModule implements IKortexAppModule {
  /// Composes module routes with the app.
  ///
  /// An injected [router] (or `controller.router`) must already declare every
  /// AuthContext and HomeContext path and dispatch those entries through the
  /// AppRouter provider composed here. KortexRouter route lists are immutable,
  /// so this constructor validates rather than replaces an injected instance.
  factory AppModule({
    SqliteProvider? database,
    IAuthCredentialRepositoryPort? credentialStore,
    IBiometricAuthPort? biometricAuth,
    ILocationServicePort? locationService,
    Object? documentCipher = _useDefaultDocumentCipher,
    GlobalKey<NavigatorState>? navigatorKey,
    AppController? controller,
    KortexRouter? router,
  }) {
    if (controller != null &&
        router != null &&
        !identical(router, controller.router)) {
      throw ArgumentError.value(
        router,
        'router',
        'Deve ser a mesma instância usada pelo controller.',
      );
    }
    if (!identical(documentCipher, _useDefaultDocumentCipher) &&
        documentCipher != null &&
        documentCipher is! IDocumentAtRestCipher) {
      throw ArgumentError.value(
        documentCipher,
        'documentCipher',
        'Deve implementar IDocumentAtRestCipher ou ser null.',
      );
    }

    final effectiveCredentialStore =
        controller?.credentialStore ??
        credentialStore ??
        SecureCredentialStore(backend: const FlutterSecureStorageBackend());
    final effectiveBiometricAuth = biometricAuth ?? LocalAuthBiometricAdapter();
    final effectiveLocationService =
        locationService ?? GeolocatorLocationService();
    final effectiveDocumentCipher =
        identical(
          documentCipher,
          _useDefaultDocumentCipher,
        )
        ? AesGcmDocumentAtRestCipher()
        : documentCipher as IDocumentAtRestCipher?;
    final db = database;
    late final AppRouter appRouter;
    Widget dispatchRoute(BuildContext context, KortexRouteContext route) =>
        appRouter.buildPage(
          RouteSettings(
            name: route.matchedLocation,
            arguments: route.extra,
          ),
        ) ??
        const SizedBox.shrink();
    final authContext = AuthContext(
      credentialRepository: effectiveCredentialStore,
      biometricAuth: effectiveBiometricAuth,
      routeBuilder: dispatchRoute,
    );
    final homeContext = db == null
        ? null
        : HomeContext.fromDatabase(
            db,
            documentCipher: effectiveDocumentCipher,
            routeBuilder: dispatchRoute,
          );
    final moduleRoutes = [
      ...authContext.kortexRoutes,
      ...?homeContext?.kortexRoutes,
    ];
    final injectedRouter = router ?? controller?.router;
    if (injectedRouter != null) {
      final availablePaths = injectedRouter.routes
          .map((route) => route.path)
          .toSet();
      final missingPaths = moduleRoutes
          .map((route) => route.path)
          .where((path) => !availablePaths.contains(path))
          .toList();
      if (missingPaths.isNotEmpty) {
        throw ArgumentError.value(
          missingPaths,
          'router',
          'O router injetado deve declarar as rotas dos módulos: '
              '${missingPaths.join(', ')}.',
        );
      }
    }
    final effectiveRouter =
        router ??
        controller?.router ??
        AppRouter.createRouter(moduleRoutes: moduleRoutes);
    appRouter = AppRouter(
      router: effectiveRouter,
      authContext: authContext,
      moduleRoutes: moduleRoutes,
      homeContext: homeContext,
      customersRoutes: db == null ? null : CustomersRoutes.fromDatabase(db),
      workOrdersRoutes: db == null
          ? null
          : WorkOrdersRoutes.fromDatabase(
              database: db,
              locationService: effectiveLocationService,
              checklistProofPort: ChecklistProofAdapter(
                templateRepository: ChecklistTemplateSqliteRepository(
                  provider: db,
                ),
                answerRepository: ChecklistAnswerSqliteRepository(
                  provider: db,
                ),
              ),
              documentCipher: effectiveDocumentCipher,
            ),
      profileRoutes: db == null ? null : ProfileRoutes.standard(),
      checklistsRoutes: db == null ? null : ChecklistsRoutes.fromDatabase(db),
      settingsRoutes: db == null ? null : SettingsRoutes.fromDatabase(db),
      scheduleRoutes: db == null
          ? null
          : ScheduleRoutes.fromDatabase(
              db,
              documentCipher: effectiveDocumentCipher,
            ),
      reportsRoutes: db == null
          ? null
          : ReportsRoutes.fromDatabase(
              database: db,
              documentCipher: effectiveDocumentCipher,
            ),
    );

    return AppModule._(
      database: database,
      credentialStore: effectiveCredentialStore,
      biometricAuth: effectiveBiometricAuth,
      locationService: effectiveLocationService,
      documentCipher: effectiveDocumentCipher,
      navigatorKey: navigatorKey,
      controller: controller,
      router: effectiveRouter,
      authContext: authContext,
      homeContext: homeContext,
      appRouter: appRouter,
    );
  }

  AppModule._({
    required this.database,
    required this.credentialStore,
    required this.biometricAuth,
    required this.locationService,
    required this.documentCipher,
    required this.navigatorKey,
    required this.controller,
    required this.router,
    required this.authContext,
    required this.homeContext,
    required this.appRouter,
  });

  final SqliteProvider? database;
  final GlobalKey<NavigatorState>? navigatorKey;
  final IAuthCredentialRepositoryPort credentialStore;
  final IBiometricAuthPort biometricAuth;
  final ILocationServicePort locationService;
  final IDocumentAtRestCipher? documentCipher;
  final AppController? controller;
  final AuthContext authContext;
  final HomeContext? homeContext;

  /// Router instance shared with the application controller and pages.
  final KortexRouter router;
  final AppRouter appRouter;

  @override
  CoreProviders get coreProviders => [
    KortexProvider<AppRouter>.value(value: appRouter),
    KortexProvider<KortexRouter>.value(value: router),
    if (database case final SqliteProvider db)
      KortexProvider<SqliteProvider>.value(value: db),
    KortexProvider<AppController>(
      create: (_) =>
          controller ??
          AppController(
            credentialStore: credentialStore,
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
          theme: IAppTheme.light,
          darkTheme: IAppTheme.dark,
          themeMode: appController.themeMode.value,
          routerConfig: router.goRouter,
        );
      },
    );
  }
}
