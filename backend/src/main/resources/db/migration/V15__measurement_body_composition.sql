ALTER TABLE progress_measurement
    ADD COLUMN fat_mass_kg     numeric(4, 1),
    ADD COLUMN muscle_mass_pct numeric(4, 1),
    ADD COLUMN muscle_mass_kg  numeric(4, 1),
    ADD CONSTRAINT ck_measurement_fat_mass CHECK (fat_mass_kg IS NULL OR fat_mass_kg BETWEEN 1 AND 300),
    ADD CONSTRAINT ck_measurement_muscle_pct CHECK (muscle_mass_pct IS NULL OR muscle_mass_pct BETWEEN 10 AND 90),
    ADD CONSTRAINT ck_measurement_muscle_mass CHECK (muscle_mass_kg IS NULL OR muscle_mass_kg BETWEEN 5 AND 250),
    DROP CONSTRAINT ck_measurement_has_value,
    ADD CONSTRAINT ck_measurement_has_value CHECK (num_nonnulls(weight_kg, body_fat_pct, fat_mass_kg, muscle_mass_pct,
        muscle_mass_kg, waist_cm, hips_cm, chest_cm, arm_cm, thigh_cm) >= 1);
