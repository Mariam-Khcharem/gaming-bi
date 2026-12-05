-- ============================================================
-- dim_date : dimension temps partagée par les 4 étoiles
-- Grain : une ligne par jour, de 1970 à 2024
-- (couvre les dates de sortie VGChartz, Metacritic, Steam
--  et les mois Twitch)
-- Comme dim_temps du TP : chaque date enrichie d'infos calendaires,
-- pour que Power BI analyse par année, trimestre ou mois.
-- ============================================================

with jours as (

    select generate_series('1970-01-01'::date, '2024-12-31'::date, interval '1 day')::date as date_jour

)

select
    to_char(date_jour, 'YYYYMMDD')::int         as date_id,      -- ex. 20101201
    date_jour,
    extract(year from date_jour)::int           as annee,
    extract(quarter from date_jour)::int        as trimestre,
    extract(month from date_jour)::int          as mois,
    to_char(date_jour, 'YYYY-MM')               as annee_mois,   -- ex. 2010-12
    extract(day from date_jour)::int            as jour,
    (extract(day from date_jour) = 1)           as premier_jour_du_mois
from jours
