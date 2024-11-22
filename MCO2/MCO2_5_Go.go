/********************
Last names: Cayanan, Del Carmen, Montano, Tan
Language: Go
Paradigm(s): Procedural
********************/

package main

import (
	"encoding/csv"
	"fmt"
	"log"
	"os"
	"os/exec"
	"regexp"
	"sort"
	"strings"
	"time"

	"github.com/go-echarts/go-echarts/v2/charts"
	"github.com/go-echarts/go-echarts/v2/opts"
)

// Tweet structure for storing tweet data
type Tweet struct {
	TweetID     string
	UserID      string
	DateCreated string
	Text        string
	Language    string
}

// TextAnalyzer holds the analysis functions and processes for a list of tweets
type TextAnalyzer struct {
	Tweets []Tweet // List of tweets
}

/* File Reader */

// ReadCSVFile reads a CSV file and extracts tweet data into Tweet structs

func ReadCSVFile(fileName string) ([]Tweet, error) {
	file, err := os.Open(fileName)
	if err != nil {
		return nil, err
	}
	defer file.Close()

	reader := csv.NewReader(file)
	reader.FieldsPerRecord = -1

	data, err := reader.ReadAll()
	if err != nil {
		return nil, err
	}

	// Skip the header row (column names)
	if len(data) > 0 {
		data = data[1:]
	}

	var tweets []Tweet
	for _, row := range data {
		if len(row) >= 5 {
			tweets = append(tweets, Tweet{
				TweetID:     row[0],
				UserID:      row[1],
				DateCreated: row[2],
				Text:        row[3],
				Language:    row[4],
			})
		}
	}
	return tweets, nil
}

/* Data Analyzers */

// NewTextAnalyzer creates a new TextAnalyzer with tweets data
func NewTextAnalyzer(tweets []Tweet) *TextAnalyzer {
	ta := &TextAnalyzer{
		Tweets: tweets,
	}
	return ta
}

// WordCount calculates the total number of words across all tweets
func (ta *TextAnalyzer) WordCount() int {
	totalWords := 0
	for _, tweet := range ta.Tweets {
		metadata := fmt.Sprintf("%s %s %s %s", tweet.TweetID, tweet.UserID, tweet.DateCreated, tweet.Language)
		words := ta.tokenize(tweet.Text + " " + metadata)
		totalWords += len(words)
	}
	return totalWords
}

// VocabularySize calculates the number of unique words across all tweets
func (ta *TextAnalyzer) VocabularySize() int {
	uniqueWords := make(map[string]bool)
	for _, tweet := range ta.Tweets {
		tweetid_words := ta.tokenize(tweet.TweetID + " ")
		userid_words := ta.tokenize(tweet.UserID + " ")
		datecreated_words := ta.tokenize(tweet.DateCreated + " ")
		text_words := ta.tokenize(tweet.Text + " ")
		language_words := ta.tokenize(tweet.Language + " ")

		for _, tweetid_word := range tweetid_words {
			uniqueWords[tweetid_word] = true
		}
		for _, userid_word := range userid_words {
			uniqueWords[userid_word] = true
		}
		for _, datecreated_word := range datecreated_words {
			uniqueWords[datecreated_word] = true
		}
		for _, text_word := range text_words {
			uniqueWords[text_word] = true
		}
		for _, language_word := range language_words {
			uniqueWords[language_word] = true
		}
	}
	return len(uniqueWords)
}

type WordCount struct {
	Word  string
	Count int
}

// WordFrequency calculates the frequency of each word across all tweets
func (ta *TextAnalyzer) WordFrequency() []WordCount {
	wordFreq := make(map[string]int)

	for _, tweet := range ta.Tweets {
		tweetid_words := ta.tokenize(tweet.TweetID + " ")
		userid_words := ta.tokenize(tweet.UserID + " ")
		datecreated_words := ta.tokenize(tweet.DateCreated + " ")
		text_words := ta.tokenize(tweet.Text + " ")
		language_words := ta.tokenize(tweet.Language + " ")

		for _, tweetid_word := range tweetid_words {
			wordFreq[tweetid_word]++
			for _, userid_word := range userid_words {
				wordFreq[userid_word]++
			}
			for _, datecreated_word := range datecreated_words {
				wordFreq[datecreated_word]++
			}
			for _, text_word := range text_words {
				wordFreq[text_word]++
			}
			for _, language_word := range language_words {
				wordFreq[language_word]++
			}
		}

	}
	wordCounts := make([]WordCount, 0, len(wordFreq))
	for word, count := range wordFreq {
		wordCounts = append(wordCounts, WordCount{Word: word, Count: count})
	}

	sort.Slice(wordCounts, func(i, j int) bool {
		return wordCounts[i].Count > wordCounts[j].Count
	})

	return wordCounts

}

