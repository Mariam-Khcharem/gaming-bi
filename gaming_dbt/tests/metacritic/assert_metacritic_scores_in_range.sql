-- ============================================================
-- Règle métier (Personne 3) : les notes sont sur la bonne échelle
--   - metascore entre 0 et 100
--   - note joueurs entre 0 et 10, et entre 0 et 100 une fois convertie
--   - écart critique - joueurs entre -100 et 100
-- Si la conversion x10 était oubliée, ce test le détecterait.
-- Renvoie les lignes fautives ; 0 ligne = test réussi.
-- ============================================================
select game_name, platform, metascore, userscore, userscore_100, critic_user_gap
from {{ ref('metacritic_games_clean') }}
where metascore not between 0 and 100
   or userscore not between 0 and 10
   or userscore_100 not between 0 and 100
   or critic_user_gap not between -100 and 100
