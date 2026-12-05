-- ============================================================
-- mart_success_profile : à quoi ressemble chaque groupe de succès ?
-- Grain : un groupe de succès (Enduring hit, Launch-heavy hit, ...)
-- Vérification indépendante avec Twitch : un "Enduring hit" doit rester
-- plus longtemps dans le top 200 Twitch qu'un "Launch-heavy hit".
-- ============================================================

with twitch_months as (
    -- nombre de mois passés dans le top 200 Twitch, par titre
    select title_id, count(*) as months_in_top200
    from {{ ref('fact_twitch') }}
    group by title_id
),

steam as (
    select f.*, tm.months_in_top200
    from {{ ref('fact_steam') }} f
    left join twitch_months tm using (title_id)
)

select
    success_group,
    count(*)                                                            as games,
    round(avg(quality_positive_rate), 3)                                as avg_positive_rate,
    percentile_cont(0.5) within group (order by list_price_usd)         as median_list_price,
    percentile_cont(0.5) within group (order by dlc_count)              as median_dlc,
    round(avg(is_multiplayer::int), 3)                                  as share_multiplayer,
    round(avg(is_coop::int), 3)                                         as share_coop,
    count(months_in_top200)                                             as games_seen_on_twitch,
    percentile_cont(0.5) within group (order by months_in_top200)       as median_months_top200_twitch
from steam
group by success_group
