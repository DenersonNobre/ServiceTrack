import 'package:flutter_test/flutter_test.dart';
import 'package:service_track/modules/auth/domain/ports/.index.dart';
import 'package:service_track/modules/auth/domain/value_objects/.index.dart';
import 'package:service_track/modules/auth/features/usecases/.index.dart';

final class _FakeBiometricAuthPort implements IBiometricAuthPort {
  _FakeBiometricAuthPort(this._result);
  final BiometricAuthResult _result;
  int calls = 0;

  @override
  Future<bool> canAuthenticate() async => true;

  @override
  Future<BiometricAuthResult> authenticate() async {
    calls++;
    return _result;
  }

  @override
  Future<BiometricAuthResult> authenticateDeviceCredential() async =>
      BiometricAuthResult.unavailable;
}

void main() {
  group('UC-01.02 BiometricUnlockCommand', () {
    test('SUCESSO -> ENTRADA_DIRETA_HOME', () async {
      final port = _FakeBiometricAuthPort(BiometricAuthResult.success);
      final useCase = BiometricUnlockCommand(biometricAuth: port);

      final decision = await useCase.execute(biometricsEnabled: true);

      expect(decision, UnlockDecision.grantHome);
      expect(port.calls, 1);
    });

    test('FALHA_LEITURA -> SOLICITAR_PIN_MANUAL', () async {
      final port = _FakeBiometricAuthPort(BiometricAuthResult.failure);
      final useCase = BiometricUnlockCommand(biometricAuth: port);

      final decision = await useCase.execute(biometricsEnabled: true);

      expect(decision, UnlockDecision.requirePin);
    });

    test('CANCELADO_PELO_USUARIO -> PERMANECER_TELA_PIN', () async {
      final port = _FakeBiometricAuthPort(BiometricAuthResult.canceled);
      final useCase = BiometricUnlockCommand(biometricAuth: port);

      final decision = await useCase.execute(biometricsEnabled: true);

      expect(decision, UnlockDecision.stayOnPin);
    });

    test('biometria desabilitada -> SOLICITAR_PIN_MANUAL', () async {
      final port = _FakeBiometricAuthPort(BiometricAuthResult.success);
      final useCase = BiometricUnlockCommand(biometricAuth: port);

      final decision = await useCase.execute(biometricsEnabled: false);

      expect(decision, UnlockDecision.requirePin);
      expect(port.calls, 0);
    });

    test(
      'indisponivel/lockout -> SOLICITAR_PIN_MANUAL (fail-closed)',
      () async {
        final port = _FakeBiometricAuthPort(BiometricAuthResult.unavailable);
        final useCase = BiometricUnlockCommand(biometricAuth: port);

        final decision = await useCase.execute(biometricsEnabled: true);

        expect(decision, UnlockDecision.requirePin);
      },
    );
  });
}
