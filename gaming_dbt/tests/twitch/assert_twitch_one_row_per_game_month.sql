-- ============================================================
-- Grain (Personne 2) : une seule ligne par jeu et par mois
-- (les doublons doivent avoir été regroupés).
-- Renvoie les couples en double ; 0 ligne = test réussi.
-- ============================================================
select game_name, month_date, count(*) as nb
from {{ ref('twitch_games_clean') }}
group by game_name, month_date
having count(*) > 1
