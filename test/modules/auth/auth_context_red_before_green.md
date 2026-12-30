# Evidence: AuthContext Red Before Green

The focused test was added before `lib/modules/auth/auth_context.dart` and run
with:

```text
flutter test test/modules/auth/auth_context_test.dart
```

Observed compiler failure:

```text
test/modules/auth/auth_context_test.dart:4:8: Error: Error when reading 'lib/modules/auth/auth_context.dart': O sistema não pode encontrar o arquivo especificado
import 'package:service_track/modules/auth/auth_context.dart';
       ^
```

The file was then implemented, and the focused test passed with
`puro flutter test test/modules/auth/auth_context_test.dart`.

The terminal run timestamp was not captured.

## OPS-AUTH-CONTEXT extraction evidence

The existing route widget test was changed to construct `AuthContext` and call
its onboarding, lock, and recovery bindings before the implementation moved.
The command was:

```text
puro flutter test test/modules/auth/ui/auth_routes_test.dart
```

It failed to compile because `AuthContext` did not accept
`credentialRepository`, and did not expose `onboarding`, `lock`, or `recovery`.
The process was interrupted after those compiler errors; the observed exit code
was 1. No tests ran in this Red attempt.

After the extraction, the focused widget test printed all three cases as passed
and `All tests passed!`. The process did not terminate on its own and was
interrupted; the observed exit code was 1. A separate run including
`test/modules/auth/auth_context_test.dart` also printed `All tests passed!` but
was interrupted with exit code 1. These runs show the assertions passed, but do
not establish a successful command exit code. A completed Green run with exit
code 0 remains pending.
