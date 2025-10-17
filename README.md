# 🎮 Video Games Sales Analysis - Big Data Project

A comprehensive Big Data analysis project exploring video game sales trends using the complete Hadoop ecosystem on Cloudera VM.

[![Hadoop](https://img.shields.io/badge/Hadoop-3.0+-yellow?logo=apache-hadoop)](https://hadoop.apache.org/)
[![Spark](https://img.shields.io/badge/Spark-2.0+-orange?logo=apache-spark)](https://spark.apache.org/)
[![Hive](https://img.shields.io/badge/Hive-2.0+-blue)](https://hive.apache.org/)

## 📋 Project Overview

This project demonstrates the power of distributed computing by analyzing **16,206 video games** across **31 platforms** and **12 genres** (1980-2016) using four different Big Data technologies:

- **Apache Hive** - SQL-like queries for data warehousing
- **Apache Pig** - ETL data transformation pipelines
- **MapReduce** - Low-level distributed processing
- **Apache Spark** - High-performance in-memory computing

### 🎯 Key Analyses

- 🏆 Top 10 best-selling games worldwide
- 📊 Sales statistics by game genre
- 🌍 Regional market distribution (NA, EU, JP, Others)
- 📈 Comparative performance benchmarking

## 🗂️ Project Structure

```
videogames-bigdata/
├── data/
│   └── vgsales.csv                    # Dataset (Kaggle VGSales)
├── scripts/
│   ├── Hive/                          # HiveQL scripts
│   │   ├── 01_setup_load.hql         # Table creation
│   │   └── 02_hive_analysis.hql           # Analysis queries
│   ├── Map Reduce/                    # MapReduce Java programs
│   │   ├── GenreStatsMapper.java
│   │   ├── GenreStatsReducer.java
│   │   ├── Top10Mapper.java
│   │   └── Top10Reducer.java ..
│   ├── PIG/                           # Pig Latin scripts
│   │   └── videogames_analysis.pig
│   └── spark/                         # PySpark scripts
│       └── analysis.py
├── results/                           # Analysis outputs
│   ├── hive_exports_final/           # Hive query results
│   ├── pig_export/                   # Pig job outputs
│   ├── spark_export/                 # Spark analysis results
│   └── mapreduce_export/             # MapReduce job outputs
└── BigDataRapportProjet.pdf          # Full project report (French)
```

## 🚀 Getting Started

### Prerequisites

- Cloudera QuickStart VM (5.13 or later)
- Minimum 8GB RAM allocated to VM
- Dataset: [VGSales from Kaggle](https://www.kaggle.com/gregorut/videogamesales)

### Installation & Setup

**1. Clone the Repository**

```bash
git clone https://github.com/RanaRomdhane/videogames-bigdata.git
cd videogames-bigdata
```

**2. Upload Dataset to HDFS**

```bash
# Create directory structure
hdfs dfs -mkdir -p /user/videogames/raw

# Upload the CSV file
hdfs dfs -put data/vgsales.csv /user/videogames/raw/

# Verify upload
hdfs dfs -ls /user/videogames/raw/
```

**3. Create Output Directories on HDFS**

```bash
# Create output directories for each technology
hdfs dfs -mkdir -p /user/videogames/output/hive
hdfs dfs -mkdir -p /user/videogames/output/pig
hdfs dfs -mkdir -p /user/videogames/output/mapreduce
hdfs dfs -mkdir -p /user/videogames/output/spark

# Verify directory creation
hdfs dfs -ls /user/videogames/
hdfs dfs -ls /user/videogames/output/
```

**4. Verify HDFS Setup**

```bash
# Check if dataset is properly uploaded
hdfs dfs -ls -h /user/videogames/raw/vgsales.csv

# View first few lines of the dataset
hdfs dfs -cat /user/videogames/raw/vgsales.csv | head -n 5

# Check HDFS health and available space
hdfs dfs -df -h
```

## 📊 Running Analyses

### Option A: Run Individual Technologies

Choose the technology you want to explore:

#### 🔵 Apache Hive

```bash
# Navigate to Hive scripts
cd scripts/Hive/

# Load data and create tables
hive -f 01_setup_load.hql

# Run analyses
hive -f 02_analysis.hql
```

**Key Queries:**
- Total games, genres, and platforms statistics
- Top 10 games by global sales
- Genre performance analysis
- Regional sales breakdown

**Results Location:** `results/hive_exports_final/`

#### 🟠 Apache Pig

```bash
# Navigate to Pig scripts
cd scripts/PIG/

# Execute Pig script
pig -x mapreduce videogames_analysis.pig
```

**Outputs:**
- Top 10 games by global sales
- Genre statistics (count, total sales, average)
- Regional sales breakdown

**Results Location:** `results/pig_export/`

#### 🟢 MapReduce (Java)

```bash
# Navigate to MapReduce directory
cd scripts/Map\ Reduce/

# Compile Java classes
javac -classpath `hadoop classpath` *.java

# Create JAR
jar cf videogames.jar *.class

# Run Genre Statistics Analysis
hadoop jar videogames.jar GenreStatsDriver \
  /user/videogames/raw/vgsales.csv \
  /user/videogames/output/mapreduce/genre

# Run Top 10 Analysis
hadoop jar videogames.jar Top10Driver \
  /user/videogames/raw/vgsales.csv \
  /user/videogames/output/mapreduce/top10

# Run Regional Analysis
hadoop jar videogames.jar RegionalDriver \
  /user/videogames/raw/vgsales.csv \
  /user/videogames/output/mapreduce/regional
```

**Results Location:** `results/mapreduce_export/`

#### 🔴 Apache Spark

```bash
# Navigate to Spark scripts
cd scripts/spark/

# Submit PySpark job
spark-submit \
  --master yarn \
  --deploy-mode client \
  --num-executors 3 \
  --executor-memory 2G \
  videogames_analysis.py
```

**Features:**
- In-memory processing for 100x speed
- Complete DataFrame API usage
- Automatic results export to HDFS

**Results Location:** `results/spark_export/`

## 📥 Viewing Results

### Local Results Files

All analysis results are already exported in the `results/` directory:

```bash
# View Hive results
cat results/hive_exports_final/*.csv

# View Pig results
cat results/pig_export/*.txt

# View Spark results
cat results/spark_export/*.csv

# View MapReduce results
cat results/mapreduce_export/*.txt
```

### Retrieve Fresh Results from HDFS

If you've run new analyses and want to download the latest results:

```bash
# Create local results directory
mkdir -p results/latest

# Download Hive results
hdfs dfs -get /user/videogames/output/hive/* results/latest/hive/

# Download Pig results
hdfs dfs -cat /user/videogames/output/pig/* > results/latest/pig_results.txt

# Download MapReduce results
hdfs dfs -get /user/videogames/output/mapreduce/* results/latest/mapreduce/

# Download Spark results
hdfs dfs -get /user/videogames/output/spark/* results/latest/spark/
```

### View Results Directly on HDFS

```bash
# View Top 10 games (Pig)
hdfs dfs -cat /user/videogames/output/pig/top10/part-*

# View Genre statistics (MapReduce)
hdfs dfs -cat /user/videogames/output/mapreduce/genre/part-*

# View Spark results
hdfs dfs -cat /user/videogames/output/spark/genre_analysis/part-*
```

## 🏆 Sample Results

### Top 3 Best-Selling Games

| Rank | Game | Platform | Year | Sales (M) |
|------|------|----------|------|-----------|
| 1 | Wii Sports | Wii | 2006 | 82.74 |
| 2 | Super Mario Bros. | NES | 1985 | 40.24 |
| 3 | Mario Kart Wii | Wii | 2008 | 35.82 |

### Sales by Genre (Top 5)

| Genre | Total Sales (M) | Avg Sales (M) | # Games |
|-------|-----------------|---------------|---------|
| Action | 1,717 | 0.53 | 3,232 |
| Sports | 1,309 | 0.57 | 2,298 |
| Shooter | 1,021 | 0.81 | 1,268 |
| Role-Playing | 923 | 0.63 | 1,463 |
| Platform | 827 | 0.95 | 868 |

### Regional Market Share

- 🇺🇸 North America: **49.1%** (4,319M)
- 🇪🇺 Europe: **27.3%** (2,403M)
- 🇯🇵 Japan: **14.5%** (1,279M)
- 🌏 Others: **9.1%** (787M)

## ⚡ Performance Comparison

| Technology | Query Time | Ease of Use | Best For |
|------------|------------|-------------|----------|
| **Hive** | Moderate | ⭐⭐⭐⭐⭐ | SQL analysts, ad-hoc queries |
| **Pig** | Moderate | ⭐⭐⭐⭐ | ETL pipelines, data transformation |
| **MapReduce** | Slow | ⭐⭐ | Custom algorithms, full control |
| **Spark** | Fast | ⭐⭐⭐⭐ | Iterative processing, ML, real-time |

**Key Finding:** Spark is **4-5x faster** than MapReduce for iterative operations due to in-memory processing.

## 🛠️ Troubleshooting

### Common Issues

**Problem:** `No such file or directory` on HDFS
```bash
# Solution: Verify paths
hdfs dfs -ls /user/videogames/
```

**Problem:** MapReduce job stuck
```bash
# Solution: Check YARN logs
# Access: http://localhost:8088
```

**Problem:** Spark executor memory errors
```bash
# Solution: Increase memory allocation
spark-submit --executor-memory 4G ...
```

**Problem:** Permission denied
```bash
# Solution: Fix HDFS permissions
hdfs dfs -chmod -R 755 /user/videogames/
```

## 📚 Technologies Used

| Tool | Version | Purpose |
|------|---------|---------|
| Hadoop HDFS | 3.0+ | Distributed storage |
| Apache Hive | 2.0+ | SQL data warehousing |
| Apache Pig | 0.17+ | ETL scripting |
| MapReduce | 3.0+ | Batch processing |
| Apache Spark | 2.4+ | In-memory computing |
| Cloudera VM | 5.13+ | Integrated platform |

## 📖 Documentation

For detailed technical documentation, methodology, and code explanations, see:
- 📄 **Full Report:** [`BigDataRapportProjet.pdf`](BigDataRapportProjet.pdf) (French)
- 📊 **Dataset Source:** [Kaggle VGSales](https://www.kaggle.com/gregorut/videogamesales)
- 📁 **Results:** Pre-exported analysis results available in `results/` directory

## 📜 License

This project is developed for educational purposes as part of a Big Data university course.

## 🙏 Acknowledgments

- Dataset: Gregory Smith (Kaggle)
- Platform: Cloudera QuickStart VM
- Apache Software Foundation for Hadoop ecosystem

---

⭐ **Star this repo** if you find it helpful for learning Big Data technologies!

📧 **Questions?** Open an issue or check the [full documentation](BigDataRapportProjet.pdf).