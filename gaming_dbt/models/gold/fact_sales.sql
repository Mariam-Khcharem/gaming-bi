-- ============================================================
-- fact_sales (étoile 4, Personne 4) : ventes historiques par titre et console
-- Grain : une ligne par titre et par console (lignes AVEC ventes seulement)
-- Ventes en millions d'exemplaires, jusqu'à 2018 environ.
-- Particularité : VGChartz a son propre genre sur chaque ligne, donc
-- cette étoile porte directement genre_id (sans passer par la liaison).
-- ============================================================

with sales as (
    select * from {{ ref('vgchartz_sales_clean') }}
    where has_sales
),

titles as (
    select title_id, title_key from {{ ref('dim_title') }}
),

genres as (
    select genre_id, genre_name from {{ ref('dim_genre') }}
)

select
    t.title_id,
    to_char(s.release_date, 'YYYYMMDD')::int    as release_date_id,   -- NULL si date inconnue
    coalesce(g.genre_id, 0)                     as genre_id,          -- 0 = Non classé ('Misc')
    s.console,                                  -- attribut propre à VGChartz
    s.publisher,
    s.total_sales_m,
    s.na_sales_m,
    s.jp_sales_m,
    s.pal_sales_m,
    s.other_sales_m,
    s.critic_score_100
from sales s
join titles t on t.title_key = s.title_key
left join genres g on g.genre_name = s.steam_genre
