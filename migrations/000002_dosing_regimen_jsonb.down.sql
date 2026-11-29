-- Restore dosing_regimen as a separate table and move the JSON data back.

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

INSERT INTO dosing_regimen (
    drug_product_id,
    route,
    indication,
    age_min_months,
    age_max_months,
    weight_min_kg,
    weight_max_kg,
    single_dose_value,
    single_dose_unit,
    single_dose_per_kg,
    daily_dose_value,
    daily_dose_unit,
    daily_dose_per_kg,
    max_single_dose_value,
    max_daily_dose_value,
    frequency_min,
    frequency_max,
    frequency_interval_hours,
    course_min_days,
    course_max_days,
    course_note,
    regimen_text
)
SELECT
    dp.id,
    COALESCE(json_extract(r.value, '$.route'), 'энтеральный'),
    json_extract(r.value, '$.indication'),
    json_extract(r.value, '$.age_min_months'),
    json_extract(r.value, '$.age_max_months'),
    json_extract(r.value, '$.weight_min_kg'),
    json_extract(r.value, '$.weight_max_kg'),
    json_extract(r.value, '$.single_dose_value'),
    json_extract(r.value, '$.single_dose_unit'),
    json_extract(r.value, '$.single_dose_per_kg'),
    json_extract(r.value, '$.daily_dose_value'),
    json_extract(r.value, '$.daily_dose_unit'),
    json_extract(r.value, '$.daily_dose_per_kg'),
    json_extract(r.value, '$.max_single_dose_value'),
    json_extract(r.value, '$.max_daily_dose_value'),
    json_extract(r.value, '$.frequency_min'),
    json_extract(r.value, '$.frequency_max'),
    json_extract(r.value, '$.frequency_interval_hours'),
    json_extract(r.value, '$.course_min_days'),
    json_extract(r.value, '$.course_max_days'),
    json_extract(r.value, '$.course_note'),
    json_extract(r.value, '$.regimen_text')
FROM drug_product AS dp, json_each(dp.dosing_regimen) AS r;

CREATE INDEX idx_dr_drug_product ON dosing_regimen(drug_product_id);

CREATE UNIQUE INDEX uq_dosing_regimen
    ON dosing_regimen(drug_product_id, indication, age_min_months, age_max_months)
    WHERE indication IS NOT NULL;

ALTER TABLE drug_product DROP COLUMN dosing_regimen;
