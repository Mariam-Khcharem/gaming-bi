-- ============================================================
-- Grain (Personne 3) : une seule ligne par jeu, plateforme et date
-- (les doublons doivent avoir été regroupés).
-- Renvoie les clés en double ; 0 ligne = test réussi.
-- ============================================================
select game_name, platform, release_date, count(*) as nb
from {{ ref('metacritic_games_clean') }}
group by game_name, platform, release_date
having count(*) > 1
