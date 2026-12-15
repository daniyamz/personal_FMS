CREATE TABLE financial_accounts(
	account_id UUID PRIMARY KEY,
	user_id UUID NOT NULL UNIQUE
		REFERENCES users(user_id)
		ON DELETE CASCADE,
	currency VARCHAR(3) NOT NULL DEFAULT 'NGN',
	
	created_at TIMESTAMPTZ NOT NULL default CURRENT_TIMESTAMP,
	updated_at TIMESTAMPTZ NOT NULL default CURRENT_TIMESTAMP,
	CONSTRAINT finacial_accoounts_currency_check
		CHECK (currency = 'NGN')
	
)