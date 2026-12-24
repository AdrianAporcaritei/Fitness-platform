-- Turns an empty coach account into the ADMIN, keeping its password. make-admin.sh sets
-- anafitlab.admin_email first. One DO block, so a failed check changes nothing.
DO $$
DECLARE
    account_email text := lower(current_setting('anafitlab.admin_email'));
    uid uuid;
    account_role text;
    account_status text;
    ref record;
    found_row boolean;
BEGIN
    SELECT id, role, status INTO uid, account_role, account_status FROM app_user WHERE email = account_email FOR UPDATE;
    IF uid IS NULL THEN
        RAISE EXCEPTION 'No account has this email';
    ELSIF account_role = 'ADMIN' THEN
        RAISE EXCEPTION 'This account is already an ADMIN';
    ELSIF account_role <> 'COACH' THEN
        RAISE EXCEPTION 'This account is a %, only a COACH can become the ADMIN', account_role;
    ELSIF account_status <> 'ACTIVE' THEN
        RAISE EXCEPTION 'This account is %, only an ACTIVE coach can become the ADMIN', account_status;
    END IF;

    -- The account must own nothing. Following the foreign keys also covers tables added later.
    -- The tables left out hold the account itself: profile, sessions, links, consents, audit trail.
    FOR ref IN
        SELECT c.conrelid::regclass AS tbl, a.attname AS col
        FROM pg_constraint c JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = c.conkey[1]
        WHERE c.contype = 'f' AND c.confrelid = 'app_user'::regclass
          AND c.conrelid::regclass::text NOT IN
              ('coach_profile', 'refresh_token', 'user_action_token', 'user_consent', 'audit_log')
        ORDER BY c.conrelid::regclass::text, a.attname
    LOOP
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM %s WHERE %I = $1)', ref.tbl, ref.col) INTO found_row USING uid;
        IF found_row THEN
            RAISE EXCEPTION 'Account still has data in %', ref.tbl;
        END IF;
    END LOOP;

    UPDATE app_user SET role = 'ADMIN', updated_at = now() WHERE id = uid;
    DELETE FROM coach_profile WHERE user_id = uid;
    UPDATE refresh_token SET revoked_at = now(), updated_at = now() WHERE user_id = uid AND revoked_at IS NULL;
    INSERT INTO audit_log (actor_user_id, action, entity_type, entity_id, subject_user_id, details, occurred_at)
    VALUES (NULL, 'UPDATE', 'app_user', uid, uid, '{"fields":["role"]}', now());
END
$$;
