-- ============================================================
-- mart_twitch_risers : quels titres gagnent le plus d'attention sur Twitch ?
-- Grain : un titre
-- Compare la part d'attention moyenne de janvier à septembre 2024
-- à celle de janvier à septembre 2023 (mêmes mois, comparaison juste :
-- les données Twitch s'arrêtent en septembre 2024).
-- Un titre absent du top 200 un mois donné compte pour 0 ce mois-là.
-- ============================================================

with months as (
    -- les mois comparés : janvier à septembre 2023 et 2024
    select date_id, annee
    from {{ ref('dim_date') }}
    where premier_jour_du_mois and annee in (2023, 2024) and mois <= 9
),

monthly as (
    select f.title_id, m.annee, sum(f.attention_share) as share
    from {{ ref('fact_twitch') }} f
    join months m on m.date_id = f.month_date_id
    where f.attention_share is not null
    group by f.title_id, m.annee
),

by_title as (
    -- somme sur 9 mois / 9 = moyenne mensuelle (mois absent = 0)
    select
        title_id,
        coalesce(sum(share) filter (where annee = 2023), 0) / 9       as share_2023,
        coalesce(sum(share) filter (where annee = 2024), 0) / 9       as share_2024
    from monthly
    group by title_id
)

select
    b.title_id,
    t.title_name,
    t.genre_source,
    round(b.share_2023, 5)                                          as share_2023,
    round(b.share_2024, 5)                                          as share_2024,
    round(b.share_2024 - b.share_2023, 5)                           as share_gain,
    rank() over (order by b.share_2024 - b.share_2023 desc)::int    as gain_rank
from by_title b
join {{ ref('dim_title') }} t using (title_id)
