CREATE TABLE weekly_review (
    id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id  uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    coach_id   uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    week_start date         NOT NULL,
    rating     smallint     NOT NULL,
    message    text         NOT NULL,
    created_at timestamptz  NOT NULL DEFAULT now(),
    updated_at timestamptz  NOT NULL DEFAULT now(),
    CONSTRAINT uq_weekly_review_client_coach_week UNIQUE (client_id, coach_id, week_start),
    CONSTRAINT ck_weekly_review_monday CHECK (extract(isodow from week_start) = 1),
    CONSTRAINT ck_weekly_review_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT ck_weekly_review_message CHECK (char_length(message) BETWEEN 1 AND 2000)
);

CREATE INDEX ix_weekly_review_client_week ON weekly_review (client_id, week_start DESC, created_at DESC);