// CharacterFrequency calculates the frequency of each character across all tweets
func (ta *TextAnalyzer) CharacterFrequency() []struct {
	char  rune
	count int
} {
	charFreq := make(map[rune]int)

	// Count each character across all tweets
	for _, tweet := range ta.Tweets {
		for _, char := range tweet.TweetID {
			// Count all characters, including emojis (excluding spaces)
			if char != ' ' {
				charFreq[char]++
			}
		}
		for _, char := range tweet.UserID {
			// Count all characters, including emojis (excluding spaces)
			if char != ' ' {
				charFreq[char]++
			}
		}
		for _, char := range tweet.DateCreated {
			// Count all characters, including emojis (excluding spaces)
			if char != ' ' {
				charFreq[char]++
			}
		}
		for _, char := range tweet.Text {
			// Count all characters, including emojis (excluding spaces)
			if char != ' ' {
				charFreq[char]++
			}
		}
		for _, char := range tweet.Language {
			// Count all characters, including emojis (excluding spaces)
			if char != ' ' {
				charFreq[char]++
			}
		}
	}

	// Convert the map to a slice of structs for sorting
	var charList []struct {
		char  rune
		count int
	}

	for char, count := range charFreq {
		charList = append(charList, struct {
			char  rune
			count int
		}{char, count})
	}

	// Sort the slice by frequency in descending order
	sort.Slice(charList, func(i, j int) bool {
		return charList[i].count > charList[j].count
	})

	return charList
}

// Helper function to check if a character is alphanumeric
func isLetterOrDigit(char rune) bool {
	return (char >= 'a' && char <= 'z') || (char >= 'A' && char <= 'Z') || (char >= '0' && char <= '9')
}

// Helper function to check if a character is a space
func isSpace(char rune) bool {
	return char == ' '
}

type SymbolCount struct {
	Symbol rune
	Count  int
}

// SymbolFrequency calculates the frequency of symbols (non-alphanumeric characters)
func (ta *TextAnalyzer) SymbolFrequency() []SymbolCount {
	symbolFreq := make(map[rune]int)
	for _, tweet := range ta.Tweets {
		for _, char := range tweet.Text {
			if !isLetterOrDigit(char) && !isSpace(char) {
				symbolFreq[char]++
			}
		}
	}

	symbolCounts := make([]SymbolCount, 0, len(symbolFreq))
	for symbol, count := range symbolFreq {
		symbolCounts = append(symbolCounts, SymbolCount{Symbol: symbol, Count: count})
	}

	sort.Slice(symbolCounts, func(i, j int) bool {
		return symbolCounts[i].Count > symbolCounts[j].Count
	})

	return symbolCounts
}

// StopWordIdentification identifies the most common stop words from all tweets
func (ta *TextAnalyzer) StopWordIdentification(stopWords []string) []string {
	wordSet := make(map[string]bool)
	for _, word := range stopWords {
		wordSet[strings.ToLower(word)] = true
	}

	stopWordList := make([]string, 0)
	for _, tweet := range ta.Tweets {
		words := ta.tokenize(tweet.Text)
		for _, word := range words {
			if wordSet[word] && !contains(stopWordList, word) {
				stopWordList = append(stopWordList, word)
			}
			if len(stopWordList) == 10 { // Limit to 10 stop words
				break
			}
		}
		if len(stopWordList) == 10 {
			break
		}
	}
	return stopWordList
}

// Helper function to check if a slice contains a word
func contains(slice []string, word string) bool {
	for _, v := range slice {
		if v == word {
			return true
		}
	}
	return false
}

type wordPair struct {
	word string
	freq int
}

