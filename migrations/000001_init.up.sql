PRAGMA foreign_keys = ON;

CREATE TABLE trade_name (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    name            TEXT NOT NULL UNIQUE,
    name_latin      TEXT,
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE dosage_form (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    name            TEXT NOT NULL,
    route           TEXT NOT NULL DEFAULT 'энтеральный',
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE active_substance (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    type            TEXT NOT NULL DEFAULT 'МНН',
    name_ru         TEXT NOT NULL UNIQUE,
    name_latin      TEXT NOT NULL UNIQUE,
    name_en         TEXT,
    description     TEXT,
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE pharmacotherapeutic_group (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    parent_id       INTEGER,
    name_ru         TEXT NOT NULL,
    name_en         TEXT,
    level           INTEGER NOT NULL DEFAULT 1,
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(parent_id) REFERENCES pharmacotherapeutic_group(id) ON DELETE CASCADE
);

CREATE TABLE drug_product (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    trade_name_id       INTEGER NOT NULL,
    dosage_form_id      INTEGER NOT NULL,
    strength_value      REAL,
    strength_unit       TEXT,
    strength_per_volume TEXT,
    pack_size           REAL,
    pack_unit           TEXT,
    min_age_months      INTEGER,
    max_age_years       INTEGER,
    notes               TEXT,
    created_at          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(trade_name_id) REFERENCES trade_name(id) ON DELETE CASCADE,
    FOREIGN KEY(dosage_form_id) REFERENCES dosage_form(id) ON DELETE CASCADE
);

CREATE TABLE dosing_regimen (
    id                      INTEGER PRIMARY KEY AUTOINCREMENT,
    drug_product_id         INTEGER NOT NULL,
    route                   TEXT NOT NULL DEFAULT 'энтеральный',
    indication              TEXT,
    age_min_months          INTEGER,
    age_max_months          INTEGER,
    weight_min_kg           REAL,
    weight_max_kg           REAL,
    single_dose_value       REAL,
    single_dose_unit        TEXT,
    single_dose_per_kg      REAL,
    daily_dose_value        REAL,
    daily_dose_unit         TEXT,
    daily_dose_per_kg       REAL,
    max_single_dose_value   REAL,
    max_daily_dose_value    REAL,
    frequency_min           INTEGER,
    frequency_max           INTEGER,
    frequency_interval_hours INTEGER,
    course_min_days         INTEGER,
    course_max_days         INTEGER,
    course_note             TEXT,
    regimen_text            TEXT NOT NULL,
    created_at              DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(drug_product_id) REFERENCES drug_product(id) ON DELETE CASCADE
);

CREATE TABLE product_active_substance (
    id                      INTEGER PRIMARY KEY AUTOINCREMENT,
    drug_product_id         INTEGER NOT NULL,
    active_substance_id     INTEGER NOT NULL,
    is_primary              INTEGER NOT NULL DEFAULT 0 CHECK (is_primary IN (0, 1)),
    component_dose_value    REAL,
    component_dose_unit     TEXT,
    FOREIGN KEY(drug_product_id) REFERENCES drug_product(id) ON DELETE CASCADE,
    FOREIGN KEY(active_substance_id) REFERENCES active_substance(id) ON DELETE CASCADE,
    UNIQUE(drug_product_id, active_substance_id)
);

CREATE TABLE product_group (
    id                              INTEGER PRIMARY KEY AUTOINCREMENT,
    drug_product_id                 INTEGER NOT NULL,
    pharmacotherapeutic_group_id    INTEGER NOT NULL,
    is_primary                      INTEGER NOT NULL DEFAULT 0 CHECK (is_primary IN (0, 1)),
    FOREIGN KEY(drug_product_id) REFERENCES drug_product(id) ON DELETE CASCADE,
    FOREIGN KEY(pharmacotherapeutic_group_id) REFERENCES pharmacotherapeutic_group(id) ON DELETE CASCADE,
    UNIQUE(drug_product_id, pharmacotherapeutic_group_id)
);

CREATE INDEX idx_tn_name ON trade_name(name);
CREATE INDEX idx_as_name_ru ON active_substance(name_ru);
CREATE INDEX idx_pg_name_ru ON pharmacotherapeutic_group(name_ru);

CREATE INDEX idx_dp_trade_name ON drug_product(trade_name_id);
CREATE INDEX idx_dp_dosage_form ON drug_product(dosage_form_id);
CREATE INDEX idx_dr_drug_product ON dosing_regimen(drug_product_id);

CREATE UNIQUE INDEX uq_group_name_level ON pharmacotherapeutic_group(name_ru, level);
CREATE UNIQUE INDEX uq_drug_product_sku
    ON drug_product(trade_name_id, dosage_form_id, strength_value, strength_unit);
CREATE UNIQUE INDEX uq_dosing_regimen
    ON dosing_regimen(drug_product_id, indication, age_min_months, age_max_months)
    WHERE indication IS NOT NULL;