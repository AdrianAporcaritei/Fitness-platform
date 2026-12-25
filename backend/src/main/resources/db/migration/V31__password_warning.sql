-- Right password, second step not completed (decision #64). One row per account and address, for minutes only.
CREATE TABLE unfinished_sign_in (
    id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id    uuid        NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    ip         varchar(45) NOT NULL,
    started_at timestamptz NOT NULL,
    CONSTRAINT uq_unfinished_sign_in UNIQUE (user_id, ip)
);

ALTER TABLE user_two_factor ADD COLUMN password_warned_at timestamptz;
