CREATE TABLE nutrition_day_review (
    id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id  uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    coach_id   uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    day        date         NOT NULL,
    verdict    varchar(16)  NOT NULL,
    message    text,
    created_at timestamptz  NOT NULL DEFAULT now(),
    updated_at timestamptz  NOT NULL DEFAULT now(),
    CONSTRAINT uq_nutrition_day_review_client_coach_day UNIQUE (client_id, coach_id, day),
    CONSTRAINT ck_nutrition_day_review_verdict CHECK (verdict IN ('ON_TRACK', 'PARTLY', 'OFF_TRACK')),
    CONSTRAINT ck_nutrition_day_review_message CHECK (message IS NULL OR char_length(message) BETWEEN 1 AND 2000)
);

CREATE INDEX ix_nutrition_day_review_client_day ON nutrition_day_review (client_id, day);
