# Gaming Market Trend Intelligence

**Analyse du succès durable des jeux vidéo et aide à la décision d'investissement pour un éditeur**

Projet Business Intelligence – 3LIG, ISG Bizerte (2026-2027)

---

## 1. Le projet

Un éditeur de jeux vidéo doit choisir dans quels **genres** et quels **types de jeux** investir.
Ce projet construit une plateforme BI multi-sources qui montre **où se déplace l'attention des joueurs**
et **ce qui fait durer un succès**, à partir de 4 sources de données publiques.

> Il s'agit de **signaux de demande** observés sur des jeux qui ont réussi, pas d'une garantie de succès.

### Objectifs

- Mesurer le succès sur **3 axes** : la portée (*Reach*, nombre d'avis), la qualité (*Quality*, part d'avis positifs)
  et la durée (*Staying power*, joueurs simultanés rapportés au nombre d'avis).
- Identifier les **genres en progression** (momentum Steam et Twitch, avec `LAG`).
- Comprendre **ce qui distingue les succès durables** (groupes de succès avec `NTILE`, indice de sur-représentation).
- Comparer l'avis des **critiques** et des **joueurs**, la **concurrence entre éditeurs** et les **ventes par région**.
- Produire une **recommandation** pour l'éditeur (page « Decision » du tableau de bord).

---

## 2. Les données

| Source | Fichier | Contenu | Volume |
|---|---|---|---|
| Steam | `popular_steam_games.csv` | 1 111 jeux à succès (10 001+ avis), snapshot | 1 111 lignes |
| Twitch | `Twitch_game_data.csv` | Top 200 des jeux par mois, janv. 2016 – sept. 2024 | 21 000 lignes |
| Twitch | `Twitch_global_data.csv` | Totaux mensuels de la plateforme | 105 lignes |
| Metacritic | `games.csv` | Notes des critiques et des joueurs, toutes plateformes | 142 417 lignes |
| VGChartz | `vgchartz-2024.csv` | Ventes par console et par région (jusqu'à 2018 environ) | 64 016 lignes |

Les fichiers bruts ne sont pas versionnés (taille). Ils doivent être placés dans `data/raw/` (voir l'installation).

### Principaux problèmes de qualité corrigés

- **Encodages** : VGChartz est en UTF-8 (et non Latin-1 comme indiqué) ; Twitch mélange UTF-8 et Windows-1252 (« PokÃ©mon » → « Pokémon »).
- **Valeurs manquantes** : « NA » (Steam) et « tbd » (Metacritic) → NULL.
- **Échelles différentes** : note joueurs sur 10 → ramenée sur 100 pour la comparer au metascore.
- **Prix soldés** : 958 jeux en promotion au moment du snapshot → prix normal recalculé.
- **Doublons** : jeux en double dans un même mois (Twitch), lignes de ventes partielles « (US sales) » (VGChartz).
- **Correspondance des titres** : clé normalisée `title_key` (™, ®, accents, ponctuation retirés) pour relier les 4 sources.

---

## 3. Architecture

Pipeline **ELT** en batch, architecture **médaillon** (Bronze / Silver / Gold) dans PostgreSQL.

```
Fichiers CSV ──psql──► BRONZE ──dbt──► SILVER ──dbt──► GOLD ──► Power BI
 (data/raw)          (brut, texte)   (nettoyé,      (modèle en
                                      typé)          constellation
                                                     + KPI marts)
        Tests de qualité dbt à chaque couche · Journal logs/pipeline.log · Code de sortie 0/1
```

| Couche | Contenu |
|---|---|
| **Bronze** (`bronze`) | 5 tables brutes, toutes les colonnes en texte, chargées par `sql/load_bronze.sql` |
| **Silver** (`silver`) | 5 modèles nettoyés et typés, un dossier par source (`models/silver/steam`, `twitch`, `metacritic`, `vgchartz`) |
| **Gold** (`gold`) | Modèle en **constellation** : `dim_date`, `dim_genre`, `dim_title`, `bridge_title_genre` + 4 tables de faits (`fact_steam`, `fact_twitch`, `fact_metacritic`, `fact_sales`) + 8 KPI marts |

Le **genre** est la colonne vertébrale du modèle : il relie les 4 sources (via Steam, ou via VGChartz pour les titres absents de Steam).

### Technologies

| Rôle | Outil |
|---|---|
| Entrepôt de données | PostgreSQL 18 |
| Chargement (Bronze) | `psql` (`\copy`) |
| Transformations et tests | dbt Core 1.12 + dbt-postgres |
| Gestion de l'outil dbt | uv |
| Orchestration / déclencheur | `run_pipeline.bat` + Planificateur de tâches Windows (`schtasks`) |
| Restitution | Power BI Desktop |

---

## 4. Structure du dépôt

```
gaming-bi/
├── data/raw/                 # fichiers CSV bruts (non versionnés)
├── sql/
│   ├── load_bronze.sql       # chargement Bronze (rejouable)
│   └── explore_*.sql         # requêtes d'exploration, une par source
├── docs/
│   └── exploration_*.txt     # résultats de l'exploration
├── gaming_dbt/               # projet dbt
│   ├── dbt_project.yml
│   ├── macros/               # title_key, generate_schema_name
│   ├── models/
│   │   ├── silver/           # steam/ twitch/ metacritic/ vgchartz/
│   │   └── gold/             # dimensions, faits, KPI marts
│   └── tests/                # tests SQL (volume, grain, règles métier)
├── logs/                     # pipeline.log (généré)
├── run_pipeline.bat          # pipeline complet en une commande
└── Gaming_graphs.pbix        # tableau de bord Power BI
```

---

## 5. Installation

### Prérequis

- Windows 10/11
- [PostgreSQL](https://www.postgresql.org/download/) (avec `psql`) – le dossier `bin` doit être dans le PATH
- [uv](https://docs.astral.sh/uv/)
- Power BI Desktop

### Étapes

**1. Récupérer le projet**
```bat
git clone https://github.com/Mariam-Khcharem/gaming-bi.git
cd gaming-bi
```

**2. Placer les 5 fichiers CSV** dans `data\raw\` (sans les ouvrir ni les enregistrer avec Excel).

**3. Créer la base de données**
```bat
createdb -U postgres gaming_bi
```

**4. Enregistrer le mot de passe PostgreSQL** (nécessaire pour l'exécution automatique)

Créer le fichier `%APPDATA%\postgresql\pgpass.conf` contenant une ligne :
```
localhost:5432:*:postgres:VOTRE_MOT_DE_PASSE
```

**5. Installer dbt**
```bat
uv tool install dbt-core --with dbt-postgres --python 3.12
```

**6. Configurer la connexion dbt** : créer `%USERPROFILE%\.dbt\profiles.yml` :
```yaml
gaming_dbt:
  target: dev
  outputs:
    dev:
      type: postgres
      host: localhost
      port: 5432
      user: postgres
      pass: VOTRE_MOT_DE_PASSE
      dbname: gaming_bi
      schema: public
      threads: 4
```
Vérifier : `cd gaming_dbt` puis `dbt debug` → « All checks passed! ».

> Adapter le chemin `C:\projets\gaming-bi` dans `run_pipeline.bat` si le projet est placé ailleurs.

---

## 6. Exécution

### Une seule commande

```bat
run_pipeline.bat
echo %errorlevel%
```

Le script :
1. charge les fichiers bruts dans **Bronze** (une seule transaction : en cas d'erreur, l'ancien Bronze reste intact) ;
2. lance `dbt build` : tests de volume, puis **Silver**, puis **Gold**, avec tous les tests ;
3. écrit chaque étape, avec la date et l'heure, dans `logs\pipeline.log` ;
4. renvoie le **code de sortie** : `0` = succès, `1` = échec.

Résultat attendu : `PASS=110+ WARN=1 ERROR=0` (le WARN signale volontairement 2 mois incohérents de 2016 dans les totaux Twitch).

### Déclencheurs

| Type | Commande |
|---|---|
| Manuel | `run_pipeline.bat` |
| Planifié (chaque nuit à 2 h) | `schtasks /Create /SC DAILY /ST 02:00 /TN "gaming-bi-pipeline" /TR "C:\projets\gaming-bi\run_pipeline.bat" /F` |
| Lancer la tâche planifiée | `schtasks /Run /TN "gaming-bi-pipeline"` |

### Documentation et lignage dbt

```bat
cd gaming_dbt
dbt docs generate
dbt docs serve
```

### Tableau de bord

Ouvrir `Gaming_graphs.pbix` dans Power BI Desktop → **Actualiser**. Le rapport lit uniquement le schéma `gold`.

Pages : **Momentum** · **Staying power** · **Twitch attention** · **Critics vs players** · **Sales** · **Coverage** · **Decision**

---

## 7. Les 6 notions d'un pipeline réel

| Notion | Mise en œuvre |
|---|---|
| Rejouable | Bronze vidé puis rechargé ; modèles dbt en `table`, reconstruits à chaque exécution |
| Qualité = code | 110+ tests dbt (YAML + SQL) : clés, grains, plages de valeurs, intégrité, réconciliation |
| Journalisation | `logs/pipeline.log` + `gaming_dbt/logs/dbt.log` |
| Contrôle de volumes | Tests de volume sur chaque source brute, exécutés **avant** Silver : un fichier vide ou tronqué n'écrase jamais les bonnes données |
| Code de sortie | `exit /b 0` ou `exit /b 1`, lu par le planificateur |
| Déclencheur | Manuel et planifié (`schtasks`) |

---

## 8. Principaux résultats

- **La qualité ne distingue pas les succès durables** : 85–89 % d'avis positifs dans tous les groupes.
- **Les succès durables** sont plus souvent multijoueurs (60 % contre 34 %) et ont plus de DLC (médiane 4 contre 1).
  Twitch le confirme : ils restent en médiane **6 mois** dans le top 200, contre 2 pour les succès de lancement.
- **Genres sur-représentés parmi les succès durables** : MMO (×1,71), Sports, Strategy, Simulation ; Indie et Casual sont sous-représentés (×0,71).
- **Momentum** : Simulation passe de 22 % à 37 % des succès Steam (2020 → 2024) ; la part de jeux coopératifs augmente (32 % → 45 %).
- **Critiques vs joueurs** : depuis 2010, les critiques sont de plus en plus généreux que les joueurs (+10 points en 2022), surtout pour les MMO et les jeux de sport.
- **Concurrence** : 3 éditeurs captent 50 % de l'attention en MMO, 43–46 % en Sports et Racing ; Strategy, Simulation et RPG restent ouverts.

**Recommandation** : privilégier **RPG** et **Simulation** ; rester prudent sur les **MMO**.

---

## 9. Limites

- Steam ne contient que des succès : on décrit ce qui distingue les succès entre eux, pas ce qui les sépare des échecs.
- Les ventes VGChartz s'arrêtent vers 2018.
- Le croisement des sources repose sur la correspondance des noms : 632 jeux Steam retrouvés sur Twitch, 888 sur Metacritic, 747 sur VGChartz.
- Les données Twitch 2024 couvrent janvier à septembre.

---

## 10. Équipe

| Membre          | Partie |
|-----------------|---|
| Rahma Ghanmi    | Source Steam (exploration, Silver, tests) |
| Mariam Khcharem | Source Twitch (exploration, Silver, tests) |
| Chahd Essouri   | Source Metacritic (exploration, Silver, tests) |
| Ela Turki       | Source VGChartz (exploration, Silver, tests) |
| Toute l'équipe  | Couche Gold, automatisation, tableau de bord Power BI |
