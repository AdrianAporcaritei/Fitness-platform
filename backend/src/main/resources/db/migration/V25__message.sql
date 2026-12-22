CREATE TABLE message (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    coach_client_id uuid        NOT NULL REFERENCES coach_client (id) ON DELETE CASCADE,
    sender_id       uuid        NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    body            text        NOT NULL,
    sent_at         timestamptz NOT NULL DEFAULT now(),
    read_at         timestamptz,
    CONSTRAINT ck_message_body CHECK (char_length(body) BETWEEN 1 AND 2000)
);

CREATE INDEX ix_message_conversation_sent ON message (coach_client_id, sent_at DESC, id DESC);
CREATE INDEX ix_message_unread ON message (coach_client_id, sender_id) WHERE read_at IS NULL;
