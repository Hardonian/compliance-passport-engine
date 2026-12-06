-- SPDX-License-Identifier: Apache-2.0
-- Fallback SQL DDL for SQLite/Turso/Supabase direct migrations.

CREATE TABLE IF NOT EXISTS compliance_audits (
  id TEXT PRIMARY KEY,
  domain TEXT NOT NULL CHECK (domain IN ('epr-eu', 'ad-policy', 'supplier-passport')),
  entity_ref TEXT NOT NULL,
  passed INTEGER NOT NULL CHECK (passed IN (0, 1)),
  violations_json TEXT NOT NULL,
  audit_receipt_sha256 TEXT NOT NULL UNIQUE CHECK (length(audit_receipt_sha256) = 64),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);
