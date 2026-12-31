import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex/kortex.dart';
import 'package:service_track/app/app_controller.dart';
import 'package:service_track/app/app_module.dart';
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
  _FakeCredentialRepo({this.hasCreds = false, this.rememberedSession = false});
  final bool hasCreds;
  final bool rememberedSession;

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
      Success(rememberedSession);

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

({
  IAuthCredentialRepositoryPort credentialStore,
  IBiometricAuthPort biometricAuth,
  ILocationServicePort locationService,
})
_fakeInfrastructure({
  required IAuthCredentialRepositoryPort credentialStore,
  required IBiometricAuthPort biometricAuth,
  required ILocationServicePort locationService,
}) => (
  credentialStore: credentialStore,
  biometricAuth: biometricAuth,
  locationService: locationService,
);
void main() {
  group('AppController', () {
    test('inicializa com serviços, router e themeMode padrão', () {
      final services = _fakeInfrastructure(
        credentialStore: _FakeCredentialRepo(),
        biometricAuth: _FakeBiometricAuth(),
        locationService: _FakeLocationService(),
      );
      final navKey = GlobalKey<NavigatorState>();

      final controller = AppController(
        credentialStore: services.credentialStore,
        navigatorKey: navKey,
      );

      expect(controller.credentialStore, same(services.credentialStore));
      expect(controller.navigatorKey, same(navKey));
      expect(controller.router, isNotNull);
      expect(controller.themeMode.value, ThemeMode.light);

      controller.dispose();
    });

    test('resolveInitialRoute retorna rotas de acordo com use case', () async {
      final servicesOnboarding = _fakeInfrastructure(
        credentialStore: _FakeCredentialRepo(hasCreds: false),
        biometricAuth: _FakeBiometricAuth(),
        locationService: _FakeLocationService(),
      );
      final controllerOnboarding = AppController(
        credentialStore: servicesOnboarding.credentialStore,
      );
      expect(
        await controllerOnboarding.resolveInitialRoute(),
        IAppRoutes.onboarding,
      );
      controllerOnboarding.dispose();

      final servicesLock = _fakeInfrastructure(
        credentialStore: _FakeCredentialRepo(
          hasCreds: true,
          rememberedSession: false,
        ),
        biometricAuth: _FakeBiometricAuth(),
        locationService: _FakeLocationService(),
      );
      final controllerLock = AppController(
        credentialStore: servicesLock.credentialStore,
      );
      expect(await controllerLock.resolveInitialRoute(), IAppRoutes.lock);
      controllerLock.dispose();

      final servicesHome = _fakeInfrastructure(
        credentialStore: _FakeCredentialRepo(
          hasCreds: true,
          rememberedSession: true,
        ),
        biometricAuth: _FakeBiometricAuth(),
        locationService: _FakeLocationService(),
      );
      final controllerHome = AppController(
        credentialStore: servicesHome.credentialStore,
      );
      expect(await controllerHome.resolveInitialRoute(), IAppRoutes.home);
      controllerHome.dispose();
    });

    test('recebe o repositório de credenciais por injeção explícita', () {
      final credentialStore = _FakeCredentialRepo();
      final controller = AppController(credentialStore: credentialStore);
      expect(controller.credentialStore, same(credentialStore));
      controller.dispose();
    });

    test(
      'monitora ciclo de vida do SO e não dispara relock antes do timeout',
      () {
        var relockTriggered = false;
        var simulatedTime = DateTime(2026, 1, 1, 12, 0);

        final services = _fakeInfrastructure(
          credentialStore: _FakeCredentialRepo(),
          biometricAuth: _FakeBiometricAuth(),
          locationService: _FakeLocationService(),
        );

        final controller = AppController(
          credentialStore: services.credentialStore,
          clock: () => simulatedTime,
          lockTimeout: const Duration(minutes: 5),
          onRelock: () => relockTriggered = true,
          enableLifecycleObserver: false,
        );

        // App vai para background
        controller.didChangeAppLifecycleState(AppLifecycleState.paused);

        // Avança 4 minutos e volta ao primeiro plano
        simulatedTime = simulatedTime.add(const Duration(minutes: 4));
        controller.didChangeAppLifecycleState(AppLifecycleState.resumed);

        expect(relockTriggered, isFalse);
        controller.dispose();
      },
    );

    test(
      'monitora ciclo de vida do SO e dispara relock após timeout de 5 minutos',
      () {
        var relockTriggered = false;
        var simulatedTime = DateTime(2026, 1, 1, 12, 0);

        final services = _fakeInfrastructure(
          credentialStore: _FakeCredentialRepo(),
          biometricAuth: _FakeBiometricAuth(),
          locationService: _FakeLocationService(),
        );

        final controller = AppController(
          credentialStore: services.credentialStore,
          clock: () => simulatedTime,
          lockTimeout: const Duration(minutes: 5),
          onRelock: () => relockTriggered = true,
          enableLifecycleObserver: false,
        );

        // App vai para background
        controller.didChangeAppLifecycleState(AppLifecycleState.paused);

        // Avança 5 minutos e 1 segundo e volta ao primeiro plano
        simulatedTime = simulatedTime.add(
          const Duration(minutes: 5, seconds: 1),
        );
        controller.didChangeAppLifecycleState(AppLifecycleState.resumed);

        expect(relockTriggered, isTrue);
        controller.dispose();
      },
    );
  });

  group('KortexApp', () {
    test('AppModule rejects a router different from controller.router', () {
      final controller = AppController(
        credentialStore: _FakeCredentialRepo(),
      );
      final otherRouter = AppRouter.createRouter();

      expect(
        () => AppModule(controller: controller, router: otherRouter),
        throwsArgumentError,
      );
      expect(AppModule(controller: controller).router, same(controller.router));

      otherRouter.dispose();
      controller.dispose();
    });

    testWidgets(
      'troca para lock pelo KortexRouter mesmo com navigatorKey injetada',
      (tester) async {
        final services = _fakeInfrastructure(
          credentialStore: _FakeCredentialRepo(hasCreds: false),
          biometricAuth: _FakeBiometricAuth(),
          locationService: _FakeLocationService(),
        );
        final controller = AppController(
          credentialStore: services.credentialStore,
          navigatorKey: GlobalKey<NavigatorState>(),
        );

        final module = AppModule(
          controller: controller,
          credentialStore: services.credentialStore,
          biometricAuth: services.biometricAuth,
          locationService: services.locationService,
        );
        expect(
          module.coreProviders
              .whereType<KortexProvider<IAuthCredentialRepositoryPort>>(),
          isEmpty,
        );

        await tester.pumpWidget(KortexApp(module: module));
        await tester.pumpAndSettle();
        expect(find.text('Crie seu acesso'), findsOneWidget);

        controller.triggerRelock();
        await tester.pumpAndSettle();
        expect(find.text('Digite seu PIN'), findsOneWidget);

        controller.dispose();
      },
    );

    testWidgets(
      'renderiza MaterialApp.router via AppModule com portas injetadas',
      (tester) async {
        final services = _fakeInfrastructure(
          credentialStore: _FakeCredentialRepo(hasCreds: false),
          biometricAuth: _FakeBiometricAuth(),
          locationService: _FakeLocationService(),
        );
        final controller = AppController(
          credentialStore: services.credentialStore,
        );

        await tester.pumpWidget(
          KortexApp(
            module: AppModule(
              controller: controller,
              credentialStore: services.credentialStore,
              biometricAuth: services.biometricAuth,
              locationService: services.locationService,
            ),
          ),
        );

        expect(find.byType(KortexApp), findsOneWidget);

        final element = tester.element(find.byType(MaterialApp));
        final materialApp = tester.widget<MaterialApp>(
          find.byType(MaterialApp),
        );
        final resolvedController = element.readKortex<AppController>();

        expect(materialApp.routerConfig, isNotNull);
        expect(materialApp.onGenerateRoute, isNull);
        expect(resolvedController, same(controller));
        expect(controller.credentialStore, same(services.credentialStore));

        await tester.pumpAndSettle();
        controller.dispose();
      },
    );
  });
}
