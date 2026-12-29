import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import '../app_controller.dart';
import 'app_routes.dart';

/// Central router configuration for ServiceTrack.
abstract final class AppRouter {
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
            final override = pageBuilder;
            return override?.call(settings) ??
                context.readKortex<AppController>().pages.buildPage(settings) ??
                const SizedBox.shrink();
          },
        ),
    ],
  );
}