// getTopNWords returns the top N most frequent words from the word frequency result
func (ta *TextAnalyzer) getTopNWords(n int) []WordCount {
	// Get the sorted word frequencies from WordFrequency
	wordCounts := ta.WordFrequency()

	// Return the top N words
	if len(wordCounts) > n {
		return wordCounts[:n]
	}
	return wordCounts
}

func (ta *TextAnalyzer) tokenize(text string) []string {
	// Regular expression to match:
	// - Date (yyyy-mm-dd), time (00:00:00), sequences of digits connected by a hyphen (-) or colon (:)
	// - Emojis
	// - Alphanumeric words
	// - Words that start with `#` (hashtags) and `@` (mentions)
	re := regexp.MustCompile(`\d{4}-\d{2}-\d{2}|\d{2}:\d{2}:\d{2}|\d+[-:]\d+|[\x{1F300}-\x{1F6FF}\x{1F900}-\x{1FAFF}\x{2600}-\x{27BF}]|\w+|[#@]\w+`)
	return re.FindAllString(strings.ToLower(text), -1)
}

/* Visualizations */

// generateWordCloud creates a word cloud of the top N words
func (ta *TextAnalyzer) generateWordCloud(n int, fileName string) {
	// Get the sorted word frequencies
	wordCounts := ta.WordFrequency()

	// Take the top N words (or fewer if there are less than N)
	if len(wordCounts) > n {
		wordCounts = wordCounts[:n]
	}

	// Create a new word cloud chart
	wc := charts.NewWordCloud()
	items := make([]opts.WordCloudData, 0)

	// Add the top N words to the word cloud
	for _, wordData := range wordCounts {
		items = append(items, opts.WordCloudData{Name: wordData.Word, Value: wordData.Count})
	}

	// Add the series to the word cloud chart and set options
	wc.AddSeries("Word Cloud", items).
		SetGlobalOptions(charts.WithTitleOpts(opts.Title{Title: "Top Words"}))

	// Create and save the file
	file, err := os.Create(fileName)
	if err != nil {
		panic(err)
	}
	defer file.Close()
	wc.Render(file)

	openFile(fileName)
}

// generateBarChart creates a bar chart for posts per month
func (ta *TextAnalyzer) generateBarChart(fileName string) {
	monthFreq := make(map[string]int)

	// Parse and count posts per month
	for _, tweet := range ta.Tweets { // Use the `Tweets` slice in the struct
		// Parse the date with the correct format (assuming DateCreated is in "YYYY-MM-DD HH:MM:SS" format)
		date, err := time.Parse("2006-01-02 15:04:05", tweet.DateCreated)
		if err == nil {
			month := date.Format("2006-01") // Format the date to "YYYY-MM"
			monthFreq[month]++
		} else {
			// Print error if date is not parsed
			fmt.Printf("Failed to parse date: %v\n", tweet.DateCreated)
		}
	}

	// Prepare data for the bar chart
	keys := make([]string, 0, len(monthFreq))
	values := make([]opts.BarData, 0, len(monthFreq))
	for k, v := range monthFreq {
		keys = append(keys, k)
		values = append(values, opts.BarData{Value: v})
	}

	// Sort keys and values by date (ascending order)
	sort.Strings(keys)

	bar := charts.NewBar()
	bar.SetGlobalOptions(charts.WithTitleOpts(opts.Title{Title: "Posts Per Month"}))
	bar.SetXAxis(keys).AddSeries("Posts", values)

	// Create the file and render the chart to it
	file, err := os.Create(fileName)
	if err != nil {
		log.Fatalf("Failed to create file '%s': %v", fileName, err)
	}
	defer file.Close()

	bar.Render(file)

	// Open the file after rendering
	openFile(fileName)
}

// generatePieChart creates a pie chart for symbol distribution
func (ta *TextAnalyzer) generatePieChart(fileName string) {
	// Get all symbol frequencies
	symbolCounts := ta.SymbolFrequency() // Sorted list of SymbolCount

	// Create a new pie chart
	pie := charts.NewPie()
	items := make([]opts.PieData, 0)

	// Add all symbols to the pie chart
	for _, symbolData := range symbolCounts {
		items = append(items, opts.PieData{Name: string(symbolData.Symbol), Value: symbolData.Count})
	}

	// Add the series to the pie chart and set options
	pie.AddSeries("Symbol Distribution", items).
		SetGlobalOptions(charts.WithTitleOpts(opts.Title{Title: "Symbol Distribution"}))

	// Create and save the file
	file, err := os.Create(fileName)
	if err != nil {
		panic(err)
	}
	defer file.Close()
	pie.Render(file)

	openFile(fileName)
}

