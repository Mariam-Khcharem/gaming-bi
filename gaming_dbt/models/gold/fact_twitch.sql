-- ============================================================
-- fact_twitch (étoile 2, Personne 2) : attention Twitch par titre et par mois
-- Grain : une ligne par titre et par mois (présence dans le top 200)
-- Mesure clé : part d'attention = heures du jeu / heures de tout Twitch
--   -> NULL pour les 2 mois incohérents de 2016 (total global faux)
-- Rappel : un mois absent = hors du top 200, jamais zéro.
-- ============================================================

with twitch as (
    select * from {{ ref('twitch_games_clean') }}
),

platform as (
    select * from {{ ref('twitch_global_clean') }}
),

titles as (
    select title_id, title_key from {{ ref('dim_title') }}
),

-- Plusieurs noms Twitch peuvent donner la même clé de titre
-- ("Pokémon Emerald" / "Pokemon Emerald") : on regroupe par titre et mois
by_title as (
    select
        t.title_id,
        tw.month_date,
        min(tw.best_rank)            as best_rank,
        sum(tw.hours_watched)        as hours_watched,
        sum(tw.hours_streamed)       as hours_streamed,
        max(tw.peak_viewers)         as peak_viewers,
        sum(tw.avg_viewers)          as avg_viewers,
        sum(tw.streamers)            as streamers
    from twitch tw
    join titles t on t.title_key = tw.title_key
    group by t.title_id, tw.month_date
)

select
    b.title_id,
    to_char(b.month_date, 'YYYYMMDD')::int              as month_date_id,
    b.best_rank,
    b.hours_watched,
    b.hours_streamed,
    b.peak_viewers,
    b.avg_viewers,
    b.streamers,
    p.platform_hours_watched,
    case when not p.mois_incoherent
         then round(b.hours_watched::numeric / p.platform_hours_watched, 6)
    end                                                 as attention_share
from by_title b
join platform p on p.month_date = b.month_date
