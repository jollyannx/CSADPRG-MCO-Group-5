/*********************
Last names: Cayanan, Del Carmen, Montano, Tan
Language: Go Language
Paradigm(s): Procedural
*********************/

package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"
)

// Function parses a string input to a float64 by removing specified substrings.
func parseFloatInput(input string, removeStrings []string) float64 {
	for _, str := range removeStrings {
		input = strings.ReplaceAll(input, str, "")
	}
	input = strings.ReplaceAll(input, ",", "")
	input = strings.TrimSpace(input)
	value, _ := strconv.ParseFloat(input, 64)
	return value
}

// Function parses a string input to an int by removing specified substrings.
func parseIntInput(input string, removeStrings []string) int {
	for _, str := range removeStrings {
		input = strings.ReplaceAll(input, str, "")
	}
	input = strings.TrimSpace(input)
	value, _ := strconv.Atoi(input)
	return value
}

func main() {
	reader := bufio.NewReader(os.Stdin)

	fmt.Print("Enter Loan Amount (e.g., PHP 100,000): ")
	loanAmountStr, _ := reader.ReadString('\n')
	loanAmount := parseFloatInput(loanAmountStr, []string{"PHP", "Php", "php"})

	fmt.Print("Enter Annual Interest Rate (e.g., 5%): ")
	annualInterestStr, _ := reader.ReadString('\n')
	annualInterest := parseFloatInput(annualInterestStr, []string{"%", "percent", "Percent"})

	fmt.Print("Enter Loan Term (e.g., 5 years): ")
	loanTermStr, _ := reader.ReadString('\n')
	loanTerm := parseIntInput(loanTermStr, []string{"years", "year", "yrs", "yr"})

	/* Calculations */
	monthlyInterest := annualInterest / 100 / 12
	termInMonths := loanTerm * 12
	totalInterest := loanAmount * monthlyInterest * float64(termInMonths)
	monthlyRepayment := (loanAmount + totalInterest) / float64(termInMonths)

	/* Display formatted values */
	fmt.Printf("Loan Amount: PHP %.2f\n", loanAmount)
	fmt.Printf("Annual Interest Rate: %.2f%%\n", annualInterest)
	fmt.Printf("Loan Term: %d months\n", termInMonths)
	fmt.Printf("Monthly Repayment: PHP %.2f\n", monthlyRepayment)
	fmt.Printf("Total Interest: PHP %.2f\n", totalInterest)
}
