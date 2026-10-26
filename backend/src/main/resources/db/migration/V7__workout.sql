CREATE TABLE workout (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    coach_id    uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    name        varchar(120) NOT NULL,
    description text,
    created_at  timestamptz  NOT NULL DEFAULT now(),
    updated_at  timestamptz  NOT NULL DEFAULT now()
);

CREATE INDEX ix_workout_coach ON workout (coach_id);

CREATE TABLE workout_exercise (
    id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    workout_id     uuid NOT NULL REFERENCES workout (id) ON DELETE CASCADE,
    exercise_id    uuid NOT NULL REFERENCES exercise (id) DEFERRABLE INITIALLY DEFERRED,
    position       int  NOT NULL,
    superset_group int,
    rest_seconds   int,
    coach_notes    text,
    CONSTRAINT ck_workout_exercise_position CHECK (position >= 1),
    CONSTRAINT ck_workout_exercise_superset CHECK (superset_group IS NULL OR superset_group >= 1),
    CONSTRAINT ck_workout_exercise_rest CHECK (rest_seconds IS NULL OR rest_seconds BETWEEN 0 AND 600),
    CONSTRAINT uq_workout_exercise_position UNIQUE (workout_id, position)
);

CREATE INDEX ix_workout_exercise_exercise ON workout_exercise (exercise_id);

CREATE TABLE workout_set (
    id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    workout_exercise_id uuid        NOT NULL REFERENCES workout_exercise (id) ON DELETE CASCADE,
    set_number          int         NOT NULL,
    set_type            varchar(20) NOT NULL,
    planned_reps        int         NOT NULL,
    planned_weight_kg   numeric(6,2),
    planned_rpe         numeric(3,1),
    CONSTRAINT ck_workout_set_number CHECK (set_number >= 1),
    CONSTRAINT ck_workout_set_type CHECK (set_type IN ('WARMUP', 'WORKING', 'DROP', 'FAILURE')),
    CONSTRAINT ck_workout_set_reps CHECK (planned_reps BETWEEN 1 AND 100),
    CONSTRAINT ck_workout_set_weight CHECK (planned_weight_kg IS NULL OR planned_weight_kg BETWEEN 0 AND 1000),
    CONSTRAINT ck_workout_set_rpe CHECK (planned_rpe IS NULL
        OR (planned_rpe BETWEEN 1 AND 10 AND planned_rpe * 2 = trunc(planned_rpe * 2))),
    CONSTRAINT uq_workout_set_number UNIQUE (workout_exercise_id, set_number)
);
