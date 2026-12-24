-- Two-factor login (decision #63). enabled_at is null until the first code confirms the key.
CREATE TABLE user_two_factor (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id          uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    secret_encrypted varchar(200) NOT NULL,
    enabled_at       timestamptz,
    last_used_step   bigint,
    created_at       timestamptz  NOT NULL DEFAULT now(),
    updated_at       timestamptz  NOT NULL DEFAULT now(),
    CONSTRAINT uq_user_two_factor_user UNIQUE (user_id)
);

CREATE TABLE two_factor_backup_code (
    id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id    uuid        NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    code_hash  varchar(64) NOT NULL,
    used_at    timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_two_factor_backup_code UNIQUE (user_id, code_hash)
);
