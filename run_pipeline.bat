@echo off
REM ============================================================
REM run_pipeline.bat : lance TOUT le pipeline en une seule commande
REM   1. Chargement bronze (psql)  : fichiers bruts -> schéma bronze
REM   2. dbt build                 : tests bronze -> silver -> gold + tests
REM Journal : logs\pipeline.log (une ligne par étape, avec date et heure)
REM Code de sortie : 0 = OK, 1 = échec (c'est ce que lit le planificateur)
REM ============================================================

setlocal
cd /d C:\projets\gaming-bi
if not exist logs mkdir logs
set LOG=C:\projets\gaming-bi\logs\pipeline.log
set DBT_USE_COLORS=false

echo. >> "%LOG%"
echo ============================================================ >> "%LOG%"
echo [%date% %time%] DEBUT DU PIPELINE >> "%LOG%"

REM ---------- Etape 1 : chargement bronze ----------
REM -1 = une seule transaction : si un fichier pose probleme,
REM      tout est annulé et l'ancien bronze reste intact
echo [%date% %time%] Etape 1/2 : chargement bronze (psql) >> "%LOG%"
psql -U postgres -d gaming_bi -1 -v ON_ERROR_STOP=1 -f sql\load_bronze.sql >> "%LOG%" 2>&1
if errorlevel 1 (
    echo [%date% %time%] ECHEC etape 1 : chargement bronze. Pipeline arrete, code 1 >> "%LOG%"
    exit /b 1
)
echo [%date% %time%] Etape 1/2 OK >> "%LOG%"

REM ---------- Etape 2 : dbt build (tests + silver + gold) ----------
echo [%date% %time%] Etape 2/2 : dbt build >> "%LOG%"
cd /d C:\projets\gaming-bi\gaming_dbt
dbt build >> "%LOG%" 2>&1
if errorlevel 1 (
    echo [%date% %time%] ECHEC etape 2 : un test ou un modele dbt a echoue. Voir les lignes FAIL / ERROR ci-dessus. Code 1 >> "%LOG%"
    exit /b 1
)
echo [%date% %time%] Etape 2/2 OK >> "%LOG%"

echo [%date% %time%] FIN DU PIPELINE : SUCCES, code 0 >> "%LOG%"
exit /b 0
