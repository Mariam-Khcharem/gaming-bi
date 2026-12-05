-- ============================================================
-- Grain (Personne 4) : une seule ligne par titre et par console
-- Renvoie les couples en double ; 0 ligne = test réussi.
-- ============================================================
select game_name, console, count(*) as nb
from {{ ref('vgchartz_sales_clean') }}
group by game_name, console
having count(*) > 1
