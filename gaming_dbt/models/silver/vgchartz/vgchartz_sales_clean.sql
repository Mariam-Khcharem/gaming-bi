-- ============================================================
-- vgchartz_sales_clean (Personne 4) : ventes de jeux par console
-- Source  : bronze.vgchartz_sales (64 016 lignes, tout en texte)
-- Grain   : une ligne par titre et par console
-- Pièges corrigés (voir docs\exploration_vgchartz.txt) :
--   1. 187 lignes de ventes PARTIELLES "(US sales)", "(Weekly...)" -> supprimées
--   2. même titre + console plusieurs fois -> on garde la version la plus complète
--   3. note critique sur 10 -> ramenée sur 100 (comme Metacritic)
--   4. genres différents de Steam -> colonne steam_genre (correspondance)
--   5. 70 % de lignes sans ventes -> colonne has_sales pour les filtrer
-- Rappel : les ventes s'arrêtent vers 2018 (données historiques).
-- ============================================================

with source as (

    select * from {{ source('bronze_vgchartz', 'vgchartz_sales') }}

),

-- 1. Supprimer les lignes de ventes partielles (ce ne sont pas des jeux)
games_only as (

    select *
    from source
    where title !~* '\((.*sales.*)\)$'

),

typed as (

    select
        trim(title)                                     as game_name,
        {{ title_key('title') }}                        as title_key,
        trim(console)                                   as console,
        trim(genre)                                     as vgchartz_genre,
        nullif(trim(publisher), 'Unknown')              as publisher,
        nullif(trim(developer), '')                     as developer,
        nullif(release_date, '')::date                  as release_date,
        extract(year from nullif(release_date, '')::date)::int as release_year,
        nullif(critic_score, '')::numeric(3, 1)         as critic_score,
        nullif(total_sales, '')::numeric(6, 2)          as total_sales_m,
        nullif(na_sales, '')::numeric(6, 2)             as na_sales_m,
        nullif(jp_sales, '')::numeric(6, 2)             as jp_sales_m,
        nullif(pal_sales, '')::numeric(6, 2)            as pal_sales_m,
        nullif(other_sales, '')::numeric(6, 2)          as other_sales_m
    from games_only

),

-- 2. Doublons titre + console : on garde la ligne la plus complète
--    (celle avec des ventes, puis avec une note, puis la plus ancienne)
deduplicated as (

    select distinct on (game_name, console) *
    from typed
    order by game_name, console,
             total_sales_m desc nulls last,
             critic_score desc nulls last,
             release_date asc nulls last

)

select
    *,
    (total_sales_m is not null)                         as has_sales,
    -- 3. note critique sur 100
    critic_score * 10                                   as critic_score_100,
    -- 4. correspondance avec les genres Steam
    case vgchartz_genre
        when 'Action'           then 'Action'
        when 'Shooter'          then 'Action'
        when 'Platform'         then 'Action'
        when 'Fighting'         then 'Action'
        when 'Action-Adventure' then 'Adventure'
        when 'Adventure'        then 'Adventure'
        when 'Visual Novel'     then 'Adventure'
        when 'Role-Playing'     then 'RPG'
        when 'Strategy'         then 'Strategy'
        when 'Simulation'       then 'Simulation'
        when 'Sandbox'          then 'Simulation'
        when 'Racing'           then 'Racing'
        when 'Sports'           then 'Sports'
        when 'MMO'              then 'Massively Multiplayer'
        when 'Puzzle'           then 'Casual'
        when 'Party'            then 'Casual'
        when 'Music'            then 'Casual'
        when 'Board Game'       then 'Casual'
        when 'Education'        then 'Casual'
        else null               -- 'Misc' : pas d'équivalent
    end                                                 as steam_genre
from deduplicated
