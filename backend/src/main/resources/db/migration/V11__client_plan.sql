ALTER TABLE workout_plan
    ADD COLUMN client_id           uuid REFERENCES app_user (id) ON DELETE CASCADE,
    ADD COLUMN source_template_id  uuid REFERENCES workout_plan (id) ON DELETE SET NULL,
    ADD COLUMN start_date          date,
    ADD COLUMN status              varchar(20),
    ADD COLUMN ended_at            timestamptz,
    ADD CONSTRAINT ck_workout_plan_client_fields CHECK (
        (client_id IS NULL) = (start_date IS NULL) AND (client_id IS NULL) = (status IS NULL)),
    ADD CONSTRAINT ck_workout_plan_start_monday CHECK (start_date IS NULL OR EXTRACT(ISODOW FROM start_date) = 1),
    ADD CONSTRAINT ck_workout_plan_status CHECK (status IS NULL OR status IN ('ACTIVE', 'ENDED')),
    ADD CONSTRAINT ck_workout_plan_ended_at CHECK (
        (status IS NOT DISTINCT FROM 'ENDED' AND ended_at IS NOT NULL) OR (status IS DISTINCT FROM 'ENDED' AND ended_at IS NULL)),
    ADD CONSTRAINT ck_workout_plan_source_template CHECK (source_template_id IS NULL OR client_id IS NOT NULL);

CREATE INDEX ix_workout_plan_client ON workout_plan (client_id) WHERE client_id IS NOT NULL;

ALTER TABLE workout DROP CONSTRAINT ck_workout_plan_not_booking;
