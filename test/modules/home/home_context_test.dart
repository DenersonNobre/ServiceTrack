import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kortex/kortex.dart';
import 'package:service_track/modules/home/home_context.dart';
import 'package:service_track/modules/work_orders/domain/ports/work_order_repository_port.dart';
import 'package:service_track/modules/work_orders/domain/value_objects/work_order.dart';

class _FakeWorkOrderRepository implements IWorkOrderRepositoryPort {
  @override
  Future<IResult<List<WorkOrder>, ValidationError>> findAll() async =>
      const Success<List<WorkOrder>, ValidationError>([]);

  @override
  Future<IResult<WorkOrder, ValidationError>> save(WorkOrder workOrder) async =>
      throw UnimplementedError();
}

void main() {
  test('HomeContext is a Kortex module with its route bindings', () {
    final context = HomeContext(
      workOrderRepository: _FakeWorkOrderRepository(),
    );

    expect(context, isA<IKortexRoutedModule>());
    expect(context.workOrderRepository, isA<IWorkOrderRepositoryPort>());
    expect(context.kortexRoutes, hasLength(1));
    expect(context.routes, hasLength(1));
    expect(
      context.routes.map((route) => (route as GoRoute).path),
      context.kortexRoutes.map((route) => route.path),
    );
  });
}
