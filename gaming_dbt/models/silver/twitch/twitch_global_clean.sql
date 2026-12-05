-- ============================================================
-- twitch_global_clean (Personne 2) : totaux mensuels de tout Twitch
-- Source  : bronze.twitch_global (105 lignes, tout en texte)
-- Grain   : une ligne par mois
-- Piège signalé (voir docs\exploration_twitch.txt) :
--   en avril et août 2016, les heures du top 200 dépassent le total
--   de la plateforme -> donnée globale fausse. On garde le mois mais
--   on le marque, pour ne pas calculer de part d'audience dessus.
-- ============================================================

with source as (

    select * from {{ source('bronze_twitch', 'twitch_global') }}

),

typed as (

    select
        make_date(year::int, month::int, 1)     as month_date,
        hours_watched::bigint                   as platform_hours_watched,
        avg_viewers::int                        as platform_avg_viewers,
        peak_viewers::int                       as platform_peak_viewers,
        streams::bigint                         as platform_streams,
        games_streamed::int                     as games_streamed
    from source

),

-- Total des heures du top 200 pour chaque mois
top200 as (

    select month_date, sum(hours_watched) as top200_hours_watched
    from {{ ref('twitch_games_clean') }}
    group by month_date

)

select
    t.*,
    p.top200_hours_watched,
    (p.top200_hours_watched > t.platform_hours_watched) as mois_incoherent
from typed t
left join top200 p on p.month_date = t.month_date
