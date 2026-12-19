--- create table for expenses
create table expenses (
	expense_id uuid primary key default gen_random_uuid (),
	account_id uuid not null,
	e_category_id uuid not null,
	expense_amount numeric (15, 2) not null,
	expense_date date not null, 
	description text,
	expense_balance_after numeric (15, 2),
	created_at timestamptz not null default CURRENT_TIMESTAMP,
	updated_at timestamptz not null default CURRENT_TIMESTAMP,
	deleted_at timestamptz,
	constraint expense_amount_check
		check (expense_amount > 0),

	constraint expens_balance_check
		check (expense_balance_after >= 0),

	constraint expense_account_fk
		foreign key (account_id)
		references financial_accounts (account_id)
		on delete cascade,

	constraint expense_account_category_fk
		foreign key (account_id, e_category_id)
		references expense_categories (account_id, e_category_id)
)

--- function that validate the expense categories
create or replace function validate_active_expense_category()
returns trigger
language plpgsql
as $$
begin
    perform 1
    where account_id = new.account_d
        and e_category_id = new.e_category_id
        and deleted_at is null
    for share;
    if not found then 
        raise expcetion
            'The selected expense category does not exist or is deleted';
    end if;
    return new;

end;
$$

--- Create the trigger 
create trigger expenses_validate_active_categary
before insert or update of account_id, e_category_id
no expenses
for each row
excute function validate_active_expense_category()

--- Function for automatic upadate
CREATE OR REPLACE function update_expenses_updated_at()
RETURNS trigger
language plpgsql
as $$
begin 
	new.updated_at = current_timestamp;
	RETURN new;
end;
$$

--- Trigger for fuction call
create trigger expenses_updated_at_trigger
before update
on expenses
for each row
excute function update_expenses_updated_at();

--- Create index for retrieving records more efficiently
CREATE INDEX expense_account_id_idx
ON expenses (account_id);

CREATE INDEX expense_e_category_id_idx
ON expenses (e_category_id);

CREATE INDEX expenses_expense_date_idx
ON expenses (expense_date);