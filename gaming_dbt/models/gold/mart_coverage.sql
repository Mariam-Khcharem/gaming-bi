-- ============================================================
-- mart_coverage : jusqu'où peut-on faire confiance aux croisements ?
-- Grain : une source
-- Pour chaque source :
--   - nombre de titres, et combien sont aussi dans Steam (même title_key)
--   - part de la mesure principale qui a un genre connu
-- C'est la page "couverture" : elle montre honnêtement les limites.
-- ============================================================

with titles as (
    select * from {{ ref('dim_title') }}
),

twitch_genre as (
    -- part des heures Twitch dont le titre a un genre (hors "Non classé")
    select sum(f.hours_watched) filter (where t.genre_source <> 'aucun')::numeric
           / sum(f.hours_watched)                                   as share_with_genre
    from {{ ref('fact_twitch') }} f join titles t using (title_id)
),

metacritic_genre as (
    select count(*) filter (where t.genre_source <> 'aucun')::numeric
           / count(*)                                               as share_with_genre
    from {{ ref('fact_metacritic') }} f join titles t using (title_id)
),

sales_genre as (
    select sum(total_sales_m) filter (where genre_id <> 0)
           / sum(total_sales_m)                                     as share_with_genre
    from {{ ref('fact_sales') }}
)

select 'Steam' as source, 'jeux' as unite,
       count(*) filter (where in_steam)                                    as titles,
       count(*) filter (where in_steam)                                    as titles_also_on_steam,
       1.0                                                                 as share_with_genre,
       'Référence : 1 111 jeux à succès (10 001+ avis)'                    as note
from titles
union all
select 'Twitch', 'heures regardées',
       count(*) filter (where in_twitch),
       count(*) filter (where in_twitch and in_steam),
       round((select share_with_genre from twitch_genre), 3),
       'Le reste = surtout "Just Chatting" (pas un jeu)'
from titles
union all
select 'Metacritic', 'lignes notées',
       count(*) filter (where in_metacritic),
       count(*) filter (where in_metacritic and in_steam),
       round((select share_with_genre from metacritic_genre), 3),
       'Toutes plateformes ; genre via Steam ou VGChartz'
from titles
union all
select 'VGChartz', 'ventes (millions)',
       count(*) filter (where in_vgchartz),
       count(*) filter (where in_vgchartz and in_steam),
       round((select share_with_genre from sales_genre), 3),
       'Ventes jusqu''à 2018 ; genre propre à VGChartz'
from titles
