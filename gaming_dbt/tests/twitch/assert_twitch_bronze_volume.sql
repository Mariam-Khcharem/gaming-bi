-- ============================================================
-- Contrôle de volume (Personne 2)
-- Le fichier Twitch doit contenir au moins 20 000 lignes (100+ mois x 200 jeux).
-- S'il est vide ou tronqué, ce test échoue avant la reconstruction de silver.
-- ============================================================
select count(*) as nb_lignes
from {{ source('bronze_twitch', 'twitch_games') }}
having count(*) < 20000
