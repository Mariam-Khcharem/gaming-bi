-- ============================================================
-- Contrôle de volume (Personne 4)
-- Le fichier VGChartz doit contenir au moins 50 000 lignes.
-- S'il est vide ou tronqué, ce test échoue avant la reconstruction de silver.
-- ============================================================
select count(*) as nb_lignes
from {{ source('bronze_vgchartz', 'vgchartz_sales') }}
having count(*) < 50000
