import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Reducer;
import java.io.*;
import java.util.*;

public class Top10Reducer extends Reducer<NullWritable, Text, Text, NullWritable> {
    private TreeMap<Double, String> top = new TreeMap<Double,String>();

    @Override
    protected void reduce(NullWritable key, Iterable<Text> values, Context context) throws IOException, InterruptedException {
        for (Text t : values) {
            String s = t.toString();
            String[] parts = s.split("\t",4);
            double g = 0.0;
            try { g = Double.parseDouble(parts[0]); } catch(Exception e) {}
            top.put(g, s);
            if (top.size() > 10) top.remove(top.firstKey());
        }
        // output descending
        for (Map.Entry<Double,String> e : top.descendingMap().entrySet()) {
            Text out = new Text(e.getValue()); // "global\tname\tplatform\tyear"
            context.write(out, NullWritable.get());
        }
    }
}
