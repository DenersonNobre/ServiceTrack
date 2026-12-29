# Evidência Red-Before-Green — recuperação por credencial do dispositivo

Teste: `revalida credencial ao confirmar PIN e nao redefine apos cancelamento`.
O fake retorna sucesso na etapa inicial e cancelamento na revalidação.

## Red

Estado temporário: `PinRecoveryUseCases.recoverWithDeviceCredential` chamava diretamente `_repository.resetPin`.

Comando:

```powershell
puro flutter test test/modules/auth/ui/pin_recovery_uc0104_test.dart --plain-name "revalida credencial ao confirmar PIN e nao redefine apos cancelamento"
```

Exit code: `1`

Saída observada:

```text
Expected: <2>
  Actual: <1>
The test description was:
  revalida credencial ao confirmar PIN e nao redefine apos cancelamento
00:04 +0 -1: UC-01.04 - Recuperação de PIN revalida credencial ao confirmar PIN e nao redefine apos cancelamento [E]
```

## Green

Estado restaurado: a facade encaminha `recoverWithDeviceCredential` para `PinRecoveryCommand.recoverWithDeviceCredential`.

Comando:

```powershell
puro flutter test test/modules/auth/ui/pin_recovery_uc0104_test.dart --plain-name "revalida credencial ao confirmar PIN e nao redefine apos cancelamento"
```

Exit code: `0`

Saída observada:

```text
00:00 +0: UC-01.04 - Recuperação de PIN revalida credencial ao confirmar PIN e nao redefine apos cancelamento
00:06 +1: All tests passed!
```
