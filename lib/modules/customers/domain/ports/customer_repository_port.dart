// Porta de repositório de clientes (UC-02.01).
//
// SRP: contrato de persistência de clientes. Não conhece SQLite/UI.

import 'package:kortex/kortex.dart';

import '../value_objects/customer.dart';

/// Contrato de persistência de clientes.
abstract interface class ICustomerRepositoryPort {
  Future<IResult<Customer, ValidationError>> save(Customer customer);
  Future<IResult<Customer?, ValidationError>> findById(String id);
  Future<IResult<List<Customer>, ValidationError>> findAll();
  Future<IResult<bool, ValidationError>> delete(String id);
}
