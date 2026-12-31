/// Nomes canônicos das tabelas do banco centralizado.
///
/// Nomes usados pelos repositórios Dart; os assets SQL declaram o schema.
abstract final class DatabaseTables {
  static const customers = 'customers';
  static const serviceLocations = 'service_locations';
  static const workOrders = 'work_orders';
  static const checklistTemplates = 'checklist_templates';
  static const checklistItems = 'checklist_items';
  static const checklistAnswers = 'checklist_answers';
  static const appSettings = 'app_settings';
}
