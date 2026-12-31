CREATE TABLE IF NOT EXISTS checklist_answers (
  work_order_id TEXT NOT NULL,
  item_id TEXT NOT NULL,
  status TEXT NOT NULL,
  notes TEXT NOT NULL DEFAULT '',
  answered_at_utc TEXT NOT NULL,
  PRIMARY KEY (work_order_id, item_id)
)
