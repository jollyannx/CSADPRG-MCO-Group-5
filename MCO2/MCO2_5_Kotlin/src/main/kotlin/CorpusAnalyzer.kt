/**
 * ********************
 * Last names: CAYANAN, DEL CARMEN, MONTANO, TAN
 * Language: Kotlin
 * Paradigm(s): Object-oriented programming
 * ********************
 */
class CorpusAnalyzer {
    fun calculateWordCount(tweets: List<Data>): Int{
        return tweets.sumOf { tweet ->
            listOf(tweet.tweetId, tweet.userId, tweet.dateCreated, tweet.text, tweet.language)
                .sumOf { field -> field.split(" ").size }
        }
    }

    fun calculateVocabularySize(tweets: List<Data>): Int{
        return tweets.flatMap { tweet ->
            listOf(tweet.tweetId, tweet.userId, tweet.dateCreated, tweet.text, tweet.language)
                .flatMap { field -> field.split(" ") }
        }.toSet().size
    }

    fun calculateWordFrequency(tweets: List<Data>): Map<String, Int>{
        val wordFrequency = mutableMapOf<String, Int>()

        for(tweet in tweets){
            listOf(tweet.tweetId, tweet.userId, tweet.dateCreated, tweet.text, tweet.language).forEach { field ->
                field.split(" ").forEach { word ->
                    if (word.isNotEmpty()) {
                        wordFrequency[word] = wordFrequency.getOrDefault(word, 0) + 1
                    }
                }
            }
        }
        return wordFrequency.toList()
            .sortedWith(compareByDescending<Pair<String, Int>> { it.second }
            .thenBy { it.first })
            .toMap()
    }

    // Reads character and considers the emojis as well
    fun calculateCharFrequency(tweets: List<Data>): Map<String, Int> {
        val charFrequency = mutableMapOf<String, Int>()

        for (tweet in tweets) {
            listOf(tweet.tweetId, tweet.userId, tweet.dateCreated, tweet.text, tweet.language).forEach { field ->
                field.codePoints()
                    .filter { codePoint -> codePoint != 0xFE0F } // To skip the variation selector-16
                    .forEach { codePoint ->
                        val character = String(Character.toChars(codePoint))
                        if (character.isNotBlank()) {
                            charFrequency[character] = charFrequency.getOrDefault(character, 0) + 1
                        }
                    }
            }
        }

        return charFrequency.toList()
            .sortedByDescending { it.second }
            .toMap()
    }

    fun identifyStopWords(tweets: List<Data>): Map<String, Int>{
        val predefinedStopWords = setOf(
            "the", "and", "a", "of", "to", "in", "is", "it",
            "that", "on", "yeah", "so", "or", "but", "my", "them",
            "themselves", "although", "any", "let", "like", "onto"
        )

        val wordFrequency = calculateWordFrequency(tweets)
        val stopWordsWithFrequencies = wordFrequency.filterKeys { it in predefinedStopWords }

        return stopWordsWithFrequencies.toList()
            .sortedByDescending { it.second }
            .take(10)
            .toMap()
    }
}