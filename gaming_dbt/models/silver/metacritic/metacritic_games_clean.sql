-- ============================================================
-- metacritic_games_clean (Personne 3) : notes Metacritic nettoyées
-- Source  : bronze.metacritic_games (142 417 lignes, tout en texte)
-- Grain   : une ligne par jeu, plateforme et date de sortie
-- Pièges corrigés (voir docs\exploration_metacritic.txt) :
--   1. "tbd" à la place des notes        -> NULL
--   2. deux échelles (sur 100 / sur 10)  -> userscore aussi ramené sur 100
--   3. doublons (même jeu, plateforme, date) -> regroupés en une ligne
--   4. dates en texte "February 10, 2022" -> vraies dates
-- Le résumé (summary) n'est pas gardé : il ne sert à aucun KPI.
-- ============================================================

with source as (

    select * from {{ source('bronze_metacritic', 'metacritic_games') }}

),

typed as (

    select
        trim(name)                                          as game_name,
        trim(platform)                                      as platform,
        to_date(release_date, 'FMMonth DD, YYYY')           as release_date,
        nullif(metascore, 'tbd')::int                       as metascore,
        nullif(userscore, 'tbd')::numeric(3, 1)             as userscore
    from source

),

-- Doublons : même jeu + plateforme + date, parfois une version
-- avec notes et une sans. On garde une ligne et la moyenne des notes
-- existantes (avg ignore les NULL).
grouped as (

    select
        game_name,
        {{ title_key('game_name') }}                        as title_key,
        platform,
        release_date,
        extract(year from release_date)::int                as release_year,
        round(avg(metascore), 1)                            as metascore,
        round(avg(userscore), 1)                            as userscore,
        round(avg(userscore) * 10, 1)                       as userscore_100,
        count(*)                                            as nb_lignes_regroupees
    from typed
    group by game_name, platform, release_date

)

select
    *,
    -- écart critique - joueurs, sur la même échelle (sur 100)
    -- positif = les critiques aiment plus que les joueurs
    case when metascore is not null and userscore_100 is not null
         then metascore - userscore_100 end                 as critic_user_gap
from grouped
