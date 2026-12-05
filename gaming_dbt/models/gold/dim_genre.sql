-- ============================================================
-- dim_genre : dimension genre, colonne vertébrale du modèle
-- Grain : un genre
-- Les 10 genres Steam servent de référence commune.
-- Les genres VGChartz ont déjà été traduits vers ces 10 genres
-- en silver (colonne steam_genre).
-- genre_id = 0 : "Non classé" (titre sans genre connu, ex. "Just Chatting")
-- ============================================================

with steam_genres as (

    select distinct trim(g) as genre_name
    from {{ ref('steam_games_clean') }},
         unnest(string_to_array(genres, ',')) as g

),

numbered as (

    select
        row_number() over (order by genre_name)::int as genre_id,
        genre_name
    from steam_genres

)

select genre_id, genre_name from numbered
union all
select 0, 'Non classé'
