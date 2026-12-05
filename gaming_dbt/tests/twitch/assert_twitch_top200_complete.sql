-- ============================================================
-- Règle métier (Personne 2) : chaque mois du fichier brut contient
-- exactement 200 jeux (le top 200 est complet).
-- Renvoie les mois incomplets ; 0 ligne = test réussi.
-- ============================================================
select year, month, count(*) as nb_jeux
from {{ source('bronze_twitch', 'twitch_games') }}
group by year, month
having count(*) <> 200
