-- ============================================================
-- mart_publisher_concentration : un genre est-il dominé par quelques éditeurs ?
-- Grain : un genre (jeux Steam à succès)
-- Mesures :
--   - nombre d'éditeurs différents
--   - part des avis captée par les 3 premiers éditeurs (top 3)
--   - indice HHI (Herfindahl) : somme des parts au carré x 10 000
--       < 1 500 : genre ouvert     1 500 - 2 500 : moyennement concentré
--       > 2 500 : très concentré (difficile d'entrer pour un nouvel éditeur)
-- Parts calculées sur le nombre d'avis (Reach).
-- ============================================================

with games as (
    select g.genre_name, t.publisher, f.reach_reviews
    from {{ ref('fact_steam') }} f
    join {{ ref('dim_title') }} t using (title_id)
    join {{ ref('bridge_title_genre') }} b using (title_id)
    join {{ ref('dim_genre') }} g using (genre_id)
    where t.publisher is not null
),

by_publisher as (
    select genre_name, publisher,
           count(*)            as games,
           sum(reach_reviews)  as reviews
    from games
    group by genre_name, publisher
),

shares as (
    select
        *,
        reviews::numeric / sum(reviews) over (partition by genre_name)     as review_share,
        row_number() over (partition by genre_name order by reviews desc)  as publisher_rank
    from by_publisher
)

select
    genre_name,
    sum(games)                                                      as games,
    count(*)                                                        as publishers,
    max(case when publisher_rank = 1 then publisher end)            as top_publisher,
    round(max(case when publisher_rank = 1 then review_share end), 3) as top_publisher_share,
    round(sum(case when publisher_rank <= 3 then review_share end), 3) as top3_share,
    round(sum(review_share * review_share) * 10000)                 as hhi,
    case
        when sum(review_share * review_share) * 10000 > 2500 then 'Très concentré'
        when sum(review_share * review_share) * 10000 > 1500 then 'Moyennement concentré'
        else 'Ouvert'
    end                                                             as concentration_level
from shares
group by genre_name
