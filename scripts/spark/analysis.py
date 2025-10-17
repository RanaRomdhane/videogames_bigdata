from pyspark import SparkContext, SparkConf
from pyspark.sql import SQLContext
from pyspark.sql.functions import *
from pyspark.sql.types import *

# Creer la configuration Spark
conf = SparkConf().setAppName("VideoGamesAnalysis")
sc = SparkContext(conf=conf)
sqlContext = SQLContext(sc)

# Methode alternative pour charger CSV dans Spark 1.6
# D abord charger sans schema, puis convertir les types
df = sqlContext.read.format("text").load("/user/videogames/raw/vgsales.csv")

# Convertir en RDD et parser manuellement les lignes
def parse_line(line):
    parts = line.value.split(',')
    try:
        return (
            int(parts[0]), parts[1], parts[2], int(parts[3]), parts[4], parts[5],
            float(parts[6]), float(parts[7]), float(parts[8]), float(parts[9]), float(parts[10])
        )
    except:
        return None

# Parser les donnees (en sautant l en tete)
header = df.first()
parsed_rdd = df.filter(df.value != header.value).map(parse_line).filter(lambda x: x is not None)

# Schema des donnees
schema = StructType([
    StructField("rank", IntegerType(), True),
    StructField("name", StringType(), True),
    StructField("platform", StringType(), True),
    StructField("year", IntegerType(), True),
    StructField("genre", StringType(), True),
    StructField("publisher", StringType(), True),
    StructField("na_sales", DoubleType(), True),
    StructField("eu_sales", DoubleType(), True),
    StructField("jp_sales", DoubleType(), True),
    StructField("other_sales", DoubleType(), True),
    StructField("global_sales", DoubleType(), True)
])

# Creer le DataFrame
clean_df = sqlContext.createDataFrame(parsed_rdd, schema)

print "=== STATISTIQUES GENERALES ==="
print "Nombre total de jeux: " + str(clean_df.count())
print "Nombre de genres: " + str(clean_df.select('genre').distinct().count())
print "Nombre de plateformes: " + str(clean_df.select('platform').distinct().count())

print "\n=== TOP 10 JEUX ==="
clean_df.select("name", "platform", "year", "global_sales") \
        .orderBy(desc("global_sales")) \
        .show(10)

print "\n=== ANALYSE PAR GENRE ==="
genre_stats = clean_df.groupBy("genre") \
    .agg(count("*").alias("nb_jeux"),
         sum("global_sales").alias("total_ventes"),
         avg("global_sales").alias("vente_moyenne"),
         max("global_sales").alias("meilleure_vente")) \
    .orderBy(desc("total_ventes"))

genre_stats.show()

print "\n=== ANALYSE REGIONALE ==="
regional = clean_df.agg(
    sum("na_sales").alias("Amerique_Nord"),
    sum("eu_sales").alias("Europe"),
    sum("jp_sales").alias("Japon"),
    sum("other_sales").alias("Autres"),
    sum("global_sales").alias("Total_Monde")
).collect()[0]

for region in regional.asDict():
    valeur = regional[region]
    print "%s: %.2fM" % (region, valeur)

# Sauvegarder resultats en texte simple
print "\n=== SAUVEGARDE RESULTATS ==="
genre_stats.rdd.map(lambda row: ",".join([str(x) for x in row])) \
    .coalesce(1) \
    .saveAsTextFile("/user/videogames/output/spark_genre_analysis")

print "Analyses terminees et sauvegardees!"
sc.stop()
