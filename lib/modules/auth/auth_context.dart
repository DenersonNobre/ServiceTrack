import 'package:kortex/kortex.dart';

import '../../app/app_services.dart';
import 'features/auth_routes.dart';

/// Kortex module composition for local authentication.
///
/// Authentication controllers stay route scoped; this context owns the route
/// bindings that create those controllers and their local service adapters.
final class AuthContext extends IKortexModule {
  AuthContext({required this.routes});

  factory AuthContext.fromServices(AppServices services) => AuthContext(
    routes: AuthRoutes.fromServices(services),
  );

  final AuthRoutes routes;
}
