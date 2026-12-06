# Conception de la couche Gold

## Rôle de Gold

Gold est la couche destinée à l'analyse. Elle organise les courses acceptées de Silver en **modèle en étoile** : une table de faits au centre et des dimensions qui décrivent le contexte (où, quand). Elle répond directement aux questions métier du projet : quelles zones, quels jours de la semaine et quelles heures de la journée génèrent le plus de revenus.

Gold ne contient aucune règle de qualité. Tout ce qui est rejeté ou signalé est décidé en Silver (voir `regles_qualite.md`).

## Schéma en étoile

```
            dim_date            dim_heure
         (date_id, jour...)   (hour_id, période)
                  \                /
                   \              /
                    fct_trips
                   /          \
                  /            \
            dim_zone         dim_zone
        (zone de départ)  (zone d'arrivée)
```

## Granularité

**Une ligne de `fct_trips` = une course acceptée** (les lignes de `silver.yellow_trips`, soit 9 551 339 lignes). Cette granularité fine permet d'agréger ensuite par zone, par jour, par heure ou par toute combinaison, sans avoir à reconstruire la table.

Les courses rejetées ne sont pas dans Gold : elles restent dans `silver.yellow_trips_rejects`, avec leur motif.

## Tables

### `gold.fct_trips` (faits)

- **Clé :** `trip_id`, calculée à partir de `source_file` et `source_row_number`. Elle identifie chaque course de façon unique et garde le lien avec Bronze.
- **Clés étrangères :** `pickup_date_id`, `pickup_hour_id`, `pickup_zone_id`, `dropoff_zone_id`.
- **Mesures :** distance, durée, vitesse, et tous les montants (`fare_amount`, `tip_amount`, `total_amount`, etc.).
- **Drapeaux de qualité :** conservés tels quels, pour qu'une analyse puisse exclure, par exemple, les montants négatifs.

### `gold.dim_zone`

- 265 zones. `zone_id` (clé), `borough`, `zone_name`, `service_zone`.
- Elle sert deux fois : pour la zone de départ et pour la zone d'arrivée.

### `gold.dim_date`

- Un jour par ligne, du 2023-01-01 au 2024-12-31 (731 jours), soit la plage d'années acceptée par la règle R1.
- `date_id` au format `AAAAMMJJ`, année, mois, jour du mois, numéro et nom du jour de la semaine (lundi = 1), indicateur de week-end.

### `gold.dim_heure`

- 24 lignes, de 0 à 23 : `hour_id`, `hour_label` et `day_period` (nuit 0 à 5, matin 6 à 11, après-midi 12 à 17, soir 18 à 23).
- Séparée de `dim_date` pour éviter de multiplier les jours par 24 : l'heure est la même chaque jour.

## Choix et justifications

- **Rattachement au départ.** Une course est rattachée à la zone, au jour et à l'heure de sa prise en charge, car les questions portent sur l'endroit et le moment où le revenu est généré.
- **Revenu = `total_amount`.** Le total inclut pourboires, taxes et surcharges. Ce choix est simple à expliquer ; une analyse peut utiliser `fare_amount` à la place.
- **Courses signalées conservées.** Elles sont dans Gold avec leur drapeau. Seules les lignes impossibles sont rejetées en Silver.
- **Schéma `GOLD` explicite.** Une macro (`generate_schema_name`) évite que dbt crée un schéma `SILVER_GOLD`.

## Contrôles

- `not_null` et `unique` sur toutes les clés des dimensions et sur `trip_id`.
- `relationships` : chaque clé de `fct_trips` existe dans sa dimension.
- Test d'invariant : `fct_trips` a exactement le même nombre de lignes que `silver.yellow_trips`.
- L'ensemble du projet compte 24 tests dbt.

## Limites connues

- Les résultats portent sur trois mois (janvier à mars 2024) et sur les taxis jaunes seulement.
- Le revenu inclut les courses signalées, dont les montants négatifs. L'effet est faible, mais il existe.
- Les chargements sont complets à chaque exécution. L'incrémental est prévu au module 5.
