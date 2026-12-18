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


--- create the trigger
CREATE TRIGGER incomes_validate_active_category
BEFORE INSERT OR UPDATE OF account_id, category_id
ON incomes
EXECUTE FUNCTION validate_active_income_category()


--- verify the trigger
SELECT 
	trigger_name,
	event_mainpulation,
	action_timing,
	action_statement
FROM information_schema.triggers
WHERE event_object_table = 'incomes'
AND trigger_name = 'incomes_validate_active_category'

--- function to for automatic update
CREATE or REPLACE FUNCTION update_income_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	NEW.updated_at = CURRENT_TIMESTAMP;

	RETURN NEW
END;
$$

--- create the trigger
CREATE TRIGGER income_udatatd_at_trigger
BEFORE UPDATE
ON incomes
FOR EACH row
EXECUTE FUNCTION update_income_updated_at()

--- create index for account id
CREATE INDEX incomes_account_id_idx
ON incomes (account_id)

--- index for category_id
CREATE INDEX incomes_category_id_idx
ON incomes (category_id)

---index for income date
CREATE INDEX incomes_income_date_idx
ON incomes (income_date)