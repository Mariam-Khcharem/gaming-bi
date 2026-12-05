-- ============================================================
-- explore_metacritic.sql : exploration de bronze.metacritic_games (Personne 3)
-- Lecture seule : aucune donnée modifiée
-- ============================================================

-- 1. Volume : lignes, jeux distincts, plateformes
SELECT count(*) AS nb_lignes,
       count(DISTINCT name) AS nb_jeux,
       count(DISTINCT platform) AS nb_plateformes
FROM bronze.metacritic_games;

-- 2. Doublons exacts (lignes 100 % identiques)
SELECT count(*) - count(DISTINCT (name, platform, release_date, summary, metascore, userscore)) AS doublons_exacts
FROM bronze.metacritic_games;

-- 3. Doublons de clé : même jeu + même plateforme plusieurs fois
SELECT count(*) AS cles_en_double
FROM (SELECT name, platform FROM bronze.metacritic_games
      GROUP BY name, platform HAVING count(*) > 1) x;

-- 4. Valeurs manquantes et "tbd"
SELECT
  count(*) FILTER (WHERE name IS NULL OR name = '') AS nom_vide,
  count(*) FILTER (WHERE metascore IS NULL OR metascore = '') AS metascore_vide,
  count(*) FILTER (WHERE metascore = 'tbd') AS metascore_tbd,
  count(*) FILTER (WHERE userscore IS NULL OR userscore = '') AS userscore_vide,
  count(*) FILTER (WHERE userscore = 'tbd') AS userscore_tbd,
  count(*) FILTER (WHERE summary IS NULL OR summary = '') AS resume_vide
FROM bronze.metacritic_games;

-- 4b. Lignes réellement utilisables (note présente, pas "tbd")
SELECT count(*) FILTER (WHERE metascore <> 'tbd') AS metascore_ok,
       count(*) FILTER (WHERE userscore <> 'tbd') AS userscore_ok,
       count(*) FILTER (WHERE metascore <> 'tbd' AND userscore <> 'tbd') AS les_deux_notes
FROM bronze.metacritic_games;

-- 4c. Exemple de clé en double : même nom + plateforme, mais dates différentes
SELECT name, platform, release_date, metascore, userscore
FROM bronze.metacritic_games
WHERE (name, platform) IN (SELECT name, platform FROM bronze.metacritic_games
                           GROUP BY name, platform
                           HAVING count(DISTINCT release_date) > 1
                           ORDER BY name LIMIT 3)
ORDER BY name, platform;

-- 5. Échelles des notes : metascore sur 100, userscore sur 10 ?
SELECT min(metascore::numeric) AS meta_min, max(metascore::numeric) AS meta_max,
       min(userscore::numeric) AS user_min, max(userscore::numeric) AS user_max
FROM bronze.metacritic_games
WHERE metascore ~ '^[0-9.]+$' AND userscore ~ '^[0-9.]+$';

-- 6. Format des dates (exemples)
SELECT release_date FROM bronze.metacritic_games LIMIT 5;

-- 7. Dates qui ne suivent pas le format "Mois JJ, AAAA"
SELECT count(*) AS dates_bizarres
FROM bronze.metacritic_games
WHERE release_date !~ '^[A-Za-z]+ [0-9]{1,2}, [0-9]{4}$';

-- 8. Années couvertes
SELECT min(right(release_date, 4)) AS premiere_annee, max(right(release_date, 4)) AS derniere_annee
FROM bronze.metacritic_games
WHERE release_date ~ '[0-9]{4}$';

-- 9. Plateformes les plus présentes
SELECT platform, count(*) AS nb FROM bronze.metacritic_games
GROUP BY platform ORDER BY nb DESC LIMIT 10;

-- 10. Aperçu de la jointure avec Steam (noms identiques, sans nettoyage)
SELECT count(DISTINCT s.app_id) AS jeux_steam_trouves_sur_metacritic
FROM bronze.steam_games s
JOIN bronze.metacritic_games m ON lower(trim(s.name)) = lower(trim(m.name));
