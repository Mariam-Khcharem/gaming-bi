-- ============================================================
-- fact_metacritic (étoile 3, Personne 3) : avis des critiques et des joueurs
-- Grain : une ligne par titre, plateforme et date de sortie
-- On garde seulement les lignes qui ont AU MOINS une note :
-- une ligne sans note (les deux "tbd") n'a aucune mesure à analyser.
-- Les deux notes sont sur 100 -> l'écart critique - joueurs est comparable.
-- ============================================================

with metacritic as (
    select * from {{ ref('metacritic_games_clean') }}
    where metascore is not null or userscore_100 is not null
),

titles as (
    select title_id, title_key from {{ ref('dim_title') }}
)

select
    t.title_id,
    to_char(m.release_date, 'YYYYMMDD')::int    as release_date_id,
    m.platform,                                 -- attribut propre à Metacritic
    m.metascore,
    m.userscore_100,
    m.critic_user_gap
from metacritic m
join titles t on t.title_key = m.title_key
