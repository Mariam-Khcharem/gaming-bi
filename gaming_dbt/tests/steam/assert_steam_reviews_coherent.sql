-- ============================================================
-- Règle métier (Personne 1) : avis positifs + négatifs = total,
-- et chaque jeu est un succès (plus de 10 000 avis).
-- Renvoie les lignes fautives ; 0 ligne = test réussi.
-- ============================================================
select app_id, game_name, positive_reviews, negative_reviews, total_reviews
from {{ ref('steam_games_clean') }}
where positive_reviews + negative_reviews <> total_reviews
   or total_reviews <= 10000
