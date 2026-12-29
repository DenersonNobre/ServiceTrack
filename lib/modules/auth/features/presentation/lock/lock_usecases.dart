/// Fachada dos casos de uso consumidos pela tela de bloqueio.
library;

import 'package:kortex/kortex.dart';

import '../../../domain/ports/.index.dart';
import '../../usecases/biometric_unlock_command.dart';

export '../../usecases/biometric_unlock_command.dart' show UnlockDecision;

/// Agrupa operações de PIN, preferências e desbloqueio biométrico.
final class LockUseCases implements IKortexUseCases {
  /// Cria a fachada com as portas necessárias ao fluxo de bloqueio.
  LockUseCases({
    required this.repository,
    required IBiometricAuthPort biometricAuth,
  }) : biometricAuth = biometricAuth,
       _biometricUnlock = BiometricUnlockCommand(
         biometricAuth: biometricAuth,
       );

  /// Porta de credenciais e preferências locais.
  final IAuthCredentialRepositoryPort repository;

  /// Porta usada para consultar disponibilidade do hardware biométrico.
  final IBiometricAuthPort biometricAuth;

  final BiometricUnlockCommand _biometricUnlock;

  /// Lê preferência de biometria.
  Future<IResult<bool, ValidationError>> isBiometricsEnabled() =>
      repository.isBiometricsEnabled();

  /// Lê preferência de sessão lembrada.
  Future<IResult<bool, ValidationError>> isRememberMeEnabled() =>
      repository.isRememberMeEnabled();

  /// Persiste a preferência de biometria.
  Future<IResult<bool, ValidationError>> setBiometricsEnabled(bool enabled) =>
      repository.setBiometricsEnabled(enabled);

  /// Persiste a preferência de sessão lembrada.
  Future<IResult<bool, ValidationError>> setRememberMe(bool enabled) =>
      repository.setRememberMe(enabled);

  /// Verifica o PIN informado.
  Future<IResult<bool, ValidationError>> verifyPin(String attempt) =>
      repository.verifyPin(attempt);

  /// Registra a sessão desbloqueada.
  Future<IResult<bool, ValidationError>> markUnlocked() =>
      repository.markUnlocked();

  /// Decide o próximo estado do fluxo de desbloqueio biométrico.
  Future<UnlockDecision> evaluateBiometric({
    required bool biometricsEnabled,
  }) => _biometricUnlock.execute(biometricsEnabled: biometricsEnabled);
}
