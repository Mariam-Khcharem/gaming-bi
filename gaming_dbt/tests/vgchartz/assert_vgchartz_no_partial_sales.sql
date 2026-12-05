-- ============================================================
-- Qualité (Personne 4) : plus aucune ligne de ventes partielles
-- ("(US sales)", "(Weekly american sales)"...), sinon un jeu
-- serait compté deux fois.
-- Renvoie les lignes restantes ; 0 ligne = test réussi.
-- ============================================================
select game_name, console, total_sales_m
from {{ ref('vgchartz_sales_clean') }}
where game_name ~* '\((.*sales.*)\)$'
