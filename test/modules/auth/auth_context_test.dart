import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kortex/kortex.dart';
import 'package:flutter/material.dart';
import 'package:service_track/app/app_module.dart';
import 'package:service_track/modules/auth/domain/.index.dart';
import 'package:service_track/app/routes/app_router.dart';
import 'package:service_track/modules/auth/auth_context.dart';

void main() {
  test('AppModule preserves an explicitly unavailable document cipher', () {
    expect(AppModule().documentCipher, isNotNull);
    expect(AppModule(documentCipher: null).documentCipher, isNull);
    expect(() => AppModule(documentCipher: Object()), throwsArgumentError);
  });

  testWidgets(
    'AppModule provides auth ports by identity without global port providers',
    (tester) async {
      final module = AppModule();

      expect(
        module.authContext.credentialRepository,
        same(module.credentialStore),
      );
      expect(
        module.authContext.biometricAuth,
        same(module.biometricAuth),
      );
      expect(
        module.coreProviders
            .whereType<KortexProvider<IAuthCredentialRepositoryPort>>(),
        isEmpty,
      );
      expect(
        module.coreProviders.whereType<KortexProvider<IBiometricAuthPort>>(),
        isEmpty,
      );

      await tester.pumpWidget(KortexApp(module: module));
    },
  );

  test('AuthContext rejects composition without a biometric port', () {
    final module = AppModule();

    expect(
      () => Function.apply(
        AuthContext.new,
        const [],
        {#credentialRepository: module.credentialStore},
      ),
      throwsA(anything),
    );
  });

  test(
    'AuthContext is composed by AppModule and supplies AppRouter routes',
    () {
      final module = AppModule();

      expect(module.modules, hasLength(1));
      expect(module.modules.single, isA<AuthContext>());
      expect(module.appRouter.authContext, same(module.authContext));
      expect(module.authContext, isA<IKortexRoutedModule>());
      expect(module.authContext.kortexRoutes, isNotEmpty);
      expect(module.authContext.routes, hasLength(3));
      expect(
        module.authContext.routes.map((route) => (route as GoRoute).path),
        module.authContext.kortexRoutes.map((route) => route.path),
      );
      expect(
        module.router.routes,
        containsAll(module.authContext.kortexRoutes),
      );
      expect(
        module.appRouter.moduleRoutes,
        containsAll(module.authContext.kortexRoutes),
      );
    },
  );

  test('AppModule retains module routes with an injected KortexRouter', () {
    final injectedRouter = AppRouter.createRouter();
    final module = AppModule(router: injectedRouter);

    expect(module.router, same(injectedRouter));
    expect(
      injectedRouter.routes.map((route) => route.path),
      containsAll(['/onboarding', '/lock', '/recovery']),
    );

    injectedRouter.dispose();
  });

  test('AppModule rejects an injected router missing module paths', () {
    final injectedRouter = KortexRouter(
      initialLocation: '/custom',
      routes: [
        KortexRoute(
          path: '/custom',
          builder: (_, _) => const SizedBox.shrink(),
        ),
      ],
    );

    expect(
      () => AppModule(router: injectedRouter),
      throwsArgumentError,
    );

    injectedRouter.dispose();
  });
}
