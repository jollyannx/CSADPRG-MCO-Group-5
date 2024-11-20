/**
 * ********************
 * Last names: CAYANAN, DEL CARMEN, MONTANO, TAN
 * Language: Kotlin
 * Paradigm(s): Object-oriented programming
 * ********************
 */
import com.kennycason.kumo.CollisionMode
import com.kennycason.kumo.WordCloud
import com.kennycason.kumo.WordFrequency
import com.kennycason.kumo.bg.CircleBackground
import com.kennycason.kumo.font.KumoFont
import com.kennycason.kumo.font.scale.SqrtFontScalar
import com.kennycason.kumo.palette.ColorPalette
import org.knowm.xchart.CategoryChartBuilder
import org.knowm.xchart.PieChart
import java.awt.Color
import java.awt.Dimension
import org.knowm.xchart.SwingWrapper
import java.awt.Font
import java.time.LocalDate
import java.time.format.DateTimeFormatter

class DataVisualization {
    fun createWordCloud(wordFrequencies: Map<String, Int>) {
        val top20WordFrequencies = wordFrequencies
            .entries
            .take(20)
            .map { WordFrequency(it.key, it.value) }

        val dimension = Dimension(400, 400)
        val wordCloud = WordCloud(dimension, CollisionMode.PIXEL_PERFECT)

        wordCloud.setPadding(10)
        wordCloud.setBackground(CircleBackground(200))
        wordCloud.setColorPalette(
            ColorPalette(
                Color(0xf9c0ab),
                Color(0xcfe1ed),
                Color(0xc6cf9a),
                Color(0xf2cf75),
                Color(0x3f4d34),
                Color(0xfcfafb)
            )
        )
        wordCloud.setFontScalar(SqrtFontScalar(10, 40))
        wordCloud.setKumoFont(KumoFont(Font("Noto Color Emoji", Font.PLAIN, 10)))
        wordCloud.build(top20WordFrequencies)
        wordCloud.writeToFile("output/wordCloud.png")
        println("\nWord cloud generated and saved to output/wordCloud.png!")
    }

    fun getMonthlyPostCounts(tweets: List<Data>): Map<String, Int>{
        val monthFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss")
        val monthCounts = mutableMapOf<String, Int>()

        for(tweet in tweets){
            val month = LocalDate.parse(tweet.dateCreated, monthFormatter).month.toString()
            monthCounts[month] = monthCounts.getOrDefault(month, 0) + 1
        }
        return monthCounts
    }

    fun createBarGraph(monthlyPosts: Map<String, Int>){
        val chart = CategoryChartBuilder().width(1000).height(800).title("Total Number of Posts per Month")
            .xAxisTitle("Month").yAxisTitle("Number of Posts").build()

        val months = monthlyPosts.keys.toList()
        val postsCount = monthlyPosts.values.toList()

        chart.addSeries("Posts per Month", months, postsCount)
        SwingWrapper(chart).displayChart()
        println("Bar graph displayed successfully!")
    }

    fun createPieChart(charFrequencies: Map<String, Int>){
        val pieChart = PieChart(800, 600)
        pieChart.title = "Symbol Distribution"

        // Filter symbols; a character that is neither a digit / letter
        val symbolFrequencies = charFrequencies.filter { (char, _) ->
            char.any() { !it.isLetterOrDigit() }
        }

        for((symbol, frequency) in symbolFrequencies){
            pieChart.addSeries(symbol, frequency)
        }

        SwingWrapper(pieChart).displayChart()
        println("Pie chart displayed successfully!")
    }
}
