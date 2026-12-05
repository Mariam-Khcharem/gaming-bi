-- ============================================================
-- Intégrité (gold) : chaque titre de dim_title a au moins un genre
-- dans la table de liaison (au pire 0 = Non classé).
-- Un titre sans genre disparaîtrait des analyses par genre.
-- Renvoie les titres orphelins ; 0 ligne = test réussi.
-- ============================================================
select t.title_id, t.title_name
from {{ ref('dim_title') }} t
left join {{ ref('bridge_title_genre') }} b on b.title_id = t.title_id
where b.title_id is null
