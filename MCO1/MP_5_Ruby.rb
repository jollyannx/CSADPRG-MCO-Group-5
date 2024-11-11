=begin
********************
Last names: Cayanan, del Carmen, Montaño, Tan
Language: Ruby
Paradigm(s): OOP, Functional Programming, Procedural Programming
********************
=end

def loan_calculator(loan_amount, annual_interest_rate, loan_term_years, loan_amount_input)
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

  # Output results with formatted values as close to specifications
  puts "Loan Amount: PHP #{format_currency(loan_amount_input, false)}"
  puts "Annual Interest Rate: #{format_percentage(annual_interest_rate)}"
  puts "Loan Term: #{loan_term_months} months"
  puts "Monthly Repayment: PHP #{format_currency(monthly_repayment)}"
  puts "Total Interest: PHP #{format_currency(total_interest)}"
end

# Helper functions to properly format display input and output as indicated in MCO project specifications
def parse_amount(input)
  input.delete(',').to_f
end

def format_currency(amount, round_to_two_decimals = true)
  amount = sprintf('%.2f', amount) if round_to_two_decimals
  "PHP #{amount.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse}"
end

def format_percentage(rate)
  rate % 1 == 0 ? rate.to_i.to_s + "%" : rate.to_s + "%"
end

# Main function
begin
  print "Loan Amount: PHP "
  loan_amount_input = gets.chomp
  loan_amount = parse_amount(loan_amount_input)

  print "Annual Interest Rate in %: "
  annual_interest_rate = gets.chomp.to_f

  print "Enter Loan Term in Years: "
  loan_term_years = gets.chomp.to_i

  # Newline to distinguish inputs from outputs
  puts ""

  loan_calculator(loan_amount, annual_interest_rate, loan_term_years, loan_amount_input)

  # Error-handling
  rescue StandardError => e
    puts "An error occurred: #{e.message}"
end