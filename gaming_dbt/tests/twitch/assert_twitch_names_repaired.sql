-- ============================================================
-- Qualité (Personne 2) : plus aucun nom abîmé par l'encodage
-- (ex. "PokÃ©mon" au lieu de "Pokémon").
-- Renvoie les noms encore abîmés ; 0 ligne = test réussi.
-- ============================================================
select distinct game_name
from {{ ref('twitch_games_clean') }}
where game_name like '%Ã%' or game_name like '%â€%'
