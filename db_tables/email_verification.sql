CREATE TABLE email_verifications (
    verification_id UUID PRIMARY KEY,

    user_id UUID NOT NULL
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    token_hash TEXT NOT NULL UNIQUE,

    status VARCHAR(20) NOT NULL DEFAULT 'valid',

    expires_at TIMESTAMPTZ NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    used_at TIMESTAMPTZ,

    invalidated_at TIMESTAMPTZ,

    CONSTRAINT email_verifications_status_check
        CHECK (status IN ('valid', 'invalid', 'used', 'expired')),

    CONSTRAINT email_verifications_used_at_check
        CHECK (
            status <> 'used'
            OR used_at IS NOT NULL
        ),

    CONSTRAINT email_verifications_invalidated_at_check
        CHECK (
            status <> 'invalid'
            OR invalidated_at IS NOT NULL
        ),

    CONSTRAINT email_verifications_timestamps_check
        CHECK (
            NOT (
                used_at IS NOT NULL
                AND invalidated_at IS NOT NULL
            )
        )
);

--- Valideting status
CREATE UNIQUE INDEX one_valid_token_per_user
ON email_verifications (user_id)
WHERE status = 'valid';


--- prevent duplicate verification token from been stored
CREATE UNIQUE INDEX email_verifications_token_hash_key
ON public.email_verifications USING btree (token_hash);


--- Add verification_id auto generation
ALTER TABLE email_verifications
ALTER COLUMN verification_id set default gen_random_uuid()