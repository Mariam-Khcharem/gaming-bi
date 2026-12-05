-- ============================================================
-- mart_genre_scorecard : fiche de décision, un genre par ligne
-- Grain : un genre
-- Rassemble les signaux des 4 sources pour aider l'éditeur à choisir
-- dans quel genre investir :
--   Momentum Steam    : part des succès Steam 2024 vs 2020 (mart_genre_momentum)
--   Momentum Twitch   : part d'attention Twitch 2024 vs 2020
--   Durée             : lift chez les Enduring hits (mart_genre_success)
--   Concurrence       : part du top 3 des éditeurs (mart_publisher_concentration)
--   Critiques/joueurs : écart moyen (fact_metacritic)
--   Japon             : part des ventes au Japon (fact_sales, jusqu'à 2018)
-- Ce n'est pas une garantie de succès : ce sont des signaux de demande.
-- ============================================================

with momentum as (
    select
        genre_name,
        max(steam_share) filter (where annee = 2020)            as steam_share_2020,
        max(steam_share) filter (where annee = 2024)            as steam_share_2024,
        max(twitch_attention_share) filter (where annee = 2020) as twitch_share_2020,
        max(twitch_attention_share) filter (where annee = 2024) as twitch_share_2024
    from {{ ref('mart_genre_momentum') }}
    group by genre_name
),

staying as (
    select genre_name, lift as enduring_lift
    from {{ ref('mart_genre_success') }}
    where success_group = 'Enduring hit'
),

competition as (
    select genre_name, top3_share, top_publisher
    from {{ ref('mart_publisher_concentration') }}
),

critics as (
    select g.genre_name, round(avg(f.critic_user_gap), 1) as avg_critic_user_gap
    from {{ ref('fact_metacritic') }} f
    join {{ ref('bridge_title_genre') }} b using (title_id)
    join {{ ref('dim_genre') }} g using (genre_id)
    group by g.genre_name
),

japan as (
    select g.genre_name,
           round(sum(f.jp_sales_m) / nullif(sum(f.total_sales_m), 0), 3) as japan_sales_share
    from {{ ref('fact_sales') }} f
    join {{ ref('dim_genre') }} g using (genre_id)
    group by g.genre_name
)

select
    g.genre_name,
    m.steam_share_2020,
    m.steam_share_2024,
    m.steam_share_2024 - m.steam_share_2020                 as steam_share_change,
    m.twitch_share_2020,
    m.twitch_share_2024,
    m.twitch_share_2024 - m.twitch_share_2020               as twitch_share_change,
    s.enduring_lift,
    c.top3_share,
    c.top_publisher,
    cr.avg_critic_user_gap,
    j.japan_sales_share
from {{ ref('dim_genre') }} g
left join momentum    m  on m.genre_name  = g.genre_name
left join staying     s  on s.genre_name  = g.genre_name
left join competition c  on c.genre_name  = g.genre_name
left join critics     cr on cr.genre_name = g.genre_name
left join japan       j  on j.genre_name  = g.genre_name
where g.genre_id <> 0     -- "Non classé" n'est pas un genre à recommander
