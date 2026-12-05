-- ============================================================
-- explore_twitch.sql : exploration de bronze.twitch_games
--                      et bronze.twitch_global (Personne 2)
-- Lecture seule : aucune donnée modifiée
-- ============================================================

-- 1. Volume : lignes, jeux distincts, mois couverts
SELECT count(*) AS nb_lignes,
       count(DISTINCT game) AS nb_jeux,
       count(DISTINCT year || '-' || month) AS nb_mois,
       min(year || '-' || month) AS premier_mois,
       max(year || '-' || month) AS dernier_mois
FROM bronze.twitch_games;

-- 2. Combien de jeux par mois ? (on attend 200 = top 200)
SELECT count(*) AS nb_lignes, year, month
FROM bronze.twitch_games
GROUP BY year, month
HAVING count(*) <> 200;

-- 3. Doublons : un même jeu deux fois dans le même mois ?
SELECT game, year, month, count(*) AS nb
FROM bronze.twitch_games
GROUP BY game, year, month
HAVING count(*) > 1;

-- 4. Valeurs manquantes
SELECT
  count(*) FILTER (WHERE game IS NULL OR game = '') AS game_vide,
  count(*) FILTER (WHERE hours_watched IS NULL OR hours_watched = '') AS heures_vides,
  count(*) FILTER (WHERE hours_watched = '0') AS heures_zero
FROM bronze.twitch_games;

-- 5. Plages de valeurs
SELECT min(hours_watched::bigint) AS min_heures, max(hours_watched::bigint) AS max_heures,
       min(rank::int) AS min_rang, max(rank::int) AS max_rang
FROM bronze.twitch_games;

-- 6. Noms avec caractères spéciaux (problème d'encodage ?)
--    Le fichier mélange deux encodages : surtout de l'UTF-8 + un caractère Windows-1252.
--    Résultat : "PokÃ©mon" au lieu de "Pokémon" (mojibake), à réparer dans silver.
SELECT count(DISTINCT game) AS noms_abimes
FROM bronze.twitch_games WHERE game LIKE '%Ã%' OR game LIKE '%â€%';

SELECT DISTINCT game FROM bronze.twitch_games WHERE game ~ '[^ -~]' LIMIT 15;

-- 6b. La ligne sans nom de jeu
SELECT rank, year, month, hours_watched FROM bronze.twitch_games WHERE game IS NULL OR game = '';

-- 7. Les jeux restés le plus longtemps dans le top 200
--    (attention : certaines lignes ne sont pas des jeux, ex. "Talk Shows & Podcasts")
SELECT game, count(*) AS nb_mois_top200
FROM bronze.twitch_games
GROUP BY game
ORDER BY nb_mois_top200 DESC
LIMIT 15;

-- 8. Twitch global : mois couverts
SELECT count(*) AS nb_mois, min(year || '-' || lpad(month, 2, '0')) AS premier,
       max(year || '-' || lpad(month, 2, '0')) AS dernier
FROM bronze.twitch_global;

-- 9. Cohérence : la somme des heures du top 200 ne doit pas dépasser le total global
SELECT year, month, heures_top200, heures_global
FROM (
  SELECT g.year, g.month, sum(g.hours_watched::bigint) AS heures_top200,
         max(t.hours_watched::bigint) AS heures_global
  FROM bronze.twitch_games g
  JOIN bronze.twitch_global t
    ON t.year = g.year AND lpad(t.month, 2, '0') = g.month
  GROUP BY g.year, g.month
) x
WHERE heures_top200 > heures_global;

-- 10. Aperçu de la jointure avec Steam (noms identiques, sans nettoyage)
SELECT count(DISTINCT s.app_id) AS jeux_steam_trouves_sur_twitch
FROM bronze.steam_games s
JOIN bronze.twitch_games t ON lower(trim(s.name)) = lower(trim(t.game));
