import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import '../../core/security/document_at_rest_cipher_port.dart';
import '../../core/ui/app_scoped_route.dart';
import '../work_orders/data/work_order_sqlite_repository.dart';
import '../work_orders/domain/ports/work_order_repository_port.dart';
import 'features/.index.dart';

/// Kortex composition context and route bindings for the home module.
final class HomeContext extends IKortexModule {
  const HomeContext({required this.workOrderRepository});

  factory HomeContext.fromDatabase(
    SqliteProvider database, {
    IDocumentAtRestCipher? documentCipher,
  }) => HomeContext(
    workOrderRepository: WorkOrderSqliteRepository(
      provider: database,
      documentCipher: documentCipher,
    ),
  );

  final IWorkOrderRepositoryPort workOrderRepository;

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

/// Compatibility type for the AppRouter integration during migration.
typedef HomeRoutes = HomeContext;
