import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart' show GoRoute, RouteBase;
import 'package:kortex/kortex.dart';

import 'package:service_track/core/.index.dart';

import 'package:service_track/modules/auth/domain/.index.dart';
import 'package:service_track/modules/auth/features/.index.dart';

/// Kortex module composition and route bindings for local authentication.
///
/// Authentication controllers stay route scoped; this context owns the route
/// bindings that create those controllers and their local service adapters.
final class AuthContext extends IKortexRoutedModule {
  AuthContext({
    required this.credentialRepository,
    required this.biometricAuth,
    this.routeBuilder = _emptyRouteBuilder,
  }) : kortexRoutes = List.unmodifiable([
         for (final path in <String>['/onboarding', '/lock', '/recovery'])
           KortexRoute(path: path, builder: routeBuilder),
       ]);

  /// Local secure credential persistence.
  final IAuthCredentialRepositoryPort credentialRepository;

  /// Biometric and device credential authentication.
  final IBiometricAuthPort biometricAuth;

  final KortexRouteBuilder routeBuilder;

  /// KortexRouter routes owned by local authentication.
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

  /// Route for initial account setup.
  Route<void> onboarding({required VoidCallback onCompleted}) {
    return appScopedRoute<OnboardingController, void>(
      create: (_) => _createOnboardingController(
        onCompleted: onCompleted,
      ),
      builder: (_, _) => const OnboardingPage(),
    );
  }

  /// Onboarding root widget for the initial application gate.
  Widget onboardingWidget({required VoidCallback onCompleted}) {
    return KortexScope(
      providers: [
        KortexProvider<OnboardingController>(
          create: (_) => _createOnboardingController(
            onCompleted: onCompleted,
          ),
          dispose: (controller) => controller.dispose(),
        ),
      ],
      child: const OnboardingPage(),
    );
  }

  /// Route for PIN or biometric lock.
  Route<void> lock({
    required VoidCallback onUnlocked,
    required VoidCallback onForgotPin,
  }) {
    return appScopedRoute<LockController, void>(
      create: (_) => _createLockController(
        onUnlocked: onUnlocked,
        onForgotPin: onForgotPin,
      ),
      builder: (_, _) => const LockPage(),
    );
  }

  /// Lock root widget for the initial application gate.
  Widget lockWidget({
    required VoidCallback onUnlocked,
    required VoidCallback onForgotPin,
  }) {
    return KortexScope(
      providers: [
        KortexProvider<LockController>(
          create: (_) => _createLockController(
            onUnlocked: onUnlocked,
            onForgotPin: onForgotPin,
          ),
          dispose: (controller) => controller.dispose(),
        ),
      ],
      child: const LockPage(),
    );
  }

  /// Route for PIN recovery with the master password or device credential.
  Route<void> recovery({required VoidCallback onRecovered}) {
    return appScopedRoute<PinRecoveryController, void>(
      create: (_) => PinRecoveryController(
        useCases: PinRecoveryUseCases(
          repository: credentialRepository,
          biometricAuth: biometricAuth,
        ),
        onRecovered: onRecovered,
      ),
      builder: (_, _) => const PinRecoveryPage(),
    );
  }

  OnboardingController _createOnboardingController({
    required VoidCallback onCompleted,
  }) {
    return OnboardingController(
      useCases: OnboardingUseCases(
        credentialRepository,
      ),
      onCompleted: () {
        unawaited(
          credentialRepository.markUnlocked(),
        );
        onCompleted();
      },
    );
  }

  LockController _createLockController({
    required VoidCallback onUnlocked,
    required VoidCallback onForgotPin,
  }) {
    return LockController(
      useCases: LockUseCases(
        repository: credentialRepository,
        biometricAuth: biometricAuth,
      ),
      onUnlocked: onUnlocked,
      onForgotPin: onForgotPin,
    );
  }
}

Widget _emptyRouteBuilder(BuildContext context, KortexRouteContext route) =>
    const SizedBox.shrink();
