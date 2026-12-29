/// Fachada dos casos de uso consumidos pela recuperação do PIN.
library;

import 'package:kortex/kortex.dart';

import '../../../domain/ports/auth_credential_repository_port.dart';
import '../../../domain/ports/biometric_auth_port.dart';
import '../../../domain/value_objects/auth_credentials.dart';
import '../../../domain/value_objects/biometric_auth_result.dart';
import '../../usecases/pin_recovery_command.dart';

export '../../usecases/pin_recovery_command.dart' show PinRecoveryResult;

/// Agrupa autenticação, recuperação e operações de sessão do fluxo.
final class PinRecoveryUseCases implements IKortexUseCases {
  /// Cria a fachada com as portas de credenciais e autenticação do dispositivo.
  PinRecoveryUseCases({
    required IAuthCredentialRepositoryPort repository,
    required IBiometricAuthPort biometricAuth,
  }) : _repository = repository,
       _command = PinRecoveryCommand(
         repository: repository,
         biometricAuth: biometricAuth,
       );

  final IAuthCredentialRepositoryPort _repository;
  final PinRecoveryCommand _command;

  /// Autentica usando a credencial segura do dispositivo.
  Future<BiometricAuthResult> authenticateDeviceCredential() =>
      _command.biometricAuth.authenticateDeviceCredential();

  /// Verifica a senha mestre antes de mostrar a etapa de novo PIN.
  Future<IResult<bool, ValidationError>> verifyPassword(String attempt) =>
      _repository.verifyPassword(attempt);

  /// Recupera por senha mestre e redefine o PIN.
  Future<PinRecoveryResult> recoverWithPassword({
    required String passwordAttempt,
    required SecurityPin newPin,
  }) => _command.recoverWithPassword(
    passwordAttempt: passwordAttempt,
    newPin: newPin,
  );

  /// Reautentica com credencial do dispositivo e então redefine o PIN.
  Future<PinRecoveryResult> recoverWithDeviceCredential({
    required SecurityPin newPin,
  }) => _command.recoverWithDeviceCredential(newPin: newPin);

  /// Registra a sessão desbloqueada após a recuperação.
  Future<IResult<bool, ValidationError>> markUnlocked() =>
      _repository.markUnlocked();
}
