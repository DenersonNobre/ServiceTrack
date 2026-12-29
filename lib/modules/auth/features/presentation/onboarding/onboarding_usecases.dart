/// Fachada das operações de persistência consumidas pelo onboarding.
library;

import 'package:kortex/kortex.dart';

import '../../../domain/ports/auth_credential_repository_port.dart';
import '../../../domain/value_objects/auth_credentials.dart';

/// Mantém o controller desacoplado da porta de persistência.
final class OnboardingUseCases implements IKortexUseCases {
  /// Cria a fachada sobre o repositório de credenciais.
  const OnboardingUseCases(this._repository);

  final IAuthCredentialRepositoryPort _repository;

  /// Salva credenciais já validadas pelo controller.
  Future<IResult<String, ValidationError>> saveCredentials({
    required MasterPassword password,
    required SecurityPin pin,
  }) => _repository.saveCredentials(password: password, pin: pin);
}
