CREATE TABLE task (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id    uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    coach_id     uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    title        varchar(200) NOT NULL,
    description  text,
    due_date     date,
    status       varchar(16)  NOT NULL,
    completed_at timestamptz,
    created_at   timestamptz  NOT NULL DEFAULT now(),
    updated_at   timestamptz  NOT NULL DEFAULT now(),
    CONSTRAINT ck_task_status CHECK (status IN ('OPEN', 'DONE', 'CANCELLED')),
    CONSTRAINT ck_task_title CHECK (char_length(title) BETWEEN 1 AND 200),
    CONSTRAINT ck_task_description CHECK (description IS NULL OR char_length(description) BETWEEN 1 AND 2000),
    CONSTRAINT ck_task_completed CHECK ((status = 'DONE') = (completed_at IS NOT NULL))
);

CREATE INDEX ix_task_client_status_due ON task (client_id, status, due_date);
-- The cascade from a deleted coach scans it.
CREATE INDEX ix_task_coach ON task (coach_id);

ALTER TABLE notification DROP CONSTRAINT ck_notification_type;
ALTER TABLE notification ADD CONSTRAINT ck_notification_type CHECK (type IN ('WORKOUT_COMPLETED', 'WORKOUT_SKIPPED',
    'RECIPE_CUSTOMIZED', 'WORKOUT_ASSIGNED', 'MEAL_PLAN_ASSIGNED', 'WEEKLY_REVIEW_POSTED', 'NUTRITION_DAY_REVIEWED',
    'TASK_ASSIGNED', 'TASK_COMPLETED'));
