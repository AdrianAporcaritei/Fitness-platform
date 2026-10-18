-- Slice 2a: client profile, health notes and goals.

CREATE TABLE client_profile (
    user_id            uuid PRIMARY KEY REFERENCES app_user (id) ON DELETE CASCADE,
    birth_date         date          NOT NULL,
    sex                varchar(10)   NOT NULL,
    height_cm          numeric(4, 1) NOT NULL,
    activity_level     varchar(20)   NOT NULL,
    bmr_formula        varchar(30)   NOT NULL DEFAULT 'MIFFLIN_ST_JEOR',
    dietary_preference varchar(20),
    created_at         timestamptz   NOT NULL DEFAULT now(),
    updated_at         timestamptz   NOT NULL DEFAULT now(),
    CONSTRAINT ck_client_profile_sex CHECK (sex IN ('MALE', 'FEMALE')),
    CONSTRAINT ck_client_profile_height CHECK (height_cm BETWEEN 100.0 AND 250.0),
    CONSTRAINT ck_client_profile_activity_level CHECK (activity_level IN ('SEDENTARY', 'LIGHT', 'MODERATE', 'ACTIVE', 'VERY_ACTIVE')),
    CONSTRAINT ck_client_profile_bmr_formula CHECK (bmr_formula IN ('MIFFLIN_ST_JEOR', 'HARRIS_BENEDICT_ORIGINAL', 'HARRIS_BENEDICT_REVISED', 'KATCH_MCARDLE', 'CUNNINGHAM', 'SCHOFIELD', 'OXFORD')),
    CONSTRAINT ck_client_profile_dietary_preference CHECK (dietary_preference IS NULL OR dietary_preference IN ('VEGETARIAN', 'VEGAN', 'PESCATARIAN'))
);

CREATE TABLE medical_info (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id   uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    type        varchar(20)  NOT NULL,
    description varchar(500) NOT NULL,
    since_date  date,
    active      boolean      NOT NULL DEFAULT true,
    created_by  uuid REFERENCES app_user (id) ON DELETE SET NULL,
    created_at  timestamptz  NOT NULL DEFAULT now(),
    updated_at  timestamptz  NOT NULL DEFAULT now(),
    CONSTRAINT ck_medical_info_type CHECK (type IN ('INJURY', 'LIMITATION', 'OTHER'))
);

CREATE INDEX ix_medical_info_client ON medical_info (client_id);

CREATE TABLE goal (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id    uuid          NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    type         varchar(20)   NOT NULL,
    description  varchar(200),
    start_value  numeric(7, 2),
    target_value numeric(7, 2),
    unit         varchar(10),
    target_date  date,
    status       varchar(20)   NOT NULL DEFAULT 'ACTIVE',
    set_by       uuid REFERENCES app_user (id) ON DELETE SET NULL,
    created_at   timestamptz   NOT NULL DEFAULT now(),
    updated_at   timestamptz   NOT NULL DEFAULT now(),
    closed_at    timestamptz,
    CONSTRAINT ck_goal_type CHECK (type IN ('WEIGHT_LOSS', 'MUSCLE_GAIN', 'MAINTENANCE', 'PERFORMANCE', 'CUSTOM')),
    CONSTRAINT ck_goal_custom_description CHECK (type <> 'CUSTOM' OR description IS NOT NULL),
    CONSTRAINT ck_goal_unit CHECK (unit IS NULL OR unit IN ('KG', 'CM', 'PERCENT')),
    CONSTRAINT ck_goal_values_with_unit CHECK (
        (start_value IS NULL AND target_value IS NULL AND unit IS NULL)
        OR (start_value IS NOT NULL AND target_value IS NOT NULL AND unit IS NOT NULL)),
    CONSTRAINT ck_goal_status CHECK (status IN ('ACTIVE', 'ACHIEVED', 'ABANDONED')),
    CONSTRAINT ck_goal_closed_at CHECK ((status = 'ACTIVE') = (closed_at IS NULL))
);

CREATE INDEX ix_goal_client ON goal (client_id);
