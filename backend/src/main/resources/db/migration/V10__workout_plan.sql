CREATE TABLE workout_plan (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    coach_id    uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    name        varchar(120) NOT NULL,
    description text,
    weeks       smallint     NOT NULL DEFAULT 1,
    created_at  timestamptz  NOT NULL DEFAULT now(),
    updated_at  timestamptz  NOT NULL DEFAULT now(),
    CONSTRAINT ck_workout_plan_weeks CHECK (weeks BETWEEN 1 AND 52)
);

CREATE INDEX ix_workout_plan_coach ON workout_plan (coach_id);

ALTER TABLE workout
    ADD COLUMN workout_plan_id uuid REFERENCES workout_plan (id) ON DELETE CASCADE,
    ADD COLUMN day_index       int,
    ADD CONSTRAINT ck_workout_plan_day CHECK ((workout_plan_id IS NULL) = (day_index IS NULL)),
    ADD CONSTRAINT ck_workout_day_index CHECK (day_index IS NULL OR day_index BETWEEN 0 AND 363),
    ADD CONSTRAINT ck_workout_plan_not_booking CHECK (workout_plan_id IS NULL OR client_id IS NULL);

CREATE INDEX ix_workout_plan_day ON workout (workout_plan_id, day_index) WHERE workout_plan_id IS NOT NULL;
