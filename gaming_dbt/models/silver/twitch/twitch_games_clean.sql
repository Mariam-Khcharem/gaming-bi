-- ============================================================
-- twitch_games_clean (Personne 2) : audience Twitch par jeu et par mois
-- Source  : bronze.twitch_games (21 000 lignes, tout en texte)
-- Grain   : une ligne par jeu et par mois
-- Pièges corrigés (voir docs\exploration_twitch.txt) :
--   1. encodage mixte : "PokÃ©mon" -> "Pokémon" (23 noms réparés)
--   2. 1 ligne sans nom de jeu        -> supprimée
--   3. même jeu 2 fois dans le même mois (10 cas) -> regroupé
-- Rappel : un mois absent = hors du top 200, jamais zéro.
-- ============================================================

with source as (

    select * from {{ source('bronze_twitch', 'twitch_games') }}

),

-- 1. Réparer les noms abîmés par l'encodage mixte du fichier
repaired as (

    select
        trim(
            replace(replace(replace(replace(game,
                'Ã©', 'é'),
                'Ã¶', 'ö'),
                'â€™', '’'),
                'â€¢', '•')
        )                                       as game_name,
        make_date(year::int, month::int, 1)     as month_date,
        rank::int                               as rank,
        hours_watched::bigint                   as hours_watched,
        hours_streamed::bigint                  as hours_streamed,
        peak_viewers::int                       as peak_viewers,
        avg_viewers::int                        as avg_viewers,
        avg_channels::int                       as avg_channels,
        streamers::int                          as streamers
    from source

),

-- 2. Supprimer la ligne sans nom
-- 3. Regrouper les doublons : une ligne par jeu et par mois
grouped as (

    select
        game_name,
        {{ title_key('game_name') }}            as title_key,
        month_date,
        min(rank)                               as best_rank,
        sum(hours_watched)                      as hours_watched,
        sum(hours_streamed)                     as hours_streamed,
        max(peak_viewers)                       as peak_viewers,
        sum(avg_viewers)                        as avg_viewers,
        sum(avg_channels)                       as avg_channels,
        sum(streamers)                          as streamers,
        count(*)                                as nb_lignes_regroupees
    from repaired
    where game_name is not null and game_name <> ''
    group by game_name, month_date

)

select * from grouped
