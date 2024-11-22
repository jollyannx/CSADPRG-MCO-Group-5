# ********************
# Last names: CAYANAN, DEL CARMEN, MONTANO, TAN
# Language: Ruby
# Paradigm(s): Object-oriented programming, functional programming
# ********************



require 'csv'
require 'set'
require 'json'
require 'magic_cloud'
require 'gruff'
require 'erb'
require 'io/console'

# 1. Load Data File with Encoding Fix
def load_data(file_path)
  data = []
  CSV.foreach(file_path, headers: true, encoding: 'bom|utf-8') do |row|
    data << row.to_h
  end
  data
end

# 2. Corpus Analysis
def analyze_corpus(data)
  # Word Count (Including metadata columns)
  words = data.flat_map do |row|
    [
      row["tweet_id"],
      row["user_id"],
      row["date_created"],
      row["timestamp"],
      row["language"],
      *row["text"].split(/\s+/)  # Split text into words
    ]
  end

  word_count = words.size

  # Vocabulary Size
  unique_words = Set.new(words)
  vocab_size = unique_words.size

  # Word Frequency
  word_frequency = words.tally.sort_by { |_word, count| -count }

  # Character Frequency (all characters including metadata columns)
  char_frequency = words.join.chars.tally.sort_by { |_char, count| -count }

  # Symbol Frequency (non-alphanumeric characters excluding spaces)
  symbol_frequency = words.join.chars.reject { |c| c.match(/[a-zA-Z0-9\s]/) }
                          .tally
                          .sort_by { |_char, count| -count }

  # Top 20 Frequent Words
  top_20_words = word_frequency.first(20).to_h

  # Stop Words (example set)
  stop_words = %w[i me my myself we our ours ourselves you your yours yourself yourselves he him his himself she her hers herself it its itself they them their theirs themselves what which who whom this that these those am is are was were be been being have has had having do does did doing a an the and but if or because as until while of at by for with about against between into through during before after above below to from up down in out on off over under again further then once here there when where why how all any both each few more most other some such no nor not only own same so than too very s t can will just don should now let’s needn’t neither shall shan’t she’d she’ll she’s should
]
  stop_word_counts = stop_words.map { |sw| [sw, word_frequency.assoc(sw)&.last || 0] }.to_h

  {
    word_count: word_count,
    vocab_size: vocab_size,
    word_frequency: word_frequency,
    char_frequency: char_frequency,
    symbol_frequency: symbol_frequency,
    top_20_words: top_20_words,
    stop_word_counts: stop_word_counts
  }
end

# 3. Display Word Count and Vocabulary Size
def display_word_count_and_vocab_size(word_count, vocab_size)
  puts "\nWord Count: #{word_count}"
  puts "Vocabulary Size: #{vocab_size}"
end

# 4. Display All Word Frequencies, Numbering Only Top 20
def display_word_frequency(word_frequency)
  puts "\nWord Frequency (All Words):"
  puts "----------------------------"

  word_frequency.each_with_index do |(word, count), index|
    # If word is in top 20, number it
    if index < 20
      puts "#{index + 1}. #{word} - #{count} occurrences"
    else
      puts "#{word} - #{count} occurrences"
    end
  end
end

# 5. Display Top 20 Words with Emojis Correctly
def display_top_20_words(top_20_words)
  puts "\nTop 20 Words (with Emojis):"
  puts "----------------------------"
  top_20_words.each_with_index do |(word, count), index|
    # Skip nil words
    next if word.nil?

    # If the word is a Unicode emoji, print it as an emoji, not the Unicode code
    if word.match(/\p{Emoji}/)
      puts "#{index + 1}. #{word} - #{count} occurrences"
    else
      puts "#{index + 1}. #{word} - #{count} occurrences"
    end
  end
end

