INSERT OR IGNORE INTO checklist_items (id, template_id, title, is_required, sort_order)
VALUES
  ('tpl-builtin-instalacao-1', 'tpl-builtin-instalacao', 'Conferir local e infraestrutura elétrica', 1, 0),
  ('tpl-builtin-instalacao-2', 'tpl-builtin-instalacao', 'Fixar unidades interna e externa', 1, 1),
  ('tpl-builtin-instalacao-3', 'tpl-builtin-instalacao', 'Testar refrigeração, drenagem e ruído', 1, 2),
  ('tpl-builtin-manutencao-1', 'tpl-builtin-manutencao', 'Limpar filtros e serpentinas', 1, 0),
  ('tpl-builtin-manutencao-2', 'tpl-builtin-manutencao', 'Medir corrente e tensão do equipamento', 1, 1),
  ('tpl-builtin-manutencao-3', 'tpl-builtin-manutencao', 'Verificar pressão do gás e vazamentos', 1, 2),
  ('tpl-builtin-vistoria-1', 'tpl-builtin-vistoria', 'Registrar estado geral do equipamento', 1, 0),
  ('tpl-builtin-vistoria-2', 'tpl-builtin-vistoria', 'Fotografar pontos críticos e pendências', 1, 1)
