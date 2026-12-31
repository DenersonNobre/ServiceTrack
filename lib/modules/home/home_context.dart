import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart' show GoRoute, RouteBase;
import 'package:kortex/kortex.dart';

import 'package:service_track/core/.index.dart';
import 'package:service_track/modules/work_orders/data/.index.dart';
import 'package:service_track/modules/work_orders/domain/ports/.index.dart';
import 'package:service_track/modules/home/features/.index.dart';

/// Kortex composition context and route bindings for the home module.
final class HomeContext extends IKortexRoutedModule {
  HomeContext({
    required this.workOrderRepository,
    this.routeBuilder = _emptyRouteBuilder,
  }) : kortexRoutes = List.unmodifiable([
         KortexRoute(path: '/home', builder: routeBuilder),
       ]);

  factory HomeContext.fromDatabase(
    SqliteProvider database, {
    IDocumentAtRestCipher? documentCipher,
    KortexRouteBuilder routeBuilder = _emptyRouteBuilder,
  }) => HomeContext(
    workOrderRepository: WorkOrderSqliteRepository(
      provider: database,
      documentCipher: documentCipher,
    ),
    routeBuilder: routeBuilder,
  );

  final IWorkOrderRepositoryPort workOrderRepository;
  final KortexRouteBuilder routeBuilder;

  /// KortexRouter routes owned by the home module.
  final List<KortexRoute> kortexRoutes;

  /// go_router adapter required by IKortexRoutedModule.
  ///
  /// The app uses [kortexRoutes] directly; both collections derive from the
  /// same route definitions so their paths stay aligned.
  @override
  List<RouteBase> get routes => [
    for (final route in kortexRoutes)
      GoRoute(
        path: route.path,
        builder: (context, state) => route.builder(
          context,
          KortexRouteContext(
            matchedLocation: state.matchedLocation,
            routeTemplate: route.path,
            pathParameters: state.pathParameters,
            queryParameters: state.uri.queryParameters,
            extra: state.extra,
          ),
        ),
      ),
  ];

  /// Route for the main home page.
  Route<void> home({
    required VoidCallback onProfile,
    required VoidCallback onCustomers,
    required VoidCallback onWorkOrders,
    required VoidCallback onNewWorkOrder,
    required VoidCallback onChecklists,
    required VoidCallback onSettings,
    required VoidCallback onReportHistory,
    VoidCallback? onSchedule,
  }) => appScopedRoute<HomeController, void>(
    create: (_) => HomeController(useCases: HomeUseCases(workOrderRepository)),
    builder: (_, _) => HomePage(
      onProfile: onProfile,
      onCustomers: onCustomers,
      onWorkOrders: onWorkOrders,
      onNewWorkOrder: onNewWorkOrder,
      onChecklists: onChecklists,
      onSettings: onSettings,
      onReportHistory: onReportHistory,
      onSchedule: onSchedule,
    ),
  );

  /// Root home widget with a scoped controller for the initial shell.
  Widget homeWidget({
    required VoidCallback onProfile,
    required VoidCallback onCustomers,
    required VoidCallback onWorkOrders,
    required VoidCallback onNewWorkOrder,
    required VoidCallback onChecklists,
    required VoidCallback onSettings,
    required VoidCallback onReportHistory,
    VoidCallback? onSchedule,
  }) => KortexScope(
    providers: [
      KortexProvider<HomeController>(
        create: (_) =>
            HomeController(useCases: HomeUseCases(workOrderRepository)),
        dispose: (controller) => controller.dispose(),
      ),
    ],
    child: HomePage(
      onProfile: onProfile,
      onCustomers: onCustomers,
      onWorkOrders: onWorkOrders,
      onNewWorkOrder: onNewWorkOrder,
      onChecklists: onChecklists,
      onSettings: onSettings,
      onReportHistory: onReportHistory,
      onSchedule: onSchedule,
    ),
  );
}

Widget _emptyRouteBuilder(BuildContext context, KortexRouteContext route) =>
    const SizedBox.shrink();

/// Compatibility alias for the existing app route binding API.
typedef HomeRoutes = HomeContext;