// openFile opens a file in the default browser or viewer
func openFile(fileName string) {
	var cmd *exec.Cmd

	switch {
	case strings.Contains(os.Getenv("OS"), "Windows"):
		cmd = exec.Command("cmd", "/C", "start", fileName)
	case strings.Contains(os.Getenv("OSTYPE"), "darwin"):
		cmd = exec.Command("open", fileName)
	default: // Assume Linux/Unix
		cmd = exec.Command("xdg-open", fileName)
	}

	if err := cmd.Start(); err != nil {
		log.Fatalf("Failed to open file '%s': %v", fileName, err)
	}

}

func main() {
	var filename string
	fmt.Print("Enter CSV filename: ")
	fmt.Scan(&filename)

	// Read CSV file and extract tweet data
	tweets, err := ReadCSVFile(filename)
	if err != nil {
		fmt.Println("Error reading CSV file:", err)
		return
	}

	// Initialize TextAnalyzer
	ta := NewTextAnalyzer(tweets)

	// 1. Word count
	totalWords := ta.WordCount()
	fmt.Printf("\nWord Count: %d\n", totalWords)

	// 2. Vocabulary size
	vocabSize := ta.VocabularySize()
	fmt.Printf("Vocabulary Size: %d\n", vocabSize)

	// 3. Word frequency
	wordFreq := ta.WordFrequency()
	fmt.Println("\nWord Frequency:")
	for _, wc := range wordFreq {
		fmt.Printf("%s: %d\n", wc.Word, wc.Count)
	}

	// 4. Character frequency (includes letters, digits, and symbols)
	charFreq := ta.CharacterFrequency()
	fmt.Println("\nCharacter Frequency:")
	for _, freq := range charFreq {
		fmt.Printf("%c: %d\n", freq.char, freq.count)
	}

	// 6. Frequency analysis (top 20 most frequent words)
	fmt.Println("\nTop 20 Most Frequent Words:")
	top20Words := ta.getTopNWords(20)
	for _, wc := range top20Words {
		fmt.Printf("%s: %d\n", wc.Word, wc.Count)
	}

	// 7. Stop word identification (top 10 used stop words)
	stopWords := getStopWords()
	commonStopWords := ta.StopWordIdentification(stopWords)
	fmt.Println("\nTop 10 Stop Words:")
	for _, word := range commonStopWords {
		fmt.Println(word)
	}

	// Generate visualizations
	fmt.Println("\nGenerating visualizations...")
	ta.generateWordCloud(20, "wordcloud.html")
	ta.generateBarChart("barchart.html")
	ta.generatePieChart("piechart.html")
	fmt.Println("Visualizations generated: wordcloud.html, barchart.html, piechart.html")
}

// Function to return predefined stop words
// https://gist.github.com/sebleier/554280
func getStopWords() []string {
	return []string{
		"i", "me", "my", "myself", "we", "our", "ours", "ourselves", "you", "your",
		"yours", "yourself", "yourselves", "he", "him", "his", "himself", "she",
		"her", "hers", "herself", "it", "its", "itself", "they", "them", "their",
		"theirs", "themselves", "what", "which", "who", "whom", "this", "that",
		"these", "those", "am", "is", "are", "was", "were", "be", "been", "being",
		"have", "has", "had", "having", "do", "does", "did", "doing", "a", "an",
		"the", "and", "but", "if", "or", "because", "as", "until", "while", "of",
		"at", "by", "for", "with", "about", "against", "between", "into", "through",
		"during", "before", "after", "above", "below", "to", "from", "up", "down",
		"in", "out", "on", "off", "over", "under", "again", "further", "then",
		"once", "here", "there", "when", "where", "why", "how", "all", "any",
		"both", "each", "few", "more", "most", "other", "some", "such", "no", "nor",
		"not", "only", "own", "same", "so", "than", "too", "very", "s", "t", "can",
		"will", "just", "don", "should", "now",
	}
}
