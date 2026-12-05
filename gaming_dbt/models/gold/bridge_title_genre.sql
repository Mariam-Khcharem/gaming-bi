-- ============================================================
-- bridge_title_genre : table de liaison titre <-> genre
-- Grain : un couple (titre, genre)
-- Pourquoi une table de liaison ? Un jeu Steam peut avoir plusieurs
-- genres ("Action,Indie,RPG") : relation plusieurs-à-plusieurs.
-- Règle (choisie dans dim_title, colonne genre_source) :
--   - titre Steam    -> tous ses genres Steam
--   - sinon VGChartz -> son genre traduit (le plus fréquent)
--   - sinon          -> genre 0 "Non classé"
-- ============================================================

with titles as (
    select title_id, title_key, genre_source
    from {{ ref('dim_title') }}
),

-- 1. Genres Steam : on découpe la liste "Action,Indie,RPG"
steam_genres as (
    select distinct s.title_key, trim(g) as genre_name
    from {{ ref('steam_games_clean') }} s,
         unnest(string_to_array(s.genres, ',')) as g
    where s.title_key is not null
),

-- 2. Genre VGChartz : le genre traduit le plus fréquent du titre
vgchartz_genre as (
    select title_key, mode() within group (order by steam_genre) as genre_name
    from {{ ref('vgchartz_sales_clean') }}
    where title_key is not null and steam_genre is not null
    group by title_key
),

-- 3. On applique la règle selon genre_source
title_genres as (
    select t.title_id, sg.genre_name
    from titles t join steam_genres sg on sg.title_key = t.title_key
    where t.genre_source = 'steam'

    union all

    select t.title_id, vg.genre_name
    from titles t join vgchartz_genre vg on vg.title_key = t.title_key
    where t.genre_source = 'vgchartz'

    union all

    select t.title_id, 'Non classé'
    from titles t
    where t.genre_source = 'aucun'
)

select tg.title_id, g.genre_id
from title_genres tg
join {{ ref('dim_genre') }} g on g.genre_name = tg.genre_name
