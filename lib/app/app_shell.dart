// Shell inicial para resolver e despachar a rota de entrada da aplicação.

import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import 'app_controller.dart';

/// Resolve a sessão salva antes de abrir onboarding, bloqueio ou início.
final class AppShell extends IKortexPage<AppController> {
  const AppShell({super.key});

  @override
  Widget buildPage(BuildContext context) {
    controller.resolveInitialRoute().then((targetRoute) {
      if (context.mounted) {
        controller.replaceRoute(targetRoute);
      }
    });

    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
