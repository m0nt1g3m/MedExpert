ALTER TABLE drug_product
    ADD COLUMN dosing_regimen JSONB NOT NULL DEFAULT '[]';

UPDATE drug_product
SET dosing_regimen = (
    SELECT json_group_array(
        json_object(
            'route',                    dr.route,
            'indication',               dr.indication,
            'age_min_months',           dr.age_min_months,
            'age_max_months',           dr.age_max_months,
            'weight_min_kg',            dr.weight_min_kg,
            'weight_max_kg',            dr.weight_max_kg,
            'single_dose_value',        dr.single_dose_value,
            'single_dose_unit',         dr.single_dose_unit,
            'single_dose_per_kg',       dr.single_dose_per_kg,
            'daily_dose_value',         dr.daily_dose_value,
            'daily_dose_unit',          dr.daily_dose_unit,
            'daily_dose_per_kg',        dr.daily_dose_per_kg,
            'max_single_dose_value',    dr.max_single_dose_value,
            'max_daily_dose_value',     dr.max_daily_dose_value,
            'frequency_min',            dr.frequency_min,
            'frequency_max',            dr.frequency_max,
            'frequency_interval_hours', dr.frequency_interval_hours,
            'course_min_days',          dr.course_min_days,
            'course_max_days',          dr.course_max_days,
            'course_note',              dr.course_note,
            'regimen_text',             dr.regimen_text
        )
    )
    FROM (
        SELECT *
        FROM dosing_regimen
        ORDER BY id
    ) AS dr
    WHERE dr.drug_product_id = drug_product.id
)
WHERE EXISTS (
    SELECT 1 FROM dosing_regimen WHERE drug_product_id = drug_product.id
);

DROP TABLE dosing_regimen;
