import 'package:kortex/kortex.dart';

import '../../domain/models/home_data.dart';
import '../../../work_orders/domain/ports/work_order_repository_port.dart';
import '../../../work_orders/domain/value_objects/work_order.dart';
import '../../../work_orders/domain/value_objects/work_order_status.dart';

/// Reads local work orders and computes the operational home summary.
final class HomeReadQuery {
  const HomeReadQuery(this._repository);

  final IWorkOrderRepositoryPort _repository;

  Future<IResult<HomeData, ValidationError>> call(DateTime now) async {
    final result = await _repository.findAll();
    return switch (result) {
      Success(:final value) => Success(compute(value, now)),
      Failure(:final value) => Failure(value),
    };
  }

  /// Calculates today's KPIs and the next actionable visits.
  static HomeData compute(List<WorkOrder> items, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    var scheduledToday = 0;
    var inProgress = 0;
    var paused = 0;
    var completedToday = 0;
    final upcoming = <WorkOrder>[];

    for (final workOrder in items) {
      final local = workOrder.scheduledAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      final isToday = !day.isBefore(today) && day.isBefore(tomorrow);
      switch (workOrder.status) {
        case WorkOrderStatus.scheduled:
          if (isToday) scheduledToday++;
        case WorkOrderStatus.inProgress:
          inProgress++;
        case WorkOrderStatus.paused:
          paused++;
        case WorkOrderStatus.completed:
          if (isToday) completedToday++;
        case WorkOrderStatus.cancelled:
          break;
      }

      final actionable =
          workOrder.status == WorkOrderStatus.inProgress ||
          workOrder.status == WorkOrderStatus.paused;
      final scheduledAhead =
          workOrder.status == WorkOrderStatus.scheduled &&
          !local.isBefore(today);
      if (actionable || scheduledAhead) upcoming.add(workOrder);
    }

    upcoming.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return HomeData(
      scheduledToday: scheduledToday,
      inProgress: inProgress,
      paused: paused,
      completedToday: completedToday,
      upcoming: upcoming.take(5).toList(growable: false),
    );
  }
}
