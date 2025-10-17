import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Mapper;
import java.io.*;
import java.util.*;

public class GenreStatsMapper extends Mapper<LongWritable, Text, Text, Text> {
    private Text outKey = new Text();
    private Text outVal = new Text();
    
    // Liste des genres valides
    private static final Set<String> VALID_GENRES = new HashSet<>(Arrays.asList(
        "Action","Adventure","Fighting","Misc","Platform","Puzzle","Racing",
        "Role-Playing","Shooter","Simulation","Sports","Strategy"
    ));

    @Override
    protected void map(LongWritable key, Text value, Context context) throws IOException, InterruptedException {
        String line = value.toString();

        // Ignorer l'en-tête
        if (line.startsWith("Rank,")) return;

        String[] p = line.split(",", -1);
        if (p.length < 11) return;

        String genre = p[4].trim();
        if (!VALID_GENRES.contains(genre)) return;  // Filtrage des genres invalides

        double globalSales = 0;
        try { globalSales = Double.parseDouble(p[10]); } catch (Exception e) { }

        outKey.set(genre);
        outVal.set("1," + globalSales);
        context.write(outKey, outVal);
    }
}
