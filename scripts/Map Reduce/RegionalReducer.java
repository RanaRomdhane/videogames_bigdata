import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Reducer;
import java.io.*;

public class RegionalReducer extends Reducer<Text, DoubleWritable, Text, DoubleWritable> {
    private DoubleWritable outVal = new DoubleWritable();
    @Override
    protected void reduce(Text key, Iterable<DoubleWritable> values, Context context) throws IOException, InterruptedException {
        double sum = 0;
        for (DoubleWritable v : values) sum += v.get();
        outVal.set(sum);
        context.write(key, outVal);
    }
}
