-- ============================================================
-- fact_steam (étoile 1, Personne 1) : succès des jeux Steam
-- Grain : une ligne par jeu Steam (snapshot)
-- Le succès est mesuré sur 3 axes :
--   Reach (portée)          = nombre total d'avis
--   Quality (qualité)       = part d'avis positifs
--   Staying power (durée)   = joueurs simultanés hier / nombre d'avis
--                             (un jeu encore joué longtemps après sa sortie
--                              garde beaucoup de joueurs par rapport à ses avis)
-- Les jeux sont comparés à ceux sortis LA MÊME ANNÉE (cohorte),
-- sinon les jeux anciens seraient désavantagés.
-- ============================================================

with steam as (
    select * from {{ ref('steam_games_clean') }}
),

titles as (
    select title_id, title_key from {{ ref('dim_title') }}
),

base as (
    select
        t.title_id,
        to_char(s.release_date, 'YYYYMMDD')::int                as release_date_id,
        s.app_id,
        s.release_year,

        -- les 3 axes
        s.total_reviews                                         as reach_reviews,
        s.positive_review_rate                                  as quality_positive_rate,
        s.peak_ccu_yesterday,
        round(s.peak_ccu_yesterday::numeric / s.total_reviews * 1000, 2)
                                                                as staying_power_per_1000_reviews,

        -- caractéristiques du jeu
        s.list_price_usd,
        s.snapshot_price_usd,
        s.dlc_count,
        s.language_count,
        s.metacritic_score,
        (s.categories ilike '%Multi-player%')                   as is_multiplayer,
        (s.categories ilike '%Co-op%')                          as is_coop
    from steam s
    left join titles t on t.title_key = s.title_key
),

-- Rangs dans la cohorte d'année de sortie (NTILE = découpe en groupes égaux)
--   tier 4 = les 25 % meilleurs de leur année, tier 1 = les 25 % plus faibles
tiers as (
    select
        *,
        ntile(4) over (partition by release_year order by reach_reviews)          as reach_tier,
        ntile(4) over (partition by release_year order by quality_positive_rate)  as quality_tier,
        case when staying_power_per_1000_reviews is not null then
            ntile(4) over (partition by release_year, (staying_power_per_1000_reviews is null)
                           order by staying_power_per_1000_reviews)
        end                                                                       as staying_tier,
        -- moitié haute / basse de la cohorte, pour les groupes de succès
        ntile(2) over (partition by release_year order by reach_reviews)          as reach_half,
        case when staying_power_per_1000_reviews is not null then
            ntile(2) over (partition by release_year, (staying_power_per_1000_reviews is null)
                           order by staying_power_per_1000_reviews)
        end                                                                       as staying_half
    from base
)

select
    *,
    -- 4 groupes de succès : portée (haute / basse) x durée (haute / basse)
    case
        when staying_half is null                  then 'Donnée suspecte'
        when reach_half = 2 and staying_half = 2   then 'Enduring hit'
        when reach_half = 2 and staying_half = 1   then 'Launch-heavy hit'
        when reach_half = 1 and staying_half = 2   then 'Slow burner'
        else                                            'Faded or niche'
    end                                                                           as success_group
from tiers
