-- Account profile (decision #65): a chosen avatar, and email changes confirmed from the new address.
ALTER TABLE app_user
    ADD COLUMN avatar varchar(40),
    ADD CONSTRAINT ck_app_user_avatar CHECK (avatar ~ '^[a-z0-9_-]{1,40}$');

ALTER TABLE user_action_token
    ADD COLUMN new_email varchar(320),
    DROP CONSTRAINT ck_user_action_token_purpose,
    ADD CONSTRAINT ck_user_action_token_purpose
        CHECK (purpose IN ('EMAIL_VERIFICATION', 'PASSWORD_RESET', 'EMAIL_CHANGE')),
    ADD CONSTRAINT ck_user_action_token_new_email_lower CHECK (new_email = lower(new_email)),
    ADD CONSTRAINT ck_user_action_token_new_email CHECK ((purpose = 'EMAIL_CHANGE') = (new_email IS NOT NULL));
