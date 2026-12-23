--- Create table for email delivery
create TABLE email_delivery_attempts(
	attempt_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	verification_id uuid not NULL,
	attempt_number INTEGER not NULL,
	delivery_status VARCHAR(20) not NULL DEFAULT 'pending',
	provider_message_id TEXT,
	error_message TEXT,
	accepted_at TIMESTAMPTZ,
	create_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
	updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--- Add verification id constraint as a foreign key
alter table email_delivery_attempts
add constraint email_delivery_attempts_verification_fk
foreign key (verification_id)
references email_verifications (verification_id)
on delete restrict;

--- Add delivery status constraint check
alter table email_delivery_attempts
add constraint email_delivery_attempts_status_check
chec(
    delivery_status in (
        'pending',
        'accepted',
        'rejected',
        'failed'
    )
)

--- Check for only positive attempt number

alter table email_delivery_attempts
add constraint email_delivery_attempts_attempt_number
check (attempt_number >0)

--- check to prevent duplicate attempt number
alter table email_delivery_attempts
add constraint email_delivery_attempts_verification_attempt_unique
UNIQUE (verification_id, attempt_number)

--- Check for accept at constraint
alter TABLE email_delivery_attempts
add constraint email_delivery_attempts_accepted_at
CHECK(
	(delivery_status = 'accepted' and accepted_at is not NULL)
	OR
	(delivery_status <> 'accepted' and accepted_at is NULL)
)

--- Function check for delivery status, both old and new status
CREATE OR REPLACE FUNCTION prevent_final_delivery_status_changes()
RETURN TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	IF OLD.delivery_status <> 'pending' THEN
		RAISE EXCEPTION
			'A final email delivery status cannot be changed.';
	END IF;
	RETURN NEW;
END
$$

--- Trigger the call function for execution 
CREATE TRIGGER email_delivery_attempts_status_transition_trigger
BEFORE UPDATE OF delivery_status
ON email_delivery_attempts
FOR EACH ROW
EXECUTE FUNCTION prevent_final_delivery_status_changes()

--- function for updated_at
create or REPLACE FUNCTION update_email_delivery_attempts_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	NEW.updated_at = current_timestamp;
	RETURN NEW;
END;
$$

--- TRIGGER
CREATE TRIGGER email_delivery_attempts_updated_at
BEFORE UPDATE
ON email_delivery_attempts
FOR EACH ROW
EXECUTE FUNCTION update_email_delivery_attempts_updated_at()

--- Index for verification
CREATE INDEX email_delivery_attempts_verification_id_idx
ON email_delivery_attempts (verification_id)

--- Index for accepted_at
CREATE INDEX email_delivry_attemps_accepts_at
ON email_delivery_attempts (accepted_at)