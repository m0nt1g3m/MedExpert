-- Drug interactions: each side is either an active substance or a pharmacotherapeutic group.

CREATE TABLE drug_interaction (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    substance_a_id  INTEGER,
    group_a_id      INTEGER,
    substance_b_id  INTEGER,
    group_b_id      INTEGER,
    result_text     TEXT NOT NULL,
    FOREIGN KEY(substance_a_id) REFERENCES active_substance(id) ON DELETE CASCADE,
    FOREIGN KEY(group_a_id) REFERENCES pharmacotherapeutic_group(id) ON DELETE CASCADE,
    FOREIGN KEY(substance_b_id) REFERENCES active_substance(id) ON DELETE CASCADE,
    FOREIGN KEY(group_b_id) REFERENCES pharmacotherapeutic_group(id) ON DELETE CASCADE,
    CHECK (
        (substance_a_id IS NOT NULL AND group_a_id IS NULL) OR
        (substance_a_id IS NULL AND group_a_id IS NOT NULL)
    ),
    CHECK (
        (substance_b_id IS NOT NULL AND group_b_id IS NULL) OR
        (substance_b_id IS NULL AND group_b_id IS NOT NULL)
    )
);

CREATE INDEX idx_di_substance_a ON drug_interaction(substance_a_id);
CREATE INDEX idx_di_group_a ON drug_interaction(group_a_id);
CREATE INDEX idx_di_substance_b ON drug_interaction(substance_b_id);
CREATE INDEX idx_di_group_b ON drug_interaction(group_b_id);
