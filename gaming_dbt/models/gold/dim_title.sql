-- ============================================================
-- dim_title : dimension titre, partagée par les 4 étoiles
-- Grain : un titre (une clé title_key), toutes sources confondues
-- Chaque titre reçoit :
--   - un nom d'affichage (Steam en priorité, sinon Twitch, VGChartz, Metacritic)
--   - des indicateurs de présence dans chaque source (page "couverture")
--   - l'origine de son genre : Steam en priorité, sinon VGChartz, sinon aucun
-- Le lien titre -> genre(s) est dans bridge_title_genre.
-- ============================================================

with steam as (
    select title_key, min(game_name) as name, min(app_id) as app_id,
           min(split_part(publishers, ',', 1)) as publisher
    from {{ ref('steam_games_clean') }}
    where title_key is not null
    group by title_key
),

twitch as (
    select title_key, min(game_name) as name
    from {{ ref('twitch_games_clean') }}
    where title_key is not null
    group by title_key
),

metacritic as (
    select title_key, min(game_name) as name
    from {{ ref('metacritic_games_clean') }}
    where title_key is not null
    group by title_key
),

vgchartz as (
    select title_key, min(game_name) as name,
           mode() within group (order by publisher) as publisher,
           bool_or(steam_genre is not null)        as has_genre
    from {{ ref('vgchartz_sales_clean') }}
    where title_key is not null
    group by title_key
),

-- Toutes les clés de titre des 4 sources, sans doublon
all_titles as (
    select title_key from steam
    union select title_key from twitch
    union select title_key from metacritic
    union select title_key from vgchartz
)

select
    row_number() over (order by a.title_key)::int               as title_id,
    a.title_key,
    coalesce(s.name, t.name, v.name, m.name)                    as title_name,
    s.app_id                                                    as steam_app_id,
    coalesce(s.publisher, v.publisher)                          as publisher,

    -- présence dans chaque source
    (s.title_key is not null)                                   as in_steam,
    (t.title_key is not null)                                   as in_twitch,
    (m.title_key is not null)                                   as in_metacritic,
    (v.title_key is not null)                                   as in_vgchartz,

    -- d'où vient le genre du titre
    case
        when s.title_key is not null then 'steam'
        when v.has_genre             then 'vgchartz'
        else 'aucun'
    end                                                         as genre_source

from all_titles a
left join steam      s on s.title_key = a.title_key
left join twitch     t on t.title_key = a.title_key
left join metacritic m on m.title_key = a.title_key
left join vgchartz   v on v.title_key = a.title_key
