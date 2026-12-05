-- ============================================================
-- mart_feature_trend : le momentum ne passe pas que par le genre
-- Grain : une année de sortie (jeux Steam à succès)
-- Comment évoluent les CARACTÉRISTIQUES des succès Steam d'une année à l'autre ?
--   - part de jeux multijoueur / coopératifs
--   - prix normal médian, nombre médian de DLC
-- LAG() donne la variation par rapport à l'année précédente.
-- ============================================================

with by_year as (
    select
        release_year                                                    as annee,
        count(*)                                                        as steam_hits,
        round(avg(is_multiplayer::int), 3)                              as share_multiplayer,
        round(avg(is_coop::int), 3)                                     as share_coop,
        percentile_cont(0.5) within group (order by list_price_usd)     as median_list_price,
        percentile_cont(0.5) within group (order by dlc_count)          as median_dlc
    from {{ ref('fact_steam') }}
    group by release_year
)

select
    *,
    share_coop - lag(share_coop) over (order by annee)                  as share_coop_change,
    median_list_price - lag(median_list_price) over (order by annee)    as median_price_change
from by_year
