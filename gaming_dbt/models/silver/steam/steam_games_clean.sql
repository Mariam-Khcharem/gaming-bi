-- ============================================================
-- steam_games_clean (Personne 1) : jeux Steam nettoyés et typés
-- Source  : bronze.steam_games (1 111 lignes, tout en texte)
-- Grain   : une ligne par jeu Steam (app_id)
-- Pièges corrigés (voir docs\exploration_steam.txt) :
--   1. "NA" dans metacritic_score      -> NULL
--   2. prix soldés au moment du snapshot -> on recalcule le prix normal
--   3. 0 joueur pour 2 Call of Duty     -> NULL (comptés sur une autre appli)
--   4. ™ et ® dans les noms             -> clé de titre normalisée
--      (nom sans lettre latine -> clé "steamapp" + app_id)
-- ============================================================

with source as (

    select * from {{ source('bronze_steam', 'steam_games') }}

),

typed as (

    select
        -- identifiant et noms
        app_id::int                                    as app_id,
        trim(name)                                     as game_name,
        -- clé de titre ; si le nom n'a aucune lettre latine (ex. "觅长生"),
        -- on utilise l'identifiant Steam pour ne perdre aucun jeu
        coalesce({{ title_key('name') }}, 'steamapp' || app_id)
                                                       as title_key,

        -- dates
        release_date::date                             as release_date,
        release_year::int                              as release_year,

        -- audience : 0 joueur sur un jeu à 10 000+ avis n'est pas réel
        nullif(previous_day_peak_ccu::int, 0)          as peak_ccu_yesterday,
        (previous_day_peak_ccu::int = 0)               as ccu_suspect,

        -- avis
        positive_reviews::int                          as positive_reviews,
        negative_reviews::int                          as negative_reviews,
        total_reviews::int                             as total_reviews,
        positive_review_rate::numeric(6, 4)            as positive_review_rate,
        steam_recommendations::int                     as steam_recommendations,

        -- prix : le snapshot donne le prix soldé, on retrouve le prix normal
        snapshot_price_usd::numeric(8, 2)              as snapshot_price_usd,
        snapshot_discount_percent::int                 as discount_percent,
        round(snapshot_price_usd::numeric
              / (1 - snapshot_discount_percent::numeric / 100), 2)
                                                       as list_price_usd,

        -- contenu
        dlc_count::int                                 as dlc_count,
        achievement_count::int                         as achievement_count,
        supported_language_count::int                  as language_count,
        full_audio_language_count::int                 as audio_language_count,

        -- plateformes (TRUE / FALSE en texte -> booléen)
        (upper(windows) = 'TRUE')                      as on_windows,
        (upper(mac) = 'TRUE')                          as on_mac,
        (upper(linux) = 'TRUE')                        as on_linux,

        -- note critique : "NA" -> NULL
        nullif(metacritic_score, 'NA')::int            as metacritic_score,

        -- listes gardées en texte, découpées plus tard dans gold
        trim(developers)                               as developers,
        trim(publishers)                               as publishers,
        trim(categories)                               as categories,
        trim(genres)                                   as genres,
        trim(tags)                                     as tags

    from source

)

select * from typed
