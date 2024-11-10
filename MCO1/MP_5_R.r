# ********************
# Last names: Cayanan, Del Carmen, Montano, Tan
# Language: R
# Paradigm(s): Procedural & Functional Programming
# ********************

# functions
monthly_interest_rate <- function(annual_rate) {
  return(annual_rate / 12)
}

loan_term_in_months <- function(loan_term_in_years) {
  return(loan_term_in_years * 12)
}

total_interest <- function(loan_amount, monthly_interest_rate,
                           loan_term_in_months) {
  return(loan_amount * monthly_interest_rate * loan_term_in_months)
}

monthly_repayment <- function(loan_amount, total_interest_amount,
                              loan_term_in_months) {
  return((loan_amount + total_interest_amount) / loan_term_in_months)
}

# Helper function to read and validate numeric input
read_numeric_input <- function(prompt_message) {
  while (TRUE) {
    input <- readline(prompt = prompt_message)
    numeric_input <- as.numeric(input)
    if (!is.na(numeric_input)) {
      return(numeric_input)
    } else {
      cat("Invalid input. Please enter a numeric value.\n")
    }
  }
}

# Inputs
loan_amount <- read_numeric_input("Enter the loan amount: PHP ")
annual_rate <- read_numeric_input("Enter the annual interest rate: ")
loan_term_in_years <- read_numeric_input("Enter the loan term in years: ")

# Calculations
annual_rate <- annual_rate / 100
monthly_rate <- monthly_interest_rate(annual_rate)
loan_term_months <- loan_term_in_months(loan_term_in_years)
total_interest_amount <- total_interest(loan_amount, monthly_rate,
                                        loan_term_months)
monthly_payment <- monthly_repayment(loan_amount, total_interest_amount,
                                     loan_term_months)

# Outputs
cat("\n")
cat("Loan amount: PHP", format(loan_amount, big.mark = ","
                               , scientific = FALSE), "\n")
cat("Annual interest rate:"
    , annual_rate * 100, "%\n")
cat("Loan Term:", loan_term_months, "months\n")
cat("Monthly Repayment: PHP", format(round(monthly_payment, 2)
                                     , big.mark = ","), "\n")
cat("Total interest: PHP", format(round(total_interest_amount, 2)
                                  , big.mark = ","), "\n")
