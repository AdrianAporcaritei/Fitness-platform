-- Server-wide settings an admin can change. No row means the environment value applies.
CREATE TABLE app_setting (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    setting_key varchar(64)  NOT NULL,
    value       varchar(200) NOT NULL,
    updated_by  uuid REFERENCES app_user (id) ON DELETE SET NULL,
    created_at  timestamptz  NOT NULL DEFAULT now(),
    updated_at  timestamptz  NOT NULL DEFAULT now(),
    CONSTRAINT uq_app_setting_key UNIQUE (setting_key),
    CONSTRAINT ck_app_setting_key CHECK (setting_key IN ('COACH_SIGNUP_ENABLED')),
    CONSTRAINT ck_app_setting_value CHECK (setting_key <> 'COACH_SIGNUP_ENABLED' OR value IN ('true', 'false'))
);

ALTER TABLE audit_log DROP CONSTRAINT ck_audit_entity_type;
ALTER TABLE audit_log ADD CONSTRAINT ck_audit_entity_type CHECK (entity_type IN
    ('app_user', 'client_profile', 'medical_info', 'goal', 'progress_measurement', 'coach_client', 'app_setting'));
