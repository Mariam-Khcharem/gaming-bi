-- ============================================================
-- Réconciliation (gold, Personne 4) : le total des ventes en gold
-- doit être égal au total des ventes en silver (aucune ligne perdue
-- ni dupliquée par les jointures). Tolérance : 0,01 million.
-- Renvoie une ligne si les totaux diffèrent ; 0 ligne = test réussi.
-- ============================================================
with gold_total as (
    select sum(total_sales_m) as total from {{ ref('fact_sales') }}
),
silver_total as (
    select sum(total_sales_m) as total from {{ ref('vgchartz_sales_clean') }} where has_sales
)
select g.total as total_gold, s.total as total_silver
from gold_total g, silver_total s
where abs(g.total - s.total) > 0.01
