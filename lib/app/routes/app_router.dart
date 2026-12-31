import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import '../../modules/auth/auth_context.dart';
import '../../modules/checklists/ui/checklists_routes.dart';
import '../../modules/customers/ui/customers_routes.dart';
import '../../modules/home/home_context.dart';
import '../../modules/profile/ui/profile_routes.dart';
import '../../modules/reports/ui/reports_routes.dart';
import '../../modules/schedule/ui/schedule_routes.dart';
import '../../modules/settings/ui/settings_routes.dart';
import '../../modules/work_orders/ui/work_orders_routes.dart';
import '../app_shell.dart';
import 'app_routes.dart';

/// Declarative navigation dispatch for the application's feature route bindings.
final class AppRouter {
  const AppRouter({
    required this.router,
    required this.authContext,
    this.moduleRoutes = const [],
    this.homeContext,
    this.customersRoutes,
    this.workOrdersRoutes,
    this.profileRoutes,
    this.checklistsRoutes,
    this.settingsRoutes,
    this.scheduleRoutes,
    this.reportsRoutes,
  });

  final KortexRouter router;
  final AuthContext authContext;
  final List<KortexRoute> moduleRoutes;
  final HomeContext? homeContext;
  final CustomersRoutes? customersRoutes;
  final WorkOrdersRoutes? workOrdersRoutes;
  final ProfileRoutes? profileRoutes;
  final ChecklistsRoutes? checklistsRoutes;
  final SettingsRoutes? settingsRoutes;
  final ScheduleRoutes? scheduleRoutes;
  final ReportsRoutes? reportsRoutes;

  static KortexRouter createRouter({
    Widget? Function(RouteSettings settings)? pageBuilder,
    List<KortexRoute>? moduleRoutes,
  }) => KortexRouter(
    initialLocation: IAppRoutes.initial,
    routes: [
      ...?moduleRoutes,
      for (final path in <String>[
        IAppRoutes.initial,
        if (moduleRoutes == null) ...[
          IAppRoutes.onboarding,
          IAppRoutes.lock,
          IAppRoutes.recovery,
          IAppRoutes.home,
        ],
        IAppRoutes.profile,
        IAppRoutes.customers,
        IAppRoutes.workOrders,
        IAppRoutes.newWorkOrder,
        IAppRoutes.checklists,
        IAppRoutes.schedule,
        IAppRoutes.settings,
        IAppRoutes.reportPreview,
        IAppRoutes.reportHistory,
      ])
        KortexRoute(
          path: path,
          builder: (context, route) {
            final settings = RouteSettings(
              name: route.matchedLocation,
              arguments: route.extra,
            );
            return pageBuilder?.call(settings) ??
                context.readKortex<AppRouter>().buildPage(settings) ??
                const SizedBox.shrink();
          },
        ),
    ],
  );

  /// Dispatches a route to its owning feature binding.
  Widget? buildPage(RouteSettings settings) {
    return switch (settings.name) {
      IAppRoutes.initial => const AppShell(),
      IAppRoutes.onboarding => _asPage(
        authContext.onboarding(
          onCompleted: () => _pushNamedReplacement(IAppRoutes.home),
        ),
      ),
      IAppRoutes.lock => _asPage(
        authContext.lock(
          onUnlocked: () => _pushNamedReplacement(IAppRoutes.home),
          onForgotPin: () => _pushNamed(IAppRoutes.recovery),
        ),
      ),
      IAppRoutes.recovery => _asPage(
        authContext.recovery(
          onRecovered: () => _popAndPushNamedReplacement(IAppRoutes.home),
        ),
      ),
      IAppRoutes.home => _asPage(
        homeContext?.home(
          onProfile: () => _pushNamed(IAppRoutes.profile),
          onCustomers: () => _pushNamed(IAppRoutes.customers),
          onWorkOrders: () => _pushNamed(IAppRoutes.workOrders),
          onNewWorkOrder: () => _pushNamed(IAppRoutes.newWorkOrder),
          onChecklists: () => _pushNamed(IAppRoutes.checklists),
          onSettings: () => _pushNamed(IAppRoutes.settings),
          onReportHistory: () => _pushNamed(IAppRoutes.reportHistory),
          onSchedule: () => _pushNamed(IAppRoutes.schedule),
        ),
      ),
      IAppRoutes.profile => _asPage(profileRoutes?.edit()),
      IAppRoutes.customers => _asPage(customersRoutes?.list()),
      IAppRoutes.workOrders => _asPage(
        workOrdersRoutes?.list(
          onReport: (id) =>
              _pushNamedWithArgs(IAppRoutes.reportPreview, arguments: id),
        ),
      ),
      IAppRoutes.schedule => _asPage(
        scheduleRoutes?.schedule(
              onWorkOrderTapped: (id) => _pushNamed(IAppRoutes.workOrders),
              onEmptySlotTapped: (date, time) =>
                  _pushNamed(IAppRoutes.newWorkOrder),
            ) ??
            workOrdersRoutes?.list(
              onReport: (id) =>
                  _pushNamedWithArgs(IAppRoutes.reportPreview, arguments: id),
            ),
      ),
      IAppRoutes.newWorkOrder => _asPage(workOrdersRoutes?.form()),
      IAppRoutes.checklists => _asPage(checklistsRoutes?.list()),
      IAppRoutes.settings => _asPage(settingsRoutes?.edit()),
      IAppRoutes.reportPreview => _asPage(
        reportsRoutes?.preview(settings.arguments),
      ),
      IAppRoutes.reportHistory => _asPage(
        reportsRoutes?.history(
          onOpenReport: (id) =>
              _pushNamedWithArgs(IAppRoutes.reportPreview, arguments: id),
        ),
      ),
      _ => null,
    };
  }

  Widget? _asPage(Route<void>? route) {
    if (route == null) return null;
    if (route is! MaterialPageRoute<void>) return null;
    return Builder(builder: route.builder);
  }

  void _pushNamed(String routeName) => router.goRouter.push(routeName);

  void _pushNamedWithArgs(String routeName, {Object? arguments}) =>
      router.goRouter.push(routeName, extra: arguments);

  void _pushNamedReplacement(String routeName) =>
      router.goRouter.pushReplacement(routeName);

  void _popAndPushNamedReplacement(String routeName) =>
      router.goRouter.go(routeName);
}
