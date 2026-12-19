CREATE TABLE idempotency_records (
	idempotency_id uuid primary key default gen_random_uuid(),
	account_id uuid not null
		references financial_accounts(account_id)
		ON delete cascade,
	idempotency_key TEXT NOT NULL,
	request_hash TEXT NOT NULL,
	response_data JSONB NOT NULL,
	income_id uuid,
	expense_id uuid,
	created_at TIMESTAMPTZ NOT null default current_timestamp,
	constraint idempotency_key_check
		CHECK (length(trim(idempotency_key))>0),
	constraint idempotecy_request_hash_check
		CHECK (length(trim(request_hash)) > 0),
	constraint idempotecy_response_data_check
		check (JSONB_typeof(response_data) = 'object'),
	constraint idempotency_transaction_reference_check
		check (
				(income_id is not null and expense_id is null)
				or
				(income_id is null and expense_id is not null)
		),
	constraint idempotency_account_key_unique
		UNIQUE (account_id, idempotency_key),
	CONSTRAINT idempotency_income_fk
		FOREIGN key (account_id, income_id)
		REFERENCES incomes(account_id, income_id),
	constraint idempotency_expense_fk
		FOREIGN key (account_id, expense_id)
		REFERENCES expenses(account_id, expense_id)
)
