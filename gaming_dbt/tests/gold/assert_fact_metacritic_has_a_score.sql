-- ============================================================
-- Règle (gold, Personne 3) : chaque ligne a au moins une note,
-- et l'écart n'existe que si les DEUX notes existent.
-- Renvoie les lignes fautives ; 0 ligne = test réussi.
-- ============================================================
select title_id, platform, metascore, userscore_100, critic_user_gap
from {{ ref('fact_metacritic') }}
where (metascore is null and userscore_100 is null)
   or (critic_user_gap is not null and (metascore is null or userscore_100 is null))
