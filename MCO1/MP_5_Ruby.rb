# Simple Loan Calculator in Ruby

def loan_calculator(loan_amount, loan_amount_input, annual_interest_rate, loan_term_years)
  # Terminate program if input is invalid
  if loan_amount <= 0 || annual_interest_rate <= 0 || loan_term_years <= 0
    puts "Invalid input: Loan amount, interest rate, and loan term must be positive numerical values."
    return
  end

  # Calculate monthly interest rate
  monthly_interest_rate = annual_interest_rate / 12 / 100

  # Convert loan term to months
  loan_term_months = loan_term_years * 12

  # Calculate total interest
  total_interest = loan_amount * monthly_interest_rate * loan_term_months

  # Calculate monthly repayment
  monthly_repayment = (loan_amount + total_interest) / loan_term_months

  # Output results
  puts "Loan Amount: PHP #{loan_amount_input}"
  puts "Annual Interest Rate: #{annual_interest_rate}%"
  puts "Loan Term: #{loan_term_months} months"
  puts "Monthly Repayment: PHP #{format('%.2f', monthly_repayment)}"
  puts "Total Interest: PHP #{format('%.2f', total_interest)}"
end

begin
  # Example usage
  print "Loan Amount: PHP "
  loan_amount_input = gets.chomp
  loan_amount = loan_amount_input.to_f
  print "Annual Interest Rate (%): "
  annual_interest_rate = gets.chomp.to_f
  print "Loan Term (years): "
  loan_term_years = gets.chomp.to_i

  # Newline to distinguish inputs from outputs
  puts ""

  loan_calculator(loan_amount, loan_amount_input, annual_interest_rate, loan_term_years)

  # Error-handling
  rescue StandardError => e
  puts "An error occurred: #{e.message}"
end