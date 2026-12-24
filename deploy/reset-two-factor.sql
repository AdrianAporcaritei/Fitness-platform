-- Turns two-factor login off for an account that is locked out of it, and signs it out everywhere.
-- reset-two-factor.sh sets anafitlab.two_factor_email first. One DO block, so it is one transaction and
-- a failed check changes nothing.
DO $$
DECLARE
    account_email text := lower(current_setting('anafitlab.two_factor_email'));
    uid uuid;
BEGIN
    -- The user first, then the key: the order the app locks them in (TwoFactorService).
    SELECT id INTO uid FROM app_user WHERE email = account_email FOR NO KEY UPDATE;
    IF uid IS NULL THEN
        RAISE EXCEPTION 'No account has this email';
    END IF;
    -- A setup that was never confirmed does not apply to sign-in, so it counts as off.
    PERFORM 1 FROM user_two_factor WHERE user_id = uid AND enabled_at IS NOT NULL FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Two-factor login is not on for this account';
    END IF;

    DELETE FROM two_factor_backup_code WHERE user_id = uid;
    DELETE FROM user_two_factor WHERE user_id = uid;
    UPDATE refresh_token SET revoked_at = now(), updated_at = now() WHERE user_id = uid AND revoked_at IS NULL;
    INSERT INTO audit_log (actor_user_id, action, entity_type, entity_id, subject_user_id, details, occurred_at)
    VALUES (NULL, 'UPDATE', 'app_user', uid, uid, '{"reason":"TWO_FACTOR_OFF"}', now());
END
$$;
