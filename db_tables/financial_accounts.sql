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

---function for financial account update
create or REPLACE FUNCTION  update_financial_accounts_updated_at()
RETURNS trigger
language plpgsql
as $$
BEGIN
	new.updated_at = current_timestamp;
	RETURN new;
end;
$$

--- trigger for the function
CREATE TRIGGER financial_accounts_updated_at_trigger
BEFORE UPDATE on financial_accounts
FOR each row
execute function update_financial_accounts_updated_at()