# ********************
# Last names: Cayanan, Del Carmen, Montano, Tan
# Language: R
# Paradigm(s): Procedural & Functional Programming
# ********************

# libraries
library(ggplot2)
library(dplyr)
library(wordcloud)
library(tm)
library(RColorBrewer)
library(stringr)
library(plotly)
library(readr)
library(ggrepel)

# Function to read CSV file and return data as a tibble
read_csv_file <- function(file_name) {
  data <- read_csv(file_name, show_col_types = FALSE)
  colnames(data) <- c("TweetID", "UserID", "DateCreated", "Text", "Language")
  
  # Check for required columns
  required_columns <- c("DateCreated", "Text")
  missing_columns <- setdiff(required_columns, colnames(data))
  if (length(missing_columns) > 0) {
    stop("The following required columns are missing: ",
         paste(missing_columns, collapse = ", "))
  }
  
  # Convert date column to Date type
  data$DateCreated <- as.Date(data$DateCreated, format = "%Y-%m-%d")
  data <- data %>% filter(!is.na(DateCreated))  # Remove rows with invalid dates
  
  # Text preprocessing
  data$Text[is.na(data$Text)] <- ""  # Replace NA values
  data$Text <- tolower(data$Text) %>%
    removePunctuation() %>%
    removeNumbers() %>%
    removeWords(stopwords("en")) %>%
    stripWhitespace()
  
  return(data)
}

# Tokenize function
tokenize <- function(text) {
  # Matches dates, times, sequences, emojis, and alphanumeric words
  regex <- "\\d{4}-\\d{2}-\\d{2}|\\d{2}:\\d{2}:\\d{2}|\\d+[-:]\\d+|\\p{So}|\\w+"
  tokens <- str_extract_all(tolower(text), regex) %>% unlist()
  return(tokens)
}

# Word frequency
calculate_word_frequency <- function(data) {
  words <- unlist(strsplit(data$Text, "\\s+"))
  words <- words[words != ""]  # Remove blank words
  word_freq <- sort(table(words), decreasing = TRUE)
  return(word_freq)
}

# Character frequency
calculate_character_frequency <- function(data) {
  characters <- unlist(strsplit(paste(data$Text, collapse = ""), ""))
  characters <- characters[characters != ""]  # Remove blank characters
  character_freq <- table(characters)
  character_freq <- sort(character_freq, decreasing = TRUE)
  return(character_freq)
}

# Stop word frequency
calculate_stop_word_frequency <- function(word_freq) {
  stop_words <- c("i", "me", "my", "myself", "we", "our", "ours", "ourselves",
                  "you", "your", "yours", "yourself", "yourselves", "he",
                  "him", "his", "himself", "she", "her", "hers", "herself",
                  "it", "its", "itself", "they", "them", "their", "theirs",
                  "themselves", "what", "which", "who", "whom", "this", "that",
                  "these", "those", "am", "is", "are", "was", "were",
                  "be", "been", "being", "have", "has", "had", "having", "do",
                  "does", "did", "doing", "a", "an", "the", "and", "but", "if",
                  "or", "because", "as", "until", "while", "of", "at", "by",
                  "for", "with", "about", "against", "between", "into", "through",
                  "during", "before", "after", "above", "below", "to",
                  "from", "up", "down", "in", "out", "on", "off", "over", "under",
                  "again", "further", "then", "once", "here", "there", "when",
                  "where", "why", "how", "all", "any", "both", "each", "few",
                  "more", "most", "other", "some", "such", "no", "nor", "not",
                  "only", "own", "same", "so", "than", "too", "very", "s", "t",
                  "can", "will", "just", "don", "should", "now")
  stop_word_freq <- word_freq[names(word_freq) %in% stop_words]
  return(stop_word_freq)
}

# Output results
display_word_count_and_vocab_size <- function(data) {
  words <- unlist(strsplit(data$Text, "\\s+"))
  total_word_count <- length(words)
  vocabulary_size <- length(unique(words))
  cat("Word Count: ", total_word_count, "\n")
  cat("Vocabulary Size: ", vocabulary_size, "\n")
}

# Function to display word frequencies
display_word_frequencies <- function(word_freq) {
  cat("\nWord Frequency:\n")
  word_freq_formatted <- sprintf("key: %s, count: %d", 
                                 names(word_freq), as.numeric(word_freq))
  cat(word_freq_formatted, sep = "\n")  
}

display_character_frequencies <- function(character_freq) {
  cat("\nCharacter Frequency:\n")
  char_freq_formatted <- sprintf("key: %s, count: %d",
                                 names(character_freq), as.numeric(character_freq))
  cat(char_freq_formatted, sep = "\n") 
}

display_top_20_words <- function(word_freq) {
  top_20_words <- head(word_freq, 20)
  cat("\nTop 20 Most Frequent Words:\n")
  top_20_formatted <- sprintf("key: %s, count: %d",
                              names(top_20_words), as.numeric(top_20_words))
  cat(top_20_formatted, sep = "\n")
}

