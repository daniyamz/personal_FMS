--- Create table for income categories
CREATE TABLE income_categories(
	category_id UUID PRIMARY KEY,
	account_id UUID NOT NULL 
		REFERENCES financial_accounts(account_id)
		ON DELETE CASCADE,
	category_name VARCHAR(100) NOT NULL,
	description TEXT,
	created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
	updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
	deleted_at TIMESTAMPTZ,
	CONSTRAINT income_categories_name_check
		CHECK (LENGTH(TRIM(category_name))>0)
);

--- This validate  case-insensitive, validate that one can't have same income category
CREATE UNIQUE INDEX income_categories_active_name_unique
ON income_categories (account_id, LOWER(category_name))
WHERE deleted_at IS NULL;

--- Adding the composite unique constraint to ensure that category_id cannot be assigned to the same account_id more than once.
ALTER TABLE income_categories
ADD CONSTRAINT income_categories_account_category_unique
UNIQUE (account_d, category_id)

