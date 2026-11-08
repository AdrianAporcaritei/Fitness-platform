ALTER TABLE workout
    ADD COLUMN started_at         timestamptz,
    ADD COLUMN completed_at       timestamptz,
    ADD COLUMN client_notes       text,
    ADD COLUMN perceived_exertion smallint,
    ADD CONSTRAINT ck_workout_client_notes CHECK (client_notes IS NULL OR length(client_notes) <= 2000),
    ADD CONSTRAINT ck_workout_perceived_exertion CHECK (perceived_exertion IS NULL OR perceived_exertion BETWEEN 1 AND 10),
    ADD CONSTRAINT ck_workout_started_at CHECK ((started_at IS NOT NULL) = (status IN ('IN_PROGRESS', 'COMPLETED'))),
    ADD CONSTRAINT ck_workout_completed_at CHECK ((completed_at IS NOT NULL) = (status = 'COMPLETED'));

ALTER TABLE workout_set
    ADD COLUMN actual_reps      int,
    ADD COLUMN actual_weight_kg numeric(6,2),
    ADD COLUMN actual_rpe       numeric(3,1),
    ADD COLUMN completed_at     timestamptz,
    ADD CONSTRAINT ck_workout_set_actual_reps CHECK (actual_reps IS NULL OR actual_reps BETWEEN 0 AND 100),
    ADD CONSTRAINT ck_workout_set_actual_weight CHECK (actual_weight_kg IS NULL OR actual_weight_kg BETWEEN 0 AND 1000),
    ADD CONSTRAINT ck_workout_set_actual_rpe CHECK (actual_rpe IS NULL
        OR (actual_rpe BETWEEN 1 AND 10 AND actual_rpe * 2 = trunc(actual_rpe * 2))),
    -- ticked = completed_at set and actual_reps set; unticked = no actual values
    ADD CONSTRAINT ck_workout_set_done CHECK (
        (completed_at IS NOT NULL AND actual_reps IS NOT NULL)
        OR (completed_at IS NULL AND actual_reps IS NULL AND actual_weight_kg IS NULL AND actual_rpe IS NULL));

CREATE TABLE feedback (
    id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    workout_id uuid        NOT NULL UNIQUE REFERENCES workout (id) ON DELETE CASCADE,
    client_id  uuid        NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    coach_id   uuid        NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    rating     smallint    NOT NULL,
    comment    text,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_feedback_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT ck_feedback_comment CHECK (comment IS NULL OR length(comment) <= 2000)
);

CREATE INDEX ix_feedback_client ON feedback (client_id);
CREATE INDEX ix_feedback_coach ON feedback (coach_id);
