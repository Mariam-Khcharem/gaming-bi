-- ============================================================
-- load_bronze.sql : charge les 5 fichiers bruts dans le schéma bronze
-- Rejouable : chaque table est vidée puis rechargée (pas d'ajout aveugle)
-- Bronze = données telles que reçues : toutes les colonnes en TEXT,
-- le typage se fait dans silver (dbt)
-- ============================================================

CREATE SCHEMA IF NOT EXISTS bronze;

-- ---------- 1. Steam (UTF-8) ----------
CREATE TABLE IF NOT EXISTS bronze.steam_games (
    app_id TEXT, name TEXT, release_date TEXT, release_year TEXT,
    previous_day_peak_ccu TEXT, snapshot_price_usd TEXT,
    snapshot_discount_percent TEXT, dlc_count TEXT,
    supported_languages TEXT, supported_language_count TEXT,
    full_audio_languages TEXT, full_audio_language_count TEXT,
    windows TEXT, mac TEXT, linux TEXT, metacritic_score TEXT,
    positive_reviews TEXT, negative_reviews TEXT, total_reviews TEXT,
    positive_review_rate TEXT, achievement_count TEXT,
    steam_recommendations TEXT, developers TEXT, publishers TEXT,
    categories TEXT, genres TEXT, tags TEXT
);
TRUNCATE bronze.steam_games;
\copy bronze.steam_games FROM 'data/raw/popular_steam_games.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- ---------- 2. Twitch par jeu et par mois (Windows-1252) ----------
CREATE TABLE IF NOT EXISTS bronze.twitch_games (
    rank TEXT, game TEXT, month TEXT, year TEXT,
    hours_watched TEXT, hours_streamed TEXT, peak_viewers TEXT,
    peak_channels TEXT, streamers TEXT, avg_viewers TEXT,
    avg_channels TEXT, avg_viewer_ratio TEXT
);
TRUNCATE bronze.twitch_games;
\copy bronze.twitch_games FROM 'data/raw/Twitch_game_data.csv' WITH (FORMAT csv, HEADER true, ENCODING 'WIN1252')

-- ---------- 3. Twitch totaux mensuels (UTF-8) ----------
CREATE TABLE IF NOT EXISTS bronze.twitch_global (
    year TEXT, month TEXT, hours_watched TEXT, avg_viewers TEXT,
    peak_viewers TEXT, streams TEXT, avg_channels TEXT,
    games_streamed TEXT, viewer_ratio TEXT
);
TRUNCATE bronze.twitch_global;
\copy bronze.twitch_global FROM 'data/raw/Twitch_global_data.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- ---------- 4. Metacritic (UTF-8, résumés sur plusieurs lignes) ----------
CREATE TABLE IF NOT EXISTS bronze.metacritic_games (
    name TEXT, platform TEXT, release_date TEXT,
    summary TEXT, metascore TEXT, userscore TEXT
);
TRUNCATE bronze.metacritic_games;
\copy bronze.metacritic_games FROM 'data/raw/games.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- ---------- 5. VGChartz (UTF-8, malgré ce que dit le README) ----------
CREATE TABLE IF NOT EXISTS bronze.vgchartz_sales (
    img TEXT, title TEXT, console TEXT, genre TEXT, publisher TEXT,
    developer TEXT, critic_score TEXT, total_sales TEXT, na_sales TEXT,
    jp_sales TEXT, pal_sales TEXT, other_sales TEXT,
    release_date TEXT, last_update TEXT
);
TRUNCATE bronze.vgchartz_sales;
\copy bronze.vgchartz_sales FROM 'data/raw/vgchartz-2024.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- ---------- Contrôle : nombre de lignes chargées ----------
SELECT 'steam_games' AS table_name, count(*) AS nb_lignes FROM bronze.steam_games
UNION ALL SELECT 'twitch_games', count(*) FROM bronze.twitch_games
UNION ALL SELECT 'twitch_global', count(*) FROM bronze.twitch_global
UNION ALL SELECT 'metacritic_games', count(*) FROM bronze.metacritic_games
UNION ALL SELECT 'vgchartz_sales', count(*) FROM bronze.vgchartz_sales;
