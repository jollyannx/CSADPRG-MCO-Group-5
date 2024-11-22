require 'csv'
require 'set'
require 'json'
require 'magic_cloud'
require 'gruff'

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
  text_data = data.map { |row| row["text"] }.join(" ")

  # Word Count
  words = text_data.split(/\s+/)
  word_count = words.size

  # Vocabulary Size
  unique_words = Set.new(words)
  vocab_size = unique_words.size

  # Word Frequency
  word_frequency = words.tally.sort_by { |_word, count| -count }

  # Character Frequency (all characters)
  char_frequency = text_data.chars.tally.sort_by { |_char, count| -count }

  # Symbol Frequency (non-alphanumeric characters excluding spaces)
  symbol_frequency = text_data.chars.reject { |c| c.match(/[a-zA-Z0-9\s]/) }
                              .tally
                              .sort_by { |_char, count| -count }

  # Top 20 Frequent Words
  top_20_words = word_frequency.first(20).to_h

  # Stop Words (example set)
  stop_words = %w[a itself us mine you me about above after again against all am an and any are aren’t as at be because been before being below between both but by can cannot could could’ve couldn’t did did’ve didn’t do does doesn’t doing don’t down during each few for from further had had’ve hadn’t has hasn’t have have’ve haven’t having he he’d he’ll he’s her here here’s hereafter hereby herein hereof hereon how how’s howsoever I I’d I’ll I’m I’ve if if’s in inasmuch into is isn’t it it’d it’ll it’s it’s its it’s let let’s me more most must my myself my’s needn’t neither no nor not of off on once only onto or other ought our ours ourselves out over own same shall shan’t she she’d she’ll she’s should]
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

# 3. Display Top 20 Words with Emojis Correctly
def display_top_20_words(top_20_words)
  puts "\nTop 20 Words (with Emojis):"
  puts "----------------------------"
  top_20_words.each do |word, count|
    # If the word is a Unicode emoji, print it as an emoji, not the Unicode code
    if word.match(/\p{Emoji}/)
      puts "#{word} - #{count} occurrences"
    else
      puts "#{word} - #{count} occurrences"
    end
  end
end

# 4. Data Visualization
def generate_word_cloud(word_counts, output_file)
  # Limit the number of words to avoid overload
  limited_word_counts = word_counts.first(50)  # Limit to top 50 words
  cloud = MagicCloud::Cloud.new(limited_word_counts.map { |word, count| [word, count] }, rotate: :free, scale: :log)
  img = cloud.draw(960, 600)  # Default width and height
  img.write(output_file)
end

def generate_bar_chart(data, output_file)
  chart = Gruff::Bar.new
  chart.title = 'Posts per Month'

  monthly_data = data.group_by { |row| row["date_created"][0..6] } # YYYY-MM
  monthly_counts = monthly_data.map { |month, posts| [month, posts.size] }.to_h
  monthly_counts.sort.each { |month, count| chart.data(month, count) }

  chart.write(output_file)
end

# Generate Pie Chart for All Symbols and Emojis
def generate_pie_chart(symbol_counts, output_file)
  chart = Gruff::Pie.new(1200)  # Set width of 1200
  chart.title = 'Symbol and Emoji Distribution'

  # Set height explicitly
  chart.instance_variable_set(:@height, 800)  # Set height to 800

  total = symbol_counts.sum { |_, count| count }

  # Iterate through all symbols and emojis, and add them to the chart
  symbol_counts.each do |symbol, count|
    # Exclude '#' symbol from Unicode conversion
    if symbol == '#'
      chart.data(symbol, count.to_f / total * 100)
    elsif symbol.match(/\p{Emoji}/)  # Check if symbol is an emoji
      # Replace emoji with its Unicode code point in the legend
      unicode_symbol = symbol.codepoints.map { |cp| "\\u{#{cp.to_s(16).upcase}}" }.join
      chart.data(unicode_symbol, count.to_f / total * 100)
    else
      chart.data(symbol, count.to_f / total * 100)
    end
  end

  chart.write(output_file)
end

# 5. Display Full Frequency Distribution
def display_full_frequency_distribution(symbols_frequency)
  puts "\nFrequency Distribution of Symbols and Emojis:"
  puts "---------------------------------------------"
  symbols_frequency.each_with_index do |(symbol, count), index|
    # Display Unicode symbols properly
    readable_symbol = symbol.encoding.name == "UTF-8" ? symbol : symbol.inspect
    puts "#{index + 1}. #{readable_symbol} - #{count} occurrences"
  end
end

# 5. Display Top 10 Stop Words that Actually Appear in the Tweets
def display_top_stop_words(stop_word_counts, word_frequency)
  puts "\nTop 10 Stop Words (that appear in the tweets):"
  puts "--------------------------------------------"

  # Find stop words that appear in the word frequency
  stop_word_appearances = stop_word_counts.select { |word, count| word_frequency.any? { |w, _| w == word } }

  # Sort them by frequency (count) and display the top 10
  stop_word_appearances.sort_by { |_word, count| -count }.first(10).each do |word, count|
    puts "#{word} - #{count} occurrences"
  end
end


# Main Execution
file_path = 'MCO2/MCO2_5_Kotlin/fake_tweets.csv'  # Adjust with your file path
data = load_data(file_path)
corpus_stats = analyze_corpus(data)

# Print Results
puts "Word Count: #{corpus_stats[:word_count]}"
puts "Vocabulary Size: #{corpus_stats[:vocab_size]}"

# Display Top 10 Stop Words that Actually Appear in the Tweets
display_top_stop_words(corpus_stats[:stop_word_counts], corpus_stats[:word_frequency])

# Display Full Frequency Distribution for Symbols
display_full_frequency_distribution(corpus_stats[:symbol_frequency])

# Display Top 20 Words with Emojis Properly
display_top_20_words(corpus_stats[:top_20_words])

# Generate Visualizations
generate_word_cloud(corpus_stats[:word_frequency], 'word_cloud.png')  # Use word frequency for word cloud
generate_bar_chart(data, 'posts_per_month.png')
generate_pie_chart(corpus_stats[:symbol_frequency], 'symbol_distribution.png')  # Use symbol frequency for pie chart
