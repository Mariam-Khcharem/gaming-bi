-- ============================================================
-- explore_steam.sql : exploration de bronze.steam_games (Personne 1)
-- Lecture seule : aucune donnée modifiée
-- ============================================================
-- 1. Volume et doublons
SELECT count(*) AS nb_lignes, count(DISTINCT app_id) AS nb_app_id, count(DISTINCT name) AS nb_noms FROM bronze.steam_games;
-- 2. Valeurs manquantes (vides) par colonne clé
SELECT
  count(*) FILTER (WHERE name IS NULL OR name='') AS name_vide,
  count(*) FILTER (WHERE release_date IS NULL OR release_date='') AS date_vide,
  count(*) FILTER (WHERE genres IS NULL OR genres='') AS genres_vide,
  count(*) FILTER (WHERE tags IS NULL OR tags='') AS tags_vide,
  count(*) FILTER (WHERE publishers IS NULL OR publishers='') AS publisher_vide,
  count(*) FILTER (WHERE metacritic_score IS NULL OR metacritic_score='' OR metacritic_score='NA') AS metacritic_manquant,
  count(*) FILTER (WHERE previous_day_peak_ccu IS NULL OR previous_day_peak_ccu='') AS ccu_vide
FROM bronze.steam_games;
-- 3. Plages de valeurs
SELECT min(total_reviews::int), max(total_reviews::int),
       min(positive_review_rate::numeric), max(positive_review_rate::numeric),
       min(previous_day_peak_ccu::int), max(previous_day_peak_ccu::int),
       min(snapshot_price_usd::numeric), max(snapshot_price_usd::numeric),
       min(release_year::int), max(release_year::int)
FROM bronze.steam_games;
-- 4. Cohérence : positive + negative = total ?
SELECT count(*) AS incoherents FROM bronze.steam_games
WHERE positive_reviews::int + negative_reviews::int <> total_reviews::int;
-- 5. Noms avec caractères abîmés
SELECT name FROM bronze.steam_games WHERE name ~ '[^ -~]' LIMIT 15;
-- 6. Genres distincts
SELECT trim(g) AS genre, count(*) FROM bronze.steam_games, unnest(string_to_array(genres, ',')) AS g GROUP BY 1 ORDER BY 2 DESC;
-- 7. Jeux par année
SELECT release_year, count(*) FROM bronze.steam_games GROUP BY 1 ORDER BY 1;
-- 8. CCU = 0
SELECT count(*) FILTER (WHERE previous_day_peak_ccu::int = 0) AS ccu_zero FROM bronze.steam_games;
-- 9. Plusieurs éditeurs ?
SELECT count(*) FILTER (WHERE publishers LIKE '%,%') AS multi_publishers, count(DISTINCT publishers) FROM bronze.steam_games;
-- 10. Prix : combien de jeux étaient en promo au moment du snapshot ?
SELECT count(*) FILTER (WHERE snapshot_discount_percent <> '0') AS en_promo FROM bronze.steam_games;
-- 11. Jeux avec 0 joueur la veille (suspect pour des jeux à 10 000+ avis)
SELECT name, previous_day_peak_ccu, total_reviews FROM bronze.steam_games WHERE previous_day_peak_ccu = '0';
