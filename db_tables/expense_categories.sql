--- create table for expenses category
CREATE TABLE expense_categories (
	e_category_id UUID PRIMARY KEY,
	account_id UUID NOT NULL
		REFERENCES financial_accounts(account_id)
		ON DELETE CASCADE,
	e_category_name VARCHAR(225) NOT NULL,
	e_description TEXT,
	e_created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
	e_updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
	e_deleted_at TIMESTAMPTZ,
	CONSTRAINT expense_category_name_check
		CHECK(LENGTH(TRIM(e_category_name))>0)
);

--- Validating that one does not have the same category name one than once
CREATE UNIQUE INDEX expense_categories_active_name_unique
ON expense_categories (account_id, LOWER(e_category_name))
WHERE e_deleted_at IS NULL;

--- create a composite key
alter table expense_categories
add constraint expense_categories_account_category_unique
UNIQUE (account_id, e_category_id)