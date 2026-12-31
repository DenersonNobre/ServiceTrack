import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex/kortex.dart';
import 'package:service_track/app/app_controller.dart';
import 'package:service_track/app/app_module.dart';
import 'package:service_track/app/app_shell.dart';
import 'package:service_track/app/routes/app_router.dart';
import 'package:service_track/app/routes/app_routes.dart';
import 'package:service_track/modules/auth/domain/ports/auth_credential_repository_port.dart';
import 'package:service_track/modules/auth/domain/ports/biometric_auth_port.dart';
import 'package:service_track/modules/auth/domain/value_objects/biometric_auth_result.dart';
import 'package:service_track/modules/auth/domain/value_objects/master_password.dart';
import 'package:service_track/modules/auth/domain/value_objects/security_pin.dart';
import 'package:service_track/modules/work_orders/domain/ports/location_service_port.dart';
import 'package:service_track/modules/work_orders/domain/value_objects/geo_point.dart';

final class _FakeCredentialRepo implements IAuthCredentialRepositoryPort {
  _FakeCredentialRepo({this.hasCreds = false});
  final bool hasCreds;

  @override
  Future<IResult<bool, ValidationError>> hasCredentials() async =>
      Success(hasCreds);

  @override
  Future<IResult<String, ValidationError>> saveCredentials({
    required MasterPassword password,
    required SecurityPin pin,
  }) async => const Success('user-1');

  @override
  Future<IResult<bool, ValidationError>> verifyPin(String attempt) async =>
      const Success(true);

  @override
  Future<IResult<bool, ValidationError>> verifyPassword(String attempt) async =>
      const Success(true);

  @override
  Future<IResult<bool, ValidationError>> isBiometricsEnabled() async =>
      const Success(false);

  @override
  Future<IResult<bool, ValidationError>> setBiometricsEnabled(
    bool enabled,
  ) async => const Success(true);

  @override
  Future<IResult<bool, ValidationError>> isRememberMeEnabled() async =>
      const Success(false);

  @override
  Future<IResult<bool, ValidationError>> setRememberMe(bool enabled) async =>
      const Success(true);

  @override
  Future<IResult<bool, ValidationError>> markUnlocked() async =>
      const Success(true);

  @override
  Future<IResult<bool, ValidationError>> hasValidRememberedSession() async =>
      const Success(false);

  @override
  Future<IResult<bool, ValidationError>> resetPin({
    required SecurityPin newPin,
  }) async => const Success(true);

  @override
  Future<IResult<bool, ValidationError>> clearAll() async =>
      const Success(true);
}

final class _FakeBiometricAuth implements IBiometricAuthPort {
  @override
  Future<bool> canAuthenticate() async => false;

  @override
  Future<BiometricAuthResult> authenticate() async =>
      BiometricAuthResult.unavailable;

  @override
  Future<BiometricAuthResult> authenticateDeviceCredential() async =>
      BiometricAuthResult.unavailable;
}

final class _FakeLocationService implements ILocationServicePort {
  @override
  Future<IResult<GeoPoint, ValidationError>> getCurrentLocation() async =>
      const Failure(ValidationError(code: 'ERR_NO_LOC', message: 'Sem gps'));
}

void main() {
  group('AppRoutes', () {
    test('declara rotas canônicas', () {
      expect(IAppRoutes.initial, '/');
      expect(IAppRoutes.onboarding, '/onboarding');
      expect(IAppRoutes.lock, '/lock');
      expect(IAppRoutes.home, '/home');
      expect(IAppRoutes.recovery, '/recovery');
      expect(IAppRoutes.profile, '/profile');
      expect(IAppRoutes.customers, '/customers');
      expect(IAppRoutes.workOrders, '/work-orders');
      expect(IAppRoutes.newWorkOrder, '/work-orders/new');
      expect(IAppRoutes.checklists, '/checklists');
      expect(IAppRoutes.settings, '/settings');
      expect(IAppRoutes.reportPreview, '/report-preview');
      expect(IAppRoutes.reportHistory, '/report-history');
    });
  });

  group('AppRouter', () {
    test('declara as rotas existentes no router Kortex', () {
      final router = AppRouter.createRouter();

      expect(
        router.routes.map((route) => route.path),
        containsAll(<String>[
          IAppRoutes.initial,
          IAppRoutes.onboarding,
          IAppRoutes.lock,
          IAppRoutes.recovery,
          IAppRoutes.home,
          IAppRoutes.profile,
          IAppRoutes.customers,
          IAppRoutes.workOrders,
          IAppRoutes.newWorkOrder,
          IAppRoutes.checklists,
          IAppRoutes.schedule,
          IAppRoutes.settings,
          IAppRoutes.reportPreview,
          IAppRoutes.reportHistory,
        ]),
      );
      router.dispose();
    });

    test('bindings do router preservam shell e rotas de autenticação', () {
      final module = AppModule(
        credentialStore: _FakeCredentialRepo(),
        biometricAuth: _FakeBiometricAuth(),
        locationService: _FakeLocationService(),
      );

      expect(
        module.appRouter.buildPage(
          const RouteSettings(name: IAppRoutes.initial),
        ),
        isA<AppShell>(),
      );
      for (final route in <String>[
        IAppRoutes.onboarding,
        IAppRoutes.lock,
        IAppRoutes.recovery,
      ]) {
        expect(
          module.appRouter.buildPage(RouteSettings(name: route)),
          isNotNull,
          reason:
              'Rota $route deve continuar ligada ao módulo de autenticação.',
        );
      }

      module.router.dispose();
    });

    testWidgets('encaminha extra do GoRouter para RouteSettings.arguments', (
      tester,
    ) async {
      Object? reportArgument;
      final router = AppRouter.createRouter(
        pageBuilder: (settings) {
          if (settings.name == IAppRoutes.reportPreview) {
            reportArgument = settings.arguments;
            return Text('${settings.arguments}');
          }
          return const SizedBox.shrink();
        },
      );

      await tester.pumpWidget(
        MaterialApp.router(routerConfig: router.goRouter),
      );
      unawaited(
        router.goRouter.push(IAppRoutes.reportPreview, extra: 'work-order-42'),
      );
      await tester.pumpAndSettle();

      expect(reportArgument, 'work-order-42');
      expect(find.text('work-order-42'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    });
  });

  group('AppShell', () {
    testWidgets(
      'exibe spinner e despacha para onboarding quando sem credenciais',
      (tester) async {
        final credentialStore = _FakeCredentialRepo(hasCreds: false);

        final navKey = GlobalKey<NavigatorState>();
        final controller = AppController(
          credentialStore: credentialStore,
          navigatorKey: navKey,
        );

        await tester.pumpWidget(
          KortexApp(
            module: AppModule(
              controller: controller,
              credentialStore: credentialStore,
              biometricAuth: _FakeBiometricAuth(),
              locationService: _FakeLocationService(),
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byType(AppShell), findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.text('Crie seu acesso'), findsOneWidget);
        controller.dispose();
      },
    );

    testWidgets('despacha para lock quando possui credenciais', (tester) async {
      final credentialStore = _FakeCredentialRepo(hasCreds: true);

      final navKey = GlobalKey<NavigatorState>();
      final controller = AppController(
        credentialStore: credentialStore,
        navigatorKey: navKey,
      );

      await tester.pumpWidget(
        KortexApp(
          module: AppModule(
            controller: controller,
            credentialStore: credentialStore,
            biometricAuth: _FakeBiometricAuth(),
            locationService: _FakeLocationService(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Digite seu PIN'), findsOneWidget);
      controller.dispose();
    });
  });
}
