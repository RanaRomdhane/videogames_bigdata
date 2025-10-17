-- Création de la base de données pour organiser les tables (facultatif)
CREATE DATABASE IF NOT EXISTS video_games_db;
USE video_games_db;

-- ------------------------------------------------------------------------------------------------
-- 1. CREATION DE LA TABLE EXTERNE POUR LE FICHIER CSV
-- ------------------------------------------------------------------------------------------------
-- La table externe pointe vers le fichier CSV (déjà transféré sur HDFS ou dans un dossier accessible).
-- Le chemin de destination sur la VM Cloudera pourrait être : /user/cloudera/dataset.csv
--
-- Si votre fichier est sur HDFS: hdfs dfs -put <chemin_local_vm>/dataset.csv /user/cloudera/
-- Si vous l'avez placé dans le dossier partagé: /mnt/hgfs/KaggleData/dataset.csv (chemin dans la VM)

CREATE EXTERNAL TABLE IF NOT EXISTS games_raw (
    rank INT,
    name STRING,
    platform STRING,
    year INT, -- Le champ YEAR est traité comme INT
    genre STRING,
    publisher STRING,
    na_sales DECIMAL(10, 2), -- Ventes en Millions
    eu_sales DECIMAL(10, 2),
    jp_sales DECIMAL(10, 2),
    other_sales DECIMAL(10, 2),
    global_sales DECIMAL(10, 2)
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES (
   "separatorChar" = ",",
   "quoteChar"     = "\""
)
-- IMPORTANT : Skip le header CSV
TBLPROPERTIES ("skip.header.line.count"="1");

-- ------------------------------------------------------------------------------------------------
-- 2. CHARGEMENT DES DONNÉES (Assurez-vous que le chemin est correct sur votre HDFS ou local)
-- ------------------------------------------------------------------------------------------------
-- Remplacez /user/cloudera/dataset.csv par le chemin réel de votre fichier sur HDFS.
LOAD DATA INPATH '/user/videogames/raw/vgsales.csv' -- Assurez-vous d'avoir uploadé le fichier .csv sur HDFS
OVERWRITE INTO TABLE games_raw;