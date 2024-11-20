/**
 * ********************
 * Last names: CAYANAN, DEL CARMEN, MONTANO, TAN
 * Language: Kotlin
 * Paradigm(s): Object-oriented programming
 * ********************
 */
import java.io.InputStream

class FileReader {
    fun readFile(inputStream: InputStream): List<Data> {
        val reader = inputStream.bufferedReader()
        reader.readLine()

        return reader.lineSequence()
            .filter { it.isNotBlank() }
            .map {
                val (tweetId, userId, dateCreated, text, language) = it.split(',', ignoreCase = false, limit = 5)
                Data(
                    tweetId.trim(),
                    userId.trim(),
                    dateCreated.trim(),
                    text.trim(),
                    language.trim()
                )
            }.toList()
    }
}

