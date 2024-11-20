/**
 * ********************
 * Last names: CAYANAN, DEL CARMEN, MONTANO, TAN
 * Language: Kotlin
 * Paradigm(s): Object-oriented programming
 * ********************
 */
import java.io.File

fun main() {
    val filePath = getFilePath()
    val fileReader = FileReader()

    // Load data file
    val data: List<Data> = try {
        File(filePath).inputStream().use { inputStream ->
            fileReader.readFile(inputStream)
        }
    }catch(e: Exception){
        println("Error reading file: ${e.message}")
        return
    }

    val analyzer = CorpusAnalyzer()
    val visualizer = DataVisualization()

    while(true){
        displayMenu()
        val choice = readln().toIntOrNull() ?: continue

        when(choice){
            1 -> println("Total number of words: ${analyzer.calculateWordCount(data)}")
            2 -> println("Vocabulary Size: ${analyzer.calculateVocabularySize(data)}")
            3 -> displayWordFrequency(analyzer.calculateWordFrequency(data))
            4 -> displayCharFrequency(analyzer.calculateCharFrequency(data))
            5 -> displayTopWords(analyzer.calculateWordFrequency(data))
            6 -> println("10 Common Stop Words: ${analyzer.identifyStopWords(data).keys}")
            7 -> visualizer.createWordCloud(analyzer.calculateWordFrequency(data))
            8 -> visualizer.createBarGraph(visualizer.getMonthlyPostCounts(data))
            9 -> visualizer.createPieChart(analyzer.calculateCharFrequency(data))
            10 -> {
                println("Exiting program.")
                break
            }
            else -> println("Invalid choice. Please select a valid option.")
        }
    }
}

fun getFilePath(): String{
    print("Enter the path to the CSV file: ")
    return readln()
}

fun displayMenu(){
    print("\n" +
    """
    Corpus Analysis
    -------------------------
    [1] Word Count
    [2] Vocabulary Size
    [3] Word Frequency
    [4] Character Frequency
    [5] Frequency Analysis
    [6] Stop Word Identification
    -------------------------
    Data Visualization
    -------------------------
    [7] Word Cloud of Top 20 most frequent words
    [8] Bar Chart of Total Number of Posts per Month
    [9] Pie Chart of Symbols
    -------------------------
    [10] Exit
    -------------------------
    Enter choice of action: 
    """.trimIndent()
    )
}

fun displayWordFrequency(wordFrequency: Map<String, Int>){
    println("Word Frequency:")
    wordFrequency.forEach { (word, frequency) ->
        println("$word: $frequency")
    }
}

fun displayTopWords(wordFrequency: Map<String, Int>){
    val top20Words = wordFrequency.entries.sortedByDescending { it.value }.take(20)
    println("Top 20 Most Frequent Words:")
    top20Words.forEach { (word, count) ->
        println("$word: $count")
    }
}

fun displayCharFrequency(charFrequency: Map<String, Int>){
    println("Char Frequency:")
    charFrequency.forEach { (character, frequency) ->
        println("$character: $frequency")
    }
}