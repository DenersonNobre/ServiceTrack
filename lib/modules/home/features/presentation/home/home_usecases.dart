import 'package:kortex/kortex.dart';

import '../../usecases/home_read_query.dart';
import '../../../domain/models/home_data.dart';
import '../../../../work_orders/domain/ports/work_order_repository_port.dart';

/// Facade of use cases consumed by the home controller.
final class HomeUseCases implements IKortexUseCases {
  HomeUseCases(IWorkOrderRepositoryPort repository)
    : _read = HomeReadQuery(repository);

  final HomeReadQuery _read;

  Future<IResult<HomeData, ValidationError>> load(DateTime now) => _read(now);
}