# 6. Data Visualization
def generate_word_cloud(word_counts, output_file)
  # Filter out nil words and overly long words (e.g., longer than 20 characters)
  filtered_word_counts = word_counts.reject { |word, _| word.nil? || word.length > 20 }

  # Limit to top 50 words to avoid overload
  limited_word_counts = filtered_word_counts.first(50)

  # Generate the word cloud with adjusted layout parameters
  cloud = MagicCloud::Cloud.new(limited_word_counts.map { |word, count| [word, count] }, rotate: :none, scale: :linear)
  img = cloud.draw(960, 600)  # Default width and height
  img.write(output_file)
end

# 7. Display Full Frequency Distribution
def display_full_frequency_distribution(symbols_frequency)
  puts "\nFrequency Distribution of Symbols and Emojis:"
  puts "---------------------------------------------"
  symbols_frequency.each_with_index do |(symbol, count), index|
    # Display Unicode symbols properly
    readable_symbol = symbol.encoding.name == "UTF-8" ? symbol : symbol.inspect
    puts "#{index + 1}. #{readable_symbol} - #{count} occurrences"
  end
end

# 8. Display Top 10 Stop Words that Actually Appear in the Tweet
def display_top_stop_words(stop_word_counts, word_frequency)
  puts "\nTop 10 Stop Words (that appear in the tweets):"
  puts "--------------------------------------------"

  # Find stop words that appear in the word frequency
  stop_word_appearances = stop_word_counts.select { |word, _| word_frequency.any? { |w, _| w == word } }

  # Sort them by frequency (count) and display the top 10
  stop_word_appearances.sort_by { |_word, count| -count }.first(10).each do |word, count|
    puts "#{word} - #{count} occurrences"
  end
end

# Main Menu
def main_menu
  loop do
    system('clear') # Clear the screen for fresh display
    puts "Welcome to the Corpus Analysis Program"
    puts "-------------------------------------"
    puts "1. Display Word Count and Vocabulary Size"
    puts "2. Display Word Frequency (All Words)"
    puts "3. Display Top 20 Words with Emojis"
    puts "4. Display Full Frequency Distribution for Symbols and Emojis"
    puts "5. Display Top 10 Stop Words that Actually Appear in Tweets"
    puts "6. Generate Word Cloud"
    puts "7. Generate Bar Chart for Posts per Month"
    puts "8. Generate Pie Chart for Symbols and Emojis"
    puts "9. Exit"
    print "Please choose an option (1-9): "
    choice = gets.chomp.to_i

    case choice
    when 1
      display_word_count_and_vocab_size(@corpus_stats[:word_count], @corpus_stats[:vocab_size])
      pause_and_return
    when 2
      display_word_frequency(@corpus_stats[:word_frequency])
      pause_and_return
    when 3
      display_top_20_words(@corpus_stats[:top_20_words])
      pause_and_return
    when 4
      display_full_frequency_distribution(@corpus_stats[:symbol_frequency])
      pause_and_return
    when 5
      display_top_stop_words(@corpus_stats[:stop_word_counts], @corpus_stats[:word_frequency])
      pause_and_return
    when 6
      generate_word_cloud(@corpus_stats[:word_frequency], 'word_cloud.png')
      puts "Word cloud generated as 'word_cloud.png'."
      pause_and_return
    when 7
      generate_bar_chart(@data, 'posts_per_month.png')
      puts "Bar chart generated as 'posts_per_month.png'."
      pause_and_return
    when 8
      generate_pie_chart(@corpus_stats[:symbol_frequency], 'symbol_distribution.html')
      puts "Pie chart generated as 'symbol_distribution.html'."
      pause_and_return
    when 9
      puts "Exiting the program. Goodbye!"
      break
    else
      puts "Invalid option. Please choose a valid option (1-9)."
      pause_and_return
    end
  end
end

# Pause and Return to Main Menu
def pause_and_return
  puts "\nPress Enter to return to the main menu or any other key to exit."
  choice = STDIN.getch
  if choice != "\r" && choice != "\n"
    exit
  end
end

# Main Execution
file_path = '/Users/rovs/RubymineProjects/MCO2 ADPRG/fake_tweets.csv'  # Adjust with your file path
@data = load_data(file_path)
@corpus_stats = analyze_corpus(@data)

# Start the main menu
main_menu
