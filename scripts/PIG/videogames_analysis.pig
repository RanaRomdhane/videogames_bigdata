-- videogames_analysis.pig

-- Charger le CSV brut comme texte
raw = LOAD '/user/videogames/raw/vgsales.csv' AS (line:chararray);

-- Enlever l’en-tête (on garde toutes les lignes sauf celle qui commence par "Rank")
data = FILTER raw BY NOT (line matches 'Rank%');

-- Parser avec STRSPLIT (11 colonnes attendues)
parsed = FOREACH data GENERATE
    (int)TRIM((chararray)STRSPLIT(line,',',11).$0) AS rank,
    TRIM((chararray)STRSPLIT(line,',',11).$1) AS name,
    TRIM((chararray)STRSPLIT(line,',',11).$2) AS platform,
    (int)((TRIM((chararray)STRSPLIT(line,',',11).$3) == '' ? '0' : TRIM((chararray)STRSPLIT(line,',',11).$3))) AS year,
    TRIM((chararray)STRSPLIT(line,',',11).$4) AS genre,
    TRIM((chararray)STRSPLIT(line,',',11).$5) AS publisher,
    (double)((TRIM((chararray)STRSPLIT(line,',',11).$6) == '' ? '0.0' : TRIM((chararray)STRSPLIT(line,',',11).$6))) AS na_sales,
    (double)((TRIM((chararray)STRSPLIT(line,',',11).$7) == '' ? '0.0' : TRIM((chararray)STRSPLIT(line,',',11).$7))) AS eu_sales,
    (double)((TRIM((chararray)STRSPLIT(line,',',11).$8) == '' ? '0.0' : TRIM((chararray)STRSPLIT(line,',',11).$8))) AS jp_sales,
    (double)((TRIM((chararray)STRSPLIT(line,',',11).$9) == '' ? '0.0' : TRIM((chararray)STRSPLIT(line,',',11).$9))) AS other_sales,
    (double)((TRIM((chararray)STRSPLIT(line,',',11).$10) == '' ? '0.0' : TRIM((chararray)STRSPLIT(line,',',11).$10))) AS global_sales;


------------------------------------------------- -- 
1) Statistiques générales 
------------------------------------------------- 
total_games = FOREACH (GROUP parsed ALL) GENERATE COUNT(parsed) as total; 
DUMP total_games; genres = DISTINCT (FOREACH parsed GENERATE genre);
 num_genres = FOREACH (GROUP genres ALL) GENERATE COUNT(genres); 
 platforms = DISTINCT (FOREACH parsed GENERATE platform); 
 num_platforms = FOREACH (GROUP platforms ALL) GENERATE COUNT(platforms); 
 DUMP num_genres; DUMP num_platforms;

------------------------------------------------- -- 
2) Top 10 jeux par global_sales 
------------------------------------------------- 
name_platform_sales = FOREACH parsed GENERATE name, platform, year, global_sales; 
ordered = ORDER name_platform_sales BY global_sales DESC; 
top10 = LIMIT ordered 10; 
STORE top10 INTO '/user/videogames/output/pig_top10' USING PigStorage(',');


-------------------------------------------------
-- 3) Statistiques par genre (corrigé)
-------------------------------------------------

-- Filtrer uniquement les genres valides
valid_genres = FILTER parsed BY 
    (genre == 'Action' OR
     genre == 'Adventure' OR
     genre == 'Fighting' OR
     genre == 'Misc' OR
     genre == 'Platform' OR
     genre == 'Puzzle' OR
     genre == 'Racing' OR
     genre == 'Role-Playing' OR
     genre == 'Shooter' OR
     genre == 'Simulation' OR
     genre == 'Sports' OR
     genre == 'Strategy');

grp_genre = GROUP valid_genres BY genre;
genre_stats = FOREACH grp_genre GENERATE
    group AS genre,
    COUNT(valid_genres) AS nb_jeux,
    SUM(valid_genres.global_sales) AS total_ventes,
    (SUM(valid_genres.global_sales) / (double)COUNT(valid_genres)) AS vente_moyenne,
    MAX(valid_genres.global_sales) AS meilleure_vente;

ordered_genre_stats = ORDER genre_stats BY total_ventes DESC;
STORE ordered_genre_stats INTO '/user/videogames/output/pig_genre_stats' USING PigStorage(',');

-------------------------------------------------
-- 4) Analyse régionale (corrigé)
-------------------------------------------------
region_group = GROUP parsed ALL;

region_sum = FOREACH region_group GENERATE
    ROUND((double)SUM(parsed.na_sales))    AS Amerique_Nord,
    ROUND((double)SUM(parsed.eu_sales))    AS Europe,
    ROUND((double)SUM(parsed.other_sales)) AS Autres,
    ROUND((double)SUM(parsed.jp_sales))    AS Japon,
    ROUND((double)SUM(parsed.global_sales)) AS Total_Monde;

-- Mise en forme
region_fmt = FOREACH region_sum GENERATE
    '=== ANALYSE REGIONALE ===' AS Titre,
    CONCAT('Amerique_Nord: ', (chararray)Amerique_Nord, 'M') AS AmNord,
    CONCAT('Europe: ', (chararray)Europe, 'M')               AS Eu,
    CONCAT('Autres: ', (chararray)Autres, 'M')               AS Aut,
    CONCAT('Japon: ', (chararray)Japon, 'M')                 AS Jp,
    CONCAT('Total_Monde: ', (chararray)Total_Monde, 'M')     AS Total;

STORE region_fmt INTO '/user/videogames/output/pig_regional' USING PigStorage('\t');