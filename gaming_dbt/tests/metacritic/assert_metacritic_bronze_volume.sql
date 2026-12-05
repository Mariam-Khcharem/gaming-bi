-- ============================================================
-- Contrôle de volume (Personne 3)
-- Le fichier Metacritic doit contenir au moins 100 000 lignes.
-- S'il est vide ou tronqué, ce test échoue avant la reconstruction de silver.
-- ============================================================
select count(*) as nb_lignes
from {{ source('bronze_metacritic', 'metacritic_games') }}
having count(*) < 100000
