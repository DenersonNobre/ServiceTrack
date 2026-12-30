import 'package:flutter_test/flutter_test.dart';
import 'package:kortex/kortex.dart';
import 'package:service_track/app/app_module.dart';
import 'package:service_track/modules/auth/auth_context.dart';

void main() {
  test(
    'AuthContext is composed by AppModule and supplies AppRouter routes',
    () {
      final module = AppModule();

      expect(module.modules, hasLength(1));
      expect(module.modules.single, isA<AuthContext>());
      expect(module.appRouter.authContext, same(module.authContext));
      expect(module.authContext, isA<IKortexModule>());
    },
  );
}
