-- Drizzle cannot express ON DELETE SET NULL with a column list, so this migration owns the key.
ALTER TABLE content.claim_evidence
  ADD CONSTRAINT claim_evidence_group_fk FOREIGN KEY (group_id, claim_id)
  REFERENCES content.claim_evidence_group (id, claim_id) ON DELETE SET NULL (group_id);