# Function to display stop word frequencies
display_stop_word_frequencies <- function(stop_word_freq) {
  cat("\nStop Word Frequencies:\n")
  stop_word_formatted <- sprintf("key: %s, count: %d",
                                 names(stop_word_freq), as.numeric(stop_word_freq))
  cat(stop_word_formatted, sep = "\n")
}

# Function to create a word cloud and save it as an image
create_word_cloud <- function(word_freq) {
  top_20_words <- head(word_freq, 20)
  tryCatch({
    png("wordcloud.png", width = 800, height = 600)
    wordcloud(words = names(top_20_words), freq = as.numeric(top_20_words),
              max.words = 20, colors = brewer.pal(8, "Accent"))
    dev.off()
    cat("Word cloud saved as wordcloud.png\n")
  }, error = function(e) {
    cat("An error occurred while creating the word cloud: ", e$message, "\n")
    dev.off()
  })
}

# Function to create a pie chart of symbols
create_symbol_pie_chart <- function(data) {
  symbols <- unlist(strsplit(paste(data$Text, collapse = ""), ""))
  symbols <- symbols[!grepl("[a-zA-Z0-9]", symbols)]  # Remove letters and digits
  symbol_freq <- sort(table(symbols), decreasing = TRUE)
  symbol_df <- data.frame(
    symbol = names(symbol_freq),
    freq = as.numeric(symbol_freq)
  )
  # Generate a color palette with enough colors for all symbols
  color_palette <- colorRampPalette(brewer.pal(8, "Set3"))(length(unique(symbol_df$symbol)))
  p <- ggplot(symbol_df, aes(x = "", y = freq, fill = symbol)) +
    geom_bar(stat = "identity", width = 1) +
    coord_polar("y", start = 0) +
    theme_void() +
    labs(title = "Distribution of Symbols") +
    theme(plot.title = element_text(size = 16, face = "bold"),
          legend.title = element_text(size = 12),
          legend.text = element_text(size = 10),
          panel.background = element_rect(fill = "white", color = NA),
          plot.background = element_rect(fill = "white", color = NA),
          legend.background = element_rect(fill = "white", color = NA)) +
    scale_fill_manual(values = color_palette) +
    geom_text_repel(aes(label = symbol), size = 5, color = "black", box.padding = 0.5, point.padding = 0.5, segment.color = 'grey50')
  ggsave("symbol_pie_chart.png", plot = p, width = 8, height = 6)
  cat("Symbol pie chart saved as symbol_pie_chart.png\n")
}

plot_monthly_posts_histogram <- function(data) {
  monthly_posts <- data %>%
    mutate(Month = format(DateCreated, "%Y-%m")) %>%
    count(Month)
  p <- ggplot(monthly_posts, aes(x = Month, y = n)) +
    geom_bar(stat = "identity", fill = "steelblue") +
    theme_minimal() +
    labs(x = "Month", y = "Number of Posts", title = "Monthly Post Counts") +
    theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 12),
          axis.text.y = element_text(size = 12),
          axis.title = element_text(size = 14, face = "bold"),
          plot.title = element_text(size = 16, face = "bold"),
          panel.background = element_rect(fill = "white", color = NA),
          plot.background = element_rect(fill = "white", color = NA),
          legend.background = element_rect(fill = "white", color = NA))
  ggsave("monthly_posts_histogram.png", plot = p, width = 10, height = 6)
  cat("Monthly posts histogram saved as monthly_posts_histogram.png\n")
}

# Main menu function
main_menu <- function(data) {
  word_freq <- calculate_word_frequency(data)
  character_freq <- calculate_character_frequency(data)
  stop_word_freq <- calculate_stop_word_frequency(word_freq)
  
  repeat {
    cat("\nMain Menu:\n")
    cat("1. Display Word Count and Vocabulary Size\n")
    cat("2. Display Word Frequencies\n")
    cat("3. Display Character Frequencies\n")
    cat("4. Display Top 20 Most Frequent Words\n")
    cat("5. Display Stop Word Frequencies\n")
    cat("6. Create Word Cloud\n")
    cat("7. Plot Monthly Posts Histogram\n")
    cat("8. Create Pie Chart of Symbols\n")
    cat("9. Exit\n")
    choice <- as.integer(readline(prompt = "Enter your choice: "))
    switch(choice,
           "1" = display_word_count_and_vocab_size(data), # nolint
           "2" = display_word_frequencies(word_freq),
           "3" = display_character_frequencies(character_freq),
           "4" = display_top_20_words(word_freq),
           "5" = display_stop_word_frequencies(stop_word_freq),
           "6" = create_word_cloud(word_freq),
           "7" = plot_monthly_posts_histogram(data),
           "8" = create_symbol_pie_chart(data),
           "9" ={
             cat("Exiting...\n")
             break
           },
           {
             cat("Invalid choice. Please try again.\n")
           }
    )
  }
}

# Run the main menu
file_name <- readline(prompt = "Enter CSV filename: ")
data <- read_csv_file(file_name)
main_menu(data)