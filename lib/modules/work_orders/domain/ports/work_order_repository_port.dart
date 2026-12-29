// Porta de repositório de Ordens de Serviço (UC-03.01).
//
// SRP: contrato de persistência de OS. Não conhece SQLite/UI.

import 'package:kortex/kortex.dart';

import '../value_objects/work_order.dart';

/// Contrato de persistência de Ordens de Serviço.
abstract interface class IWorkOrderRepositoryPort {
  Future<IResult<WorkOrder, ValidationError>> save(WorkOrder workOrder);
  Future<IResult<List<WorkOrder>, ValidationError>> findAll();
}
