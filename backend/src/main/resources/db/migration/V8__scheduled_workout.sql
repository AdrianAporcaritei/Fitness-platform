ALTER TABLE workout
    ADD COLUMN client_id      uuid REFERENCES app_user (id) ON DELETE CASCADE,
    ADD COLUMN scheduled_date date,
    ADD COLUMN status         varchar(20) NOT NULL DEFAULT 'PLANNED',
    ADD CONSTRAINT ck_workout_booking CHECK ((client_id IS NULL) = (scheduled_date IS NULL)),
    ADD CONSTRAINT ck_workout_status CHECK (status IN ('PLANNED', 'IN_PROGRESS', 'COMPLETED', 'SKIPPED'));

CREATE INDEX ix_workout_coach_scheduled ON workout (coach_id, scheduled_date) WHERE client_id IS NOT NULL;
CREATE INDEX ix_workout_client ON workout (client_id) WHERE client_id IS NOT NULL;
