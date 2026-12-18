--- create table for incomes
CREATE TABLE incomes (
	income_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	account_id UUID NOT NULL,
		
	category_id UUID NOT NULL,
		
	amount NUMERIC (15, 2) NOT NULL,
	
	income_date DATE NOT NULL,
	
	description TEXT,
	
	balance_after NUMERIC (15, 2) NOT NULL,
	
	created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
	
	updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
	
	deleted_at TIMESTAMPTZ

--- validating income, most be more than zero
	CONSTRAINT incomes_amount_check
		CHECK (amount > 0),

--- validating that balance_after most be greater than or equel to zero        
	CONSTRAINT incomes_balance_after_check
		CHECK (balance_after >= 0),

 --- setting account_id constraint
	CONSTRAINT income_account_fk
		FOREIGN KEY (account_id)
		REFERENCES financial_accounts(account_id)
		ON DELETE CASCADE,

--- setting account_id and category_id as composite key constraints
	CONSTRAINT income_account_category_fk
		FOREIGN KEY (account_id, category_id)
		REFERENCES income_categories(account_id, category_id)
)

/* function to Check whether the selected category belongs to the account.
Checks whether the category is active.
Locks the category row while the transaction is in progress.
Rejects the operation if the category is missing or deleted. 
Allows PostgreSQL to continue if validation succeeds. */
CREATE OR REPLACE FUNCTION validate_active_income_category()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM 1
    FROM income_categories
    WHERE account_id = NEW.account_id
      AND category_id = NEW.category_id
      AND deleted_at IS NULL
    FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'The selected income category does not exist or is deleted.';
    END IF;

    RETURN NEW;
END;
$$;