
CREATE TABLE users (
    user_id UUID PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL,
    password_hash TEXT NOT NULL,

    status VARCHAR(30) NOT NULL DEFAULT 'pending_verification',

    is_email_verified BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT users_status_check
        CHECK (status IN ('pending_verification', 'active')),

    CONSTRAINT users_status_verification_check
        CHECK (
            (status = 'pending_verification' AND is_email_verified = FALSE)
            OR
            (status = 'active' AND is_email_verified = TRUE)
        )
);

CREATE UNIQUE INDEX users_username_lower_unique
ON users (LOWER(username));

CREATE UNIQUE INDEX users_email_lower_unique
ON users (LOWER(email));
