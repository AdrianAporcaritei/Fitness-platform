-- Proof of the accepted legal texts (decision #60)
CREATE TABLE user_consent (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     uuid        NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    type        varchar(20) NOT NULL,
    version     varchar(20) NOT NULL,
    locale      varchar(2)  NOT NULL,
    accepted_at timestamptz NOT NULL,
    CONSTRAINT ck_user_consent_type CHECK (type IN ('TERMS', 'HEALTH_DATA')),
    CONSTRAINT ck_user_consent_locale CHECK (locale IN ('ro', 'en')),
    CONSTRAINT uq_user_consent UNIQUE (user_id, type, version)
);
