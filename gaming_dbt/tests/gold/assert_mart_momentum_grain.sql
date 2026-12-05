-- ============================================================
-- Grain (gold) : une seule ligne par genre et par année dans le mart
-- Renvoie les doublons ; 0 ligne = test réussi.
-- ============================================================
select genre_name, annee, count(*) as nb
from {{ ref('mart_genre_momentum') }}
group by genre_name, annee
having count(*) > 1
