-- ============================================================
-- Règle métier (Personne 1) : valeurs dans des plages logiques
--   - taux d'avis positifs entre 0 et 1
--   - prix normal >= prix soldé
--   - année de sortie entre 2013 et 2024 (période du fichier)
-- Renvoie les lignes fautives ; 0 ligne = test réussi.
-- ============================================================
select app_id, game_name, positive_review_rate, snapshot_price_usd, list_price_usd, release_year
from {{ ref('steam_games_clean') }}
where positive_review_rate not between 0 and 1
   or list_price_usd < snapshot_price_usd
   or release_year not between 2013 and 2024
