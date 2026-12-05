-- ============================================================
-- Règle métier (Personne 4) :
--   - aucune vente négative
--   - NA + JP + PAL + Autres = Total (tolérance 0,02 million, arrondis)
--   - note critique entre 0 et 100 une fois convertie
-- Renvoie les lignes fautives ; 0 ligne = test réussi.
-- ============================================================
select game_name, console, total_sales_m, na_sales_m, jp_sales_m, pal_sales_m, other_sales_m, critic_score_100
from {{ ref('vgchartz_sales_clean') }}
where total_sales_m < 0
   or (has_sales and abs(total_sales_m
                         - coalesce(na_sales_m, 0)
                         - coalesce(jp_sales_m, 0)
                         - coalesce(pal_sales_m, 0)
                         - coalesce(other_sales_m, 0)) > 0.02)
   or critic_score_100 not between 0 and 100
