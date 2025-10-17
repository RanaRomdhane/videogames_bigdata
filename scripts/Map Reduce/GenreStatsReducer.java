import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Reducer;
import java.io.*;

public class GenreStatsReducer extends Reducer<Text, Text, Text, Text> {
    private Text outVal = new Text();

    @Override
    protected void reduce(Text key, Iterable<Text> values, Context context) throws IOException, InterruptedException {
        int nbJeux = 0;
        double totalVentes = 0;
        double meilleureVente = 0;

        for (Text val : values) {
            String[] parts = val.toString().split(",", -1);
            int count = Integer.parseInt(parts[0]);
            double ventes = Double.parseDouble(parts[1]);

            nbJeux += count;
            totalVentes += ventes;
            if (ventes > meilleureVente) meilleureVente = ventes;
        }

        double venteMoyenne = totalVentes / nbJeux;

        outVal.set(nbJeux + "," + totalVentes + "," + venteMoyenne + "," + meilleureVente);
        context.write(key, outVal);
    }
}
