CREATE TABLE notification (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    related_user_id uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    type            varchar(32)  NOT NULL,
    payload         jsonb        NOT NULL,
    channel         varchar(16)  NOT NULL DEFAULT 'IN_APP',
    group_key       varchar(128),
    created_at      timestamptz  NOT NULL DEFAULT now(),
    read_at         timestamptz,
    CONSTRAINT uq_notification_user_group UNIQUE (user_id, group_key),
    CONSTRAINT ck_notification_type CHECK (type IN ('WORKOUT_COMPLETED', 'WORKOUT_SKIPPED', 'RECIPE_CUSTOMIZED',
        'WORKOUT_ASSIGNED', 'MEAL_PLAN_ASSIGNED', 'WEEKLY_REVIEW_POSTED', 'NUTRITION_DAY_REVIEWED')),
    CONSTRAINT ck_notification_channel CHECK (channel IN ('IN_APP'))
);

CREATE INDEX ix_notification_user_created ON notification (user_id, created_at DESC);
CREATE INDEX ix_notification_user_unread ON notification (user_id) WHERE read_at IS NULL;
CREATE INDEX ix_notification_created ON notification (created_at);
-- The cascade from a deleted client scans it.
CREATE INDEX ix_notification_related ON notification (related_user_id);
