CREATE TABLE progress_measurement (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id    uuid          NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    measured_on  date          NOT NULL,
    weight_kg    numeric(5, 2),
    body_fat_pct numeric(4, 1),
    waist_cm     numeric(4, 1),
    hips_cm      numeric(4, 1),
    chest_cm     numeric(4, 1),
    arm_cm       numeric(4, 1),
    thigh_cm     numeric(4, 1),
    notes        varchar(1000),
    recorded_by  uuid REFERENCES app_user (id) ON DELETE SET NULL,
    created_at   timestamptz   NOT NULL DEFAULT now(),
    updated_at   timestamptz   NOT NULL DEFAULT now(),
    CONSTRAINT ck_measurement_weight CHECK (weight_kg IS NULL OR weight_kg BETWEEN 20 AND 400),
    CONSTRAINT ck_measurement_body_fat CHECK (body_fat_pct IS NULL OR body_fat_pct BETWEEN 2 AND 70),
    CONSTRAINT ck_measurement_waist CHECK (waist_cm IS NULL OR waist_cm BETWEEN 10 AND 300),
    CONSTRAINT ck_measurement_hips CHECK (hips_cm IS NULL OR hips_cm BETWEEN 10 AND 300),
    CONSTRAINT ck_measurement_chest CHECK (chest_cm IS NULL OR chest_cm BETWEEN 10 AND 300),
    CONSTRAINT ck_measurement_arm CHECK (arm_cm IS NULL OR arm_cm BETWEEN 10 AND 300),
    CONSTRAINT ck_measurement_thigh CHECK (thigh_cm IS NULL OR thigh_cm BETWEEN 10 AND 300),
    CONSTRAINT ck_measurement_has_value CHECK (num_nonnulls(weight_kg, body_fat_pct, waist_cm, hips_cm,
        chest_cm, arm_cm, thigh_cm) >= 1)
);

CREATE INDEX ix_measurement_client_day ON progress_measurement (client_id, measured_on DESC, created_at DESC);
