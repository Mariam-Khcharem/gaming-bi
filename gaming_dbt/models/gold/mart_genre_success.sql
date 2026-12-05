-- ============================================================
-- mart_genre_success : quels genres sur-représentés dans chaque groupe ?
-- Grain : un genre x un groupe de succès
-- Indice (lift) = part du genre DANS le groupe / part du genre PARMI TOUS les jeux
--   lift > 1 : le genre est sur-représenté dans ce groupe
--   ex. lift 1,6 pour Strategy chez les Enduring hits
--       = 1,6 fois plus fréquent que dans l'ensemble des jeux
-- Rappel : tous ces jeux sont des succès ; on décrit ce qui DIFFÉRENCIE
-- les groupes, pas une garantie de succès.
-- ============================================================

with game_genres as (
    select f.app_id, f.success_group, g.genre_name
    from {{ ref('fact_steam') }} f
    join {{ ref('bridge_title_genre') }} b using (title_id)
    join {{ ref('dim_genre') }} g using (genre_id)
    where f.success_group <> 'Donnée suspecte'
),

group_sizes as (
    select success_group, count(*) as group_games
    from {{ ref('fact_steam') }}
    where success_group <> 'Donnée suspecte'
    group by success_group
),

overall as (
    -- part de chaque genre parmi tous les jeux
    select genre_name,
           count(distinct app_id)::numeric
             / (select count(*) from {{ ref('fact_steam') }} where success_group <> 'Donnée suspecte')
                                                    as overall_share
    from game_genres
    group by genre_name
),

by_group as (
    select gg.success_group, gg.genre_name, count(distinct gg.app_id) as games
    from game_genres gg
    group by gg.success_group, gg.genre_name
)

select
    b.success_group,
    b.genre_name,
    b.games,
    round(b.games::numeric / gs.group_games, 3)             as share_in_group,
    round(o.overall_share, 3)                               as share_overall,
    round((b.games::numeric / gs.group_games) / o.overall_share, 2)
                                                            as lift
from by_group b
join group_sizes gs using (success_group)
join overall o using (genre_name)
