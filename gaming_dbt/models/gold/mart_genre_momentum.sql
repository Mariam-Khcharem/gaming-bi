-- ============================================================
-- mart_genre_momentum : où va l'attention, genre par genre, année par année
-- Grain : un genre x une année
-- Deux signaux complémentaires :
--   1. Steam  : part du genre parmi les jeux à succès sortis cette année-là
--   2. Twitch : part moyenne des heures Twitch captées par le genre cette année-là
-- LAG() compare chaque année à l'année précédente (momentum = variation).
-- Attention : un jeu Steam avec 3 genres compte dans les 3 (les parts se chevauchent).
-- ============================================================

with steam_by_year as (
    -- nombre de jeux Steam à succès sortis par genre et par année
    select
        g.genre_name,
        f.release_year                                  as annee,
        count(*)                                        as steam_hits
    from {{ ref('fact_steam') }} f
    join {{ ref('bridge_title_genre') }} b using (title_id)
    join {{ ref('dim_genre') }} g using (genre_id)
    group by g.genre_name, f.release_year
),

steam_totals as (
    select release_year as annee, count(*) as total_hits
    from {{ ref('fact_steam') }}
    group by release_year
),

twitch_by_month as (
    -- part d'attention de chaque genre, mois par mois (mois incohérents exclus)
    select
        g.genre_name,
        d.annee,
        d.mois,
        sum(f.attention_share)                          as genre_share
    from {{ ref('fact_twitch') }} f
    join {{ ref('bridge_title_genre') }} b using (title_id)
    join {{ ref('dim_genre') }} g using (genre_id)
    join {{ ref('dim_date') }} d on d.date_id = f.month_date_id
    where f.attention_share is not null
    group by g.genre_name, d.annee, d.mois
),

twitch_by_year as (
    select genre_name, annee, avg(genre_share) as twitch_attention_share
    from twitch_by_month
    group by genre_name, annee
),

combined as (
    select
        coalesce(s.genre_name, t.genre_name)            as genre_name,
        coalesce(s.annee, t.annee)                      as annee,
        coalesce(s.steam_hits, 0)                       as steam_hits,
        round(coalesce(s.steam_hits, 0)::numeric / st.total_hits, 4)
                                                        as steam_share,
        round(t.twitch_attention_share, 4)              as twitch_attention_share
    from steam_by_year s
    full outer join twitch_by_year t
        on t.genre_name = s.genre_name and t.annee = s.annee
    left join steam_totals st
        on st.annee = coalesce(s.annee, t.annee)
)

select
    *,
    -- momentum : variation par rapport à l'année précédente (en points de part)
    steam_share - lag(steam_share) over (partition by genre_name order by annee)
                                                        as steam_share_change,
    twitch_attention_share
        - lag(twitch_attention_share) over (partition by genre_name order by annee)
                                                        as twitch_share_change
from combined
