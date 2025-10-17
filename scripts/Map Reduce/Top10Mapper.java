import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Mapper;
import java.io.*;
import java.util.*;

public class Top10Mapper extends Mapper<LongWritable, Text, NullWritable, Text> {
    private TreeMap<Double, String> top = new TreeMap<Double,String>();

    @Override
    protected void map(LongWritable key, Text value, Context context) throws IOException, InterruptedException {
        String line = value.toString();
        if (line.startsWith("Rank,")) return;
        String[] p = line.split(",", -1);
        if (p.length < 11) return;
        String name = p[1];
        String platform = p[2];
        String year = p[3];
        double global = 0.0;
        try { global = Double.parseDouble(p[10]); } catch(Exception e){}
        String rec = global + "\t" + name + "\t" + platform + "\t" + year;
        top.put(global, rec);
        if (top.size() > 100) top.remove(top.firstKey()); // keep top 100 per mapper
    }

    @Override
    protected void cleanup(Context context) throws IOException, InterruptedException {
        for (Map.Entry<Double,String> e : top.descendingMap().entrySet()) {
            context.write(NullWritable.get(), new Text(e.getValue()));
        }
    }
}
