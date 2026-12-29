import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import '../../modules/auth/auth_context.dart';
import '../../modules/auth/features/auth_routes.dart';
import '../../modules/checklists/ui/checklists_routes.dart';
import '../../modules/customers/ui/customers_routes.dart';
import '../../modules/home/ui/home_routes.dart';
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
    this.homeRoutes,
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
  AuthRoutes get authRoutes => authContext.routes;
  final HomeRoutes? homeRoutes;
  final CustomersRoutes? customersRoutes;
  final WorkOrdersRoutes? workOrdersRoutes;
  final ProfileRoutes? profileRoutes;
  final ChecklistsRoutes? checklistsRoutes;
  final SettingsRoutes? settingsRoutes;
  final ScheduleRoutes? scheduleRoutes;
  final ReportsRoutes? reportsRoutes;

  static KortexRouter createRouter({
    Widget? Function(RouteSettings settings)? pageBuilder,
  }) => KortexRouter(
    initialLocation: AppRoutes.initial,
    routes: [
      for (final path in <String>[
        AppRoutes.initial,
        AppRoutes.onboarding,
        AppRoutes.lock,
        AppRoutes.recovery,
        AppRoutes.home,
        AppRoutes.profile,
        AppRoutes.customers,
        AppRoutes.workOrders,
        AppRoutes.newWorkOrder,
        AppRoutes.checklists,
        AppRoutes.schedule,
        AppRoutes.settings,
        AppRoutes.reportPreview,
        AppRoutes.reportHistory,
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
      AppRoutes.initial => const AppShell(),
      AppRoutes.onboarding => _asPage(
        authRoutes.onboarding(
          onCompleted: () => _pushNamedReplacement(AppRoutes.home),
        ),
      ),
      AppRoutes.lock => _asPage(
        authRoutes.lock(
          onUnlocked: () => _pushNamedReplacement(AppRoutes.home),
          onForgotPin: () => _pushNamed(AppRoutes.recovery),
        ),
      ),
      AppRoutes.recovery => _asPage(
        authRoutes.recovery(
          onRecovered: () => _popAndPushNamedReplacement(AppRoutes.home),
        ),
      ),
      AppRoutes.home => _asPage(
        homeRoutes?.home(
          onProfile: () => _pushNamed(AppRoutes.profile),
          onCustomers: () => _pushNamed(AppRoutes.customers),
          onWorkOrders: () => _pushNamed(AppRoutes.workOrders),
          onNewWorkOrder: () => _pushNamed(AppRoutes.newWorkOrder),
          onChecklists: () => _pushNamed(AppRoutes.checklists),
          onSettings: () => _pushNamed(AppRoutes.settings),
          onReportHistory: () => _pushNamed(AppRoutes.reportHistory),
          onSchedule: () => _pushNamed(AppRoutes.schedule),
        ),
      ),
      AppRoutes.profile => _asPage(profileRoutes?.edit()),
      AppRoutes.customers => _asPage(customersRoutes?.list()),
      AppRoutes.workOrders => _asPage(
        workOrdersRoutes?.list(
          onReport: (id) =>
              _pushNamedWithArgs(AppRoutes.reportPreview, arguments: id),
        ),
      ),
      AppRoutes.schedule => _asPage(
        scheduleRoutes?.schedule(
              onWorkOrderTapped: (id) => _pushNamed(AppRoutes.workOrders),
              onEmptySlotTapped: (date, time) =>
                  _pushNamed(AppRoutes.newWorkOrder),
            ) ??
            workOrdersRoutes?.list(
              onReport: (id) =>
                  _pushNamedWithArgs(AppRoutes.reportPreview, arguments: id),
            ),
      ),
      AppRoutes.newWorkOrder => _asPage(workOrdersRoutes?.form()),
      AppRoutes.checklists => _asPage(checklistsRoutes?.list()),
      AppRoutes.settings => _asPage(settingsRoutes?.edit()),
      AppRoutes.reportPreview => _asPage(
        reportsRoutes?.preview(settings.arguments),
      ),
      AppRoutes.reportHistory => _asPage(
        reportsRoutes?.history(
          onOpenReport: (id) =>
              _pushNamedWithArgs(AppRoutes.reportPreview, arguments: id),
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
