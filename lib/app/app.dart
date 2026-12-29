import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import 'app_controller.dart';
import 'app_module.dart';
import 'app_services.dart';

/// Compatibility root widget backed by the Kortex application module.
class App extends StatelessWidget {
  const App({
    super.key,
    this.database,
    this.services,
    this.navigatorKey,
    this.controller,
  });

  final SqliteProvider? database;
  final AppServices? services;
  final GlobalKey<NavigatorState>? navigatorKey;
  final AppController? controller;

  @override
  Widget build(BuildContext context) => KortexApp(
    module: AppModule(
      database: database,
      services: services,
      navigatorKey: navigatorKey,
      controller: controller,
    ),
  );
}
