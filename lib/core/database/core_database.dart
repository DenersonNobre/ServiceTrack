import 'package:flutter/services.dart' show rootBundle;
import 'package:kortex/kortex.dart';

/// Assets SQL da migration inicial (v1), em ordem determinística.
///
/// Cada arquivo contém um único statement SQL (sem split por `;`).
const List<String> coreDatabaseV001Assets = <String>[
  'lib/core/database/migrations/v001/001_customers.sql',
  'lib/core/database/migrations/v001/002_customers_indexes.sql',
  'lib/core/database/migrations/v001/003_customers_document_index.sql',
  'lib/core/database/migrations/v001/010_service_locations.sql',
  'lib/core/database/migrations/v001/011_service_locations_index.sql',
  'lib/core/database/migrations/v001/020_work_orders.sql',
  'lib/core/database/migrations/v001/021_work_orders_indexes.sql',
  'lib/core/database/migrations/v001/022_work_orders_status_index.sql',
  'lib/core/database/migrations/v001/030_checklist_templates.sql',
  'lib/core/database/migrations/v001/031_checklist_items.sql',
  'lib/core/database/migrations/v001/032_checklist_items_index.sql',
  'lib/core/database/migrations/v001/033_checklist_answers.sql',
  'lib/core/database/migrations/v001/034_checklist_answers_index.sql',
  'lib/core/database/migrations/v001/040_checklist_seed_templates.sql',
  'lib/core/database/migrations/v001/041_checklist_seed_items.sql',
  'lib/core/database/migrations/v001/050_app_settings.sql',
];

/// Nome padrão do banco centralizado (fresh start, preserva `service_track.db`).
const String coreDatabaseName = 'service_track_v1.db';

/// Carrega os scripts SQL da v001 na ordem declarada.
Future<List<String>> loadCoreDatabaseV001Scripts({
  Future<String> Function(String assetPath)? loadAsset,
}) async {
  final loader = loadAsset ?? rootBundle.loadString;
  final scripts = <String>[];
  for (final assetPath in coreDatabaseV001Assets) {
    final sql = (await loader(assetPath)).trim();
    if (sql.isEmpty) {
      throw StateError('Asset SQL vazio: $assetPath');
    }
    scripts.add(sql);
  }
  return scripts;
}

/// Cria o [SqliteProvider] centralizado (schema v1 consolidado).
Future<SqliteProvider> createCoreDatabase({
  String dbName = coreDatabaseName,
  Future<String> Function(String assetPath)? loadAsset,
}) async {
  final scripts = await loadCoreDatabaseV001Scripts(loadAsset: loadAsset);
  return SqliteProvider(
    dbName: dbName,
    dbVersion: 1,
    migrations: [
      Migration(version: 1, scripts: scripts),
    ],
  );
}
