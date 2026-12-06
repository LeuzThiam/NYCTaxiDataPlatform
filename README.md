# NYC Taxi Data Platform

Pipeline de données de bout en bout sur les courses de taxis jaunes de New York (NYC TLC, janvier à mars 2024) : ingestion en Python, stockage dans Snowflake, transformations avec dbt, modèle en étoile pour l'analyse.

> **Projet en cours.** Ce dépôt évolue module par module. La section « Avancement » indique ce qui est réellement terminé.

## Objectif

Construire une plateforme de données fiable et documentée, et répondre à trois questions métier :

1. Quelles zones génèrent le plus de revenus ?
2. Quels moments de la semaine sont les plus rentables ?
3. Quels moments de la journée sont les plus rentables ?

## Architecture

```
Fichiers Parquet (NYC TLC)
        |
        v   Python (PUT + COPY INTO)
  Snowflake - BRONZE   copie fidèle de la source + traçabilité
        |
        v   dbt
  Snowflake - SILVER   données nettoyées, validées, table des rejets
        |
        v   dbt
  Snowflake - GOLD     modèle en étoile (faits et dimensions)
```

Approche **ELT** : les données brutes sont chargées d'abord, puis transformées dans Snowflake. Tant que Bronze est conservé, on peut changer une règle de nettoyage et reconstruire Silver sans retélécharger les fichiers.

## Avancement

| Module | Contenu | État |
|---|---|---|
| 1 | Exploration des données et règles de qualité | Terminé |
| 2 | Ingestion Bronze (Python vers Snowflake) | Terminé |
| 3 | Couche Silver (dbt) | Terminé |
| 4 | Couche Gold, modèle en étoile (dbt) | Terminé |
| 5 | Chargements incrémentaux et idempotence | À venir |
| 6 | Fiabilité : suivi des exécutions, reprise sur erreur | À venir |
| 7 | Tests et intégration continue | À venir |
| 8 | Consolidation et documentation finale | À venir |

Déjà en place : exploration documentée dans des notebooks, règles de qualité des données, conception de la couche Bronze, environnement Snowflake (entrepôt, base, schémas, stage, tables), compte de service avec rôle à privilèges minimaux et authentification par clé, module de connexion Python, chargement dans Bronze des trois mois de courses (9 554 778 lignes) et du référentiel des zones (265 zones), avec contrôle des volumes et des dates après chaque chargement.

Couche Silver (dbt) : standardisation des courses, calcul de la durée et de la vitesse, règles de qualité appliquées en un seul endroit, séparation en courses acceptées (9 551 339 lignes) et rejetées avec leur motif (3 439 lignes), et 7 tests automatiques, dont un qui vérifie qu'aucune ligne n'est perdue entre Bronze et Silver.

Couche Gold (dbt) : modèle en étoile avec une table de faits (`fct_trips`, une ligne par course acceptée, 9 551 339 lignes) et trois dimensions (zone, date, heure). Au total, 24 tests automatiques vérifient l'unicité des clés, les liens entre faits et dimensions, et qu'aucune ligne n'est perdue entre Silver et Gold. Voir `docs/conception_gold.md`.

## Résultats

Janvier à mars 2024, taxis jaunes ; le revenu est le montant total payé (pourboires et taxes compris), rattaché à la zone, au jour et à l'heure du départ. Requêtes dans `sql/06_analyses.sql`.

- **Zones.** L'aéroport JFK génère le plus de revenus (environ 33,1 M$), devant LaGuardia (environ 18,7 M$). Un trajet y rapporte en moyenne 77 $ et 66 $, contre environ 24 $ à Midtown Center, pourtant la zone qui compte le plus de courses. Le reste du top 10 est composé de zones de Manhattan.
- **Jours de la semaine.** Le jeudi est le jour le plus rentable (environ 42,1 M$), devant le mercredi et le vendredi (environ 38,6 M$). Le lundi est le plus faible (environ 32,0 M$). Le samedi compte beaucoup de courses, mais chacune rapporte moins (environ 24,8 $ contre environ 27 $ les autres jours).
- **Heures de la journée.** Le pic est à 18 h (environ 18,3 M$), suivi de 17 h. L'après-midi et le soir représentent plus de 70 % du revenu total. Le creux est à 4 h du matin.

## Choix techniques

- **Snowflake** : entrepôt de taille minimale avec suspension automatique, rôle dédié au pipeline (moindre privilège), authentification du compte de service par paire de clés.
- **Python** : `pandas` et `pyarrow` pour l'exploration, `snowflake-connector-python` pour l'ingestion.
- **dbt** : transformations Silver et Gold, avec un rôle Snowflake dédié et des tests de qualité.
- **Configuration** : variables d'environnement via un fichier `.env` local, jamais versionné.
- **Qualité des données** : on ne rejette que les lignes impossibles ; le reste est conservé avec un indicateur. Une ligne rejetée n'est pas supprimée, elle va dans une table de rejets avec sa raison. Voir `docs/regles_qualite.md`.
- **Git** : branches `main` (jalons stables), `develop` (intégration) et `feature/*`, `fix/*`, `docs/*` pour le travail.

## Structure du dépôt

```
docs/          règles de qualité, conception de la couche Bronze
exploration/   notebooks d'exploration (courses, zones)
ingestion/     code Python d'ingestion vers Snowflake
dbt/           projet dbt (sources, modèles Silver et Gold, tests)
sql/           scripts Snowflake (entrepôt, stage, tables, rôles)
data/          fichiers sources (non versionnés)
```

## Prise en main

Prérequis : Python 3, un compte Snowflake et une paire de clés pour le compte de service.

```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
```

Renseigne ensuite `.env` avec tes valeurs (compte, utilisateur, chemin de la clé privée). Ne versionne jamais ce fichier.

Les fichiers sources se téléchargent depuis le site de la NYC Taxi & Limousine Commission et se placent dans `data/raw/` :
`yellow_tripdata_2024-01.parquet` (et les mois suivants) et `taxi_zone_lookup.csv`.

Exécuter les scripts de `sql/` dans l'ordre (01 à 05, le fichier 06 contient les requêtes d'analyse) avec les rôles appropriés, puis :

```
python ingestion/connexion.py
python ingestion/charger_zones.py
python ingestion/charger_trajets.py 2024-01
```

Le script `charger_trajets.py` prend le mois en argument (`AAAA-MM`) : il envoie le fichier Parquet au stage Snowflake, puis le charge dans `bronze.yellow_trips`.

Pour construire la couche Silver et lancer les tests, charge les variables du fichier `.env` dans la session (dbt ne lit pas ce fichier), puis depuis le dossier `dbt/` :

```
dbt run --profiles-dir .
dbt test --profiles-dir .
```

## Source des données

NYC Taxi & Limousine Commission (TLC), données publiques des courses de taxis jaunes.
