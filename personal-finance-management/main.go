package main

import "fmt"

func validateExpense(availableBalance, expenseAmount int) (int, error){
	if expenseAmount <= 0{
		return  availableBalance, fmt.Errorf("Invalid expense amount")
	}
	if expenseAmount > availableBalance{
		return availableBalance, fmt.Errorf("Insufficient Balance")
	}
	availableBalance = availableBalance - expenseAmount
	return  availableBalance, nil
}