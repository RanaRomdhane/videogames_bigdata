USE video_games_db;

-- ------------------------------------------------------------------------------------------------
-- === STATISTIQUES GENERALES ===
-- ------------------------------------------------------------------------------------------------

INSERT OVERWRITE LOCAL DIRECTORY '/tmp/hive_results/stats_generales'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ':'
SELECT 'Nombre total de jeux', COUNT(DISTINCT name) FROM games_raw
UNION ALL
SELECT 'Nombre de genres', COUNT(DISTINCT genre) FROM games_raw
UNION ALL
SELECT 'Nombre de plateformes', COUNT(DISTINCT platform) FROM games_raw;

-- ------------------------------------------------------------------------------------------------
-- === TOP 10 JEUX ===
-- ------------------------------------------------------------------------------------------------
-- Utilise le même format de sortie pour un fichier HDFS

INSERT OVERWRITE DIRECTORY '/user/cloudera/hive_results/top_10_jeux'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '|'
SELECT
    name,
    platform,
    year,
    global_sales
FROM games_raw
ORDER BY global_sales DESC
LIMIT 10;

-- ------------------------------------------------------------------------------------------------
-- === ANALYSE PAR GENRE ===
-- ------------------------------------------------------------------------------------------------

INSERT OVERWRITE DIRECTORY '/user/cloudera/hive_results/analyse_par_genre'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '|'
SELECT
    genre,
    COUNT(*) AS nb_jeux,
    SUM(global_sales) AS total_ventes,
    AVG(global_sales) AS vente_moyenne,
    MAX(global_sales) AS meilleure_vente
FROM games_raw
GROUP BY genre
ORDER BY total_ventes DESC;

-- ------------------------------------------------------------------------------------------------
-- === ANALYSE REGIONALE ===
-- ------------------------------------------------------------------------------------------------

-- Nous utilisons un format simple clé-valeur pour les totaux régionaux

INSERT OVERWRITE DIRECTORY '/user/cloudera/hive_results/analyse_regionale'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ':'
SELECT 'Amerique_Nord', SUM(na_sales) FROM games_raw
UNION ALL
SELECT 'Europe', SUM(eu_sales) FROM games_raw
UNION ALL
SELECT 'Autres', SUM(other_sales) FROM games_raw
UNION ALL
SELECT 'Japon', SUM(jp_sales) FROM games_raw
UNION ALL
SELECT 'Total_Monde', SUM(global_sales) FROM games_raw;