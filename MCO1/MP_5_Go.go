/*********************
Last names: Cayanan, Del Carmen, Montano, Tan
Language: Go Language
Paradigm(s): Procedural
*********************/

package main

import "fmt"

func main() {
	var loanAmount float64
	var annualInterest float64
	var loanTerm int

	/* Scanning inputs from user */
	// Scanning the numeric value of Loan Amount (Does not contain "PHP" and ",")
	fmt.Print("Enter Loan Amount: ")
	fmt.Scan(&loanAmount)

	// Scanning the numeric value of Annual Interest Rate (Does not contain "%")
	fmt.Print("Enter Annual Interest Rate: ")
	fmt.Scan(&annualInterest)

	// Scanning the numeric value of Loan Term (Does not contain "years")
	fmt.Print("Enter Loan Term: ")
	fmt.Scan(&loanTerm)

	monthlyInterest := annualInterest / 100 / 12
	termInMonths := loanTerm * 12
	totalInterest := loanAmount * monthlyInterest * float64(termInMonths)
	monthlyRepayment := (loanAmount + totalInterest) / float64(termInMonths)

	/* Print the values */
	fmt.Printf("Loan Amount: PHP %.2f\n", loanAmount)
	fmt.Printf("Annual Interest Rate: %.2f%%\n", annualInterest)
	fmt.Printf("Loan Term: %d months\n", termInMonths)
	fmt.Printf("Monthly Repayment: PHP %.2f\n", monthlyRepayment)
	fmt.Printf("Total Interest: PHP %.2f\n", totalInterest)
}
