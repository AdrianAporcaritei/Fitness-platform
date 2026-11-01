ALTER TABLE workout
    ADD COLUMN start_time       time,
    ADD COLUMN duration_minutes smallint,
    ADD CONSTRAINT ck_workout_time CHECK ((start_time IS NULL) = (duration_minutes IS NULL)),
    ADD CONSTRAINT ck_workout_time_booking CHECK (start_time IS NULL OR client_id IS NOT NULL),
    ADD CONSTRAINT ck_workout_duration CHECK (duration_minutes IS NULL OR duration_minutes BETWEEN 5 AND 600);
