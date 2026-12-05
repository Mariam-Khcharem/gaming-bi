-- ============================================================
-- Surveillance (Personne 2) : mois où le top 200 dépasse le total Twitch.
-- On en connaît 2 (avril et août 2016). Ce test est en "warn" :
-- il ne bloque pas la chaîne, mais il apparaît en jaune dans le log
-- pour que l'équipe sache que ces mois sont exclus des parts d'audience.
-- ============================================================
{{ config(severity = 'warn') }}

select month_date, top200_hours_watched, platform_hours_watched
from {{ ref('twitch_global_clean') }}
where mois_incoherent
