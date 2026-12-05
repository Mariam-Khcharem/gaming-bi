-- ============================================================
-- Grain et cohérence (gold, Personne 2) :
--   - une seule ligne par titre et par mois
--   - part d'attention entre 0 et 1
-- Renvoie les lignes fautives ; 0 ligne = test réussi.
-- ============================================================
select title_id, month_date_id, count(*) as nb, max(attention_share) as part_max
from {{ ref('fact_twitch') }}
group by title_id, month_date_id
having count(*) > 1
    or max(attention_share) not between 0 and 1
