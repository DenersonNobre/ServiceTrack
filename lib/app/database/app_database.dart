// Compatibilidade da API de composição do banco com o Core centralizado.

import 'package:kortex/kortex.dart';

import '../../core/database/core_database.dart';

/// Cria o provider centralizado usado pela composição do aplicativo.
Future<SqliteProvider> createAppDatabase({String? dbName}) =>
    createCoreDatabase(dbName: dbName ?? coreDatabaseName);
