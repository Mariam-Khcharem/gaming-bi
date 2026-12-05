-- ============================================================
-- explore_vgchartz.sql : exploration de bronze.vgchartz_sales (Personne 4)
-- Lecture seule : aucune donnée modifiée
-- ============================================================

-- 1. Volume : lignes, titres, consoles, genres, éditeurs
SELECT count(*) AS nb_lignes,
       count(DISTINCT title) AS nb_titres,
       count(DISTINCT console) AS nb_consoles,
       count(DISTINCT genre) AS nb_genres,
       count(DISTINCT publisher) AS nb_editeurs
FROM bronze.vgchartz_sales;

-- 2. Doublons : même titre + même console plusieurs fois
SELECT count(*) AS cles_en_double
FROM (SELECT title, console FROM bronze.vgchartz_sales
      GROUP BY title, console HAVING count(*) > 1) x;

-- 3. Valeurs manquantes (vides)
SELECT
  count(*) FILTER (WHERE title = '' OR title IS NULL) AS titre_vide,
  count(*) FILTER (WHERE total_sales = '' OR total_sales IS NULL) AS ventes_vides,
  count(*) FILTER (WHERE critic_score = '' OR critic_score IS NULL) AS note_vide,
  count(*) FILTER (WHERE release_date = '' OR release_date IS NULL) AS date_vide,
  count(*) FILTER (WHERE developer = '' OR developer IS NULL) AS dev_vide
FROM bronze.vgchartz_sales;

-- 4. Lignes avec des ventes (les seules utiles pour les KPI de ventes)
SELECT count(*) AS lignes_avec_ventes,
       round(100.0 * count(*) / (SELECT count(*) FROM bronze.vgchartz_sales), 1) AS pourcentage
FROM bronze.vgchartz_sales WHERE total_sales <> '';

-- 5. Plages de valeurs : ventes (en millions) et note critique (sur 10)
SELECT min(total_sales::numeric) AS ventes_min, max(total_sales::numeric) AS ventes_max,
       min(nullif(critic_score, '')::numeric) AS note_min, max(nullif(critic_score, '')::numeric) AS note_max
FROM bronze.vgchartz_sales WHERE total_sales <> '';

-- 6. Cohérence : NA + JP + PAL + Autres = Total ? (écart > 0,02 million)
SELECT count(*) AS lignes_incoherentes
FROM bronze.vgchartz_sales
WHERE total_sales <> ''
  AND abs(total_sales::numeric
          - coalesce(nullif(na_sales, '')::numeric, 0)
          - coalesce(nullif(jp_sales, '')::numeric, 0)
          - coalesce(nullif(pal_sales, '')::numeric, 0)
          - coalesce(nullif(other_sales, '')::numeric, 0)) > 0.02;

-- 7. Les ventes s'arrêtent-elles vers 2018 ? (lignes avec ventes par année)
SELECT left(release_date, 4) AS annee, count(*) AS lignes_avec_ventes
FROM bronze.vgchartz_sales
WHERE total_sales <> '' AND release_date <> ''
GROUP BY 1 ORDER BY 1 DESC LIMIT 12;

-- 8. Genres
SELECT genre, count(*) AS nb FROM bronze.vgchartz_sales GROUP BY genre ORDER BY nb DESC;

-- 9. Consoles (top 10) : y a-t-il du PC ?
SELECT console, count(*) AS nb FROM bronze.vgchartz_sales GROUP BY console ORDER BY nb DESC LIMIT 10;

-- 10. Lignes de ventes PARTIELLES : "(US sales)", "(Weekly american sales)"...
--     Ce ne sont pas des jeux : risque de compter deux fois le même jeu
SELECT count(*) AS lignes_ventes_partielles
FROM bronze.vgchartz_sales WHERE title ~* '\((.*sales.*)\)$';
SELECT title, console, total_sales
FROM bronze.vgchartz_sales WHERE title ~* '\((.*sales.*)\)$' LIMIT 10;

-- 10b. Ventes à 0 (moins de 5 000 exemplaires, arrondi à 0,00 million ?)
SELECT count(*) AS ventes_zero FROM bronze.vgchartz_sales
WHERE total_sales <> '' AND total_sales::numeric = 0;

-- 10c. Le PC : beaucoup de lignes, peu de ventes
SELECT count(*) AS lignes_pc, count(*) FILTER (WHERE total_sales <> '') AS pc_avec_ventes
FROM bronze.vgchartz_sales WHERE console = 'PC';

-- 11. Aperçu de la jointure avec Steam (noms identiques, sans nettoyage)
SELECT count(DISTINCT s.app_id) AS jeux_steam_trouves_sur_vgchartz,
       count(DISTINCT s.app_id) FILTER (WHERE v.total_sales <> '') AS dont_avec_ventes
FROM bronze.steam_games s
JOIN bronze.vgchartz_sales v ON lower(trim(s.name)) = lower(trim(v.title));
