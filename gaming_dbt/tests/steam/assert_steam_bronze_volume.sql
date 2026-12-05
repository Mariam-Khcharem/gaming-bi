-- ============================================================
-- Contrôle de volume (Personne 1)
-- Le fichier Steam doit contenir au moins 1 000 jeux.
-- Si le fichier est vide ou tronqué, ce test échoue AVANT
-- que silver et gold soient reconstruits : les bonnes données restent.
-- Un test dbt échoue s'il renvoie au moins une ligne.
-- ============================================================
select count(*) as nb_lignes
from {{ source('bronze_steam', 'steam_games') }}
having count(*) < 1000
