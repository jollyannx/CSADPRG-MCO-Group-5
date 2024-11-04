import java.text.DecimalFormat

/********************
Last names: CAYANAN, DEL CARMEN, MONTAÑO, TAN
Language: Kotlin
Paradigm(s): Procedural Programming
 ********************
 */

// Function to calculate the monthly interest rate from the annual interest rate in percentage
fun computeMonthlyInterestRate(annualInterestRate: Double): Double{
    return annualInterestRate / 12
}

// Function to convert loan term from years to months
fun computeLoanTermInMonths(loanTermInYears: Int): Int{
    return loanTermInYears * 12
}

// Function to calculate total interest over the entire loan period
fun computeTotalInterest(loanAmount: Double, monthlyInterestRate: Double, loanTermInMonths: Int): Double{
    return loanAmount * (monthlyInterestRate / 100) * loanTermInMonths
}

// Function to calculate the monthly repayment amount
fun computeMonthlyRepayment(loanAmount: Double, totalInterest: Double, loanTermInMonths: Int): Double{
    return (loanAmount + totalInterest) / loanTermInMonths
}

fun main() {

    println("\nWelcome to the Simple Loan Calculator!")

    // Get user inputs; default to zero if input is invalid
    print("Enter Loan Amount (in PHP, without commas or spaces): ")
    val loanAmount = readlnOrNull()?.toDoubleOrNull()?: 0.0
    print("Enter Annual Interest Rate (as a percentage): ")
    val annualInterestRate = readlnOrNull()?.toDoubleOrNull() ?: 0.0
    print("Enter Loan Term (in years): ")
    val loanTermInYears = readlnOrNull()?.toIntOrNull() ?: 0

    // Computations
    val monthlyInterestRate = computeMonthlyInterestRate(annualInterestRate)
    val loanTermInMonths = computeLoanTermInMonths(loanTermInYears)
    val totalInterest = computeTotalInterest(loanAmount, monthlyInterestRate, loanTermInMonths)
    val monthlyRepayment = computeMonthlyRepayment(loanAmount, totalInterest, loanTermInMonths)

    // Formatting currency
    val currencyFormat = DecimalFormat("#,###.##")

    // Display of outputs
    println("\nLoan Amount: PHP ${currencyFormat.format(loanAmount)}")
    // Formatting the interest rate as a percentage without decimal if it is a whole number
    println("Annual Interest Rate: ${if (annualInterestRate % 1 == 0.0) annualInterestRate.toInt() else annualInterestRate}%")
    println("Loan Term: $loanTermInMonths months")
    println("Monthly Repayment: PHP ${currencyFormat.format(monthlyRepayment)}")
    println("Total Interest: PHP ${currencyFormat.format(totalInterest)}")

}