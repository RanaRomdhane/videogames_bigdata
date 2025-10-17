import org.apache.hadoop.io.*;
import org.apache.hadoop.mapreduce.Mapper;
import java.io.*;

public class RegionalMapper extends Mapper<LongWritable, Text, Text, DoubleWritable> {
    private Text outKey = new Text();
    private DoubleWritable outVal = new DoubleWritable();

    @Override
    protected void map(LongWritable key, Text value, Context context) throws IOException, InterruptedException {
        String line = value.toString();
        if (line.startsWith("Rank,")) return;
        String[] p = line.split(",", -1);
        if (p.length < 11) return;
        double na = 0, eu=0, jp=0, other=0, global=0;
        try { na = Double.parseDouble(p[6]); } catch(Exception e){}
        try { eu = Double.parseDouble(p[7]); } catch(Exception e){}
        try { jp = Double.parseDouble(p[8]); } catch(Exception e){}
        try { other = Double.parseDouble(p[9]); } catch(Exception e){}
        try { global = Double.parseDouble(p[10]); } catch(Exception e){}
        outKey.set("NA_Sales"); outVal.set(na); context.write(outKey, outVal);
        outKey.set("EU_Sales"); outVal.set(eu); context.write(outKey, outVal);
        outKey.set("JP_Sales"); outVal.set(jp); context.write(outKey, outVal);
        outKey.set("Other_Sales"); outVal.set(other); context.write(outKey, outVal);
        outKey.set("Global_Sales"); outVal.set(global); context.write(outKey, outVal);
    }
}
