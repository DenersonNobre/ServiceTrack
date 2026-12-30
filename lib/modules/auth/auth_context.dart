import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import '../../app/app_services.dart';
import '../../core/ui/app_scoped_route.dart';
import 'domain/ports/auth_credential_repository_port.dart';
import 'domain/ports/biometric_auth_port.dart';
import 'features/presentation/lock/lock_controller.dart';
import 'features/presentation/lock/lock_page.dart';
import 'features/presentation/lock/lock_usecases.dart';
import 'features/presentation/onboarding/onboarding_controller.dart';
import 'features/presentation/onboarding/onboarding_page.dart';
import 'features/presentation/onboarding/onboarding_usecases.dart';
import 'features/presentation/recovery/pin_recovery_controller.dart';
import 'features/presentation/recovery/pin_recovery_page.dart';
import 'features/presentation/recovery/pin_recovery_usecases.dart';

/// Kortex module composition and route bindings for local authentication.
///
/// Authentication controllers stay route scoped; this context owns the route
/// bindings that create those controllers and their local service adapters.
final class AuthContext extends IKortexModule {
  const AuthContext({
    required this.credentialRepository,
    required this.biometricAuth,
  });

  factory AuthContext.fromServices(AppServices services) => AuthContext(
    credentialRepository: services.credentialStore,
    biometricAuth: services.biometricAuth,
  );

  /// Local secure credential persistence.
  final IAuthCredentialRepositoryPort credentialRepository;

  /// Biometric and device credential authentication.
  final IBiometricAuthPort biometricAuth;

  /// Route for initial account setup.
  Route<void> onboarding({required VoidCallback onCompleted}) {
    return appScopedRoute<OnboardingController, void>(
      create: (_) => _createOnboardingController(onCompleted: onCompleted),
      builder: (_, _) => const OnboardingPage(),
    );
  }

  /// Onboarding root widget for the initial application gate.
  Widget onboardingWidget({required VoidCallback onCompleted}) {
    return KortexScope(
      providers: [
        KortexProvider<OnboardingController>(
          create: (_) => _createOnboardingController(onCompleted: onCompleted),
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
      useCases: OnboardingUseCases(credentialRepository),
      onCompleted: () {
        unawaited(credentialRepository.markUnlocked());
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
