# Red-Before-Green — Routed Module Contexts

## Red

Command:

```text
puro flutter test test/modules/auth/ test/modules/home/ test/app/
```

Before the context implementation, the contract test failed to compile with:

```text
test/modules/auth/auth_context_test.dart:16:33: Error: The getter 'kortexRoutes' isn't defined for the type 'AuthContext'.
test/modules/auth/auth_context_test.dart:19:41: Error: The getter 'kortexRoutes' isn't defined for the type 'AuthContext'.
test/modules/auth/auth_context_test.dart:21:38: Error: The getter 'kortexRoutes' isn't defined for the type 'AuthContext'.
```

The new assertions required routed-module identity, `KortexRoute` exposure,
and registration of the context routes in the app router.

## Green

Command:

```text
puro flutter test test/modules/auth/auth_context_test.dart test/modules/home/home_context_test.dart
```

Captured result after implementation:

```text
00:00 +4: All tests passed!
```
