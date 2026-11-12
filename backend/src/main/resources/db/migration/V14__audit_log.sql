CREATE TABLE audit_log (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    actor_user_id   uuid REFERENCES app_user (id) ON DELETE SET NULL,
    action          varchar(32) NOT NULL,
    entity_type     varchar(32) NOT NULL,
    entity_id       uuid,
    subject_user_id uuid REFERENCES app_user (id) ON DELETE SET NULL,
    ip_address      inet,
    details         jsonb,
    occurred_at     timestamptz NOT NULL,
    CONSTRAINT ck_audit_action CHECK (action IN
        ('CREATE', 'UPDATE', 'DELETE', 'LOGIN', 'LOGIN_FAILED', 'ACCESS_MEDICAL_INFO')),
    CONSTRAINT ck_audit_entity_type CHECK (entity_type IN
        ('app_user', 'client_profile', 'medical_info', 'goal', 'progress_measurement', 'coach_client'))
);

CREATE INDEX ix_audit_log_subject ON audit_log (subject_user_id, occurred_at);
CREATE INDEX ix_audit_log_actor ON audit_log (actor_user_id);
