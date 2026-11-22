CREATE TABLE nutrition_target (
    id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id  uuid          NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    valid_from date          NOT NULL,
    valid_to   date,
    kcal       int           NOT NULL,
    protein_g  numeric(5, 1) NOT NULL,
    carbs_g    numeric(5, 1) NOT NULL,
    fat_g      numeric(5, 1) NOT NULL,
    origin     varchar(20)   NOT NULL,
    set_by     uuid REFERENCES app_user (id) ON DELETE SET NULL,
    created_at timestamptz   NOT NULL DEFAULT now(),
    CONSTRAINT ck_nutrition_target_kcal CHECK (kcal BETWEEN 800 AND 6000),
    CONSTRAINT ck_nutrition_target_protein CHECK (protein_g BETWEEN 0 AND 1000),
    CONSTRAINT ck_nutrition_target_carbs CHECK (carbs_g BETWEEN 0 AND 1000),
    CONSTRAINT ck_nutrition_target_fat CHECK (fat_g BETWEEN 0 AND 1000),
    CONSTRAINT ck_nutrition_target_origin CHECK (origin IN ('CALCULATED', 'MANUAL_OVERRIDE')),
    CONSTRAINT ck_nutrition_target_range CHECK (valid_to IS NULL OR valid_to >= valid_from),
    CONSTRAINT uq_nutrition_target_day UNIQUE (client_id, valid_from)
);

-- At most one target in force per client.
CREATE UNIQUE INDEX ux_nutrition_target_current ON nutrition_target (client_id) WHERE valid_to IS NULL;
CREATE INDEX ix_nutrition_target_client ON nutrition_target (client_id, valid_from DESC);

CREATE TABLE calculation (
    id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    nutrition_target_id uuid          NOT NULL UNIQUE REFERENCES nutrition_target (id) ON DELETE CASCADE,
    formula             varchar(30)   NOT NULL,
    inputs              jsonb         NOT NULL,
    bmr                 numeric(6, 1) NOT NULL,
    tdee                numeric(6, 1) NOT NULL,
    goal_adjustment_kcal int          NOT NULL,
    macro_split         jsonb         NOT NULL,
    calculated_at       timestamptz   NOT NULL,
    CONSTRAINT ck_calculation_formula CHECK (formula IN ('MIFFLIN_ST_JEOR', 'HARRIS_BENEDICT_ORIGINAL',
        'HARRIS_BENEDICT_REVISED', 'KATCH_MCARDLE', 'CUNNINGHAM', 'SCHOFIELD', 'OXFORD'))
);
