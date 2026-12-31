INSERT OR IGNORE INTO checklist_templates (id, title, created_at, updated_at)
VALUES
  ('tpl-builtin-instalacao', 'Instalação Split', datetime('now'), datetime('now')),
  ('tpl-builtin-manutencao', 'Manutenção Preventiva', datetime('now'), datetime('now')),
  ('tpl-builtin-vistoria', 'Vistoria Rápida', datetime('now'), datetime('now'))
