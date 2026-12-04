# Règles de qualité

Les chiffres des règles R1 à R8 viennent du fichier de janvier 2024. Les résultats de l'implémentation dbt sur janvier à mars sont donnés à la fin du document.

## Principe
Trois statuts : accepté, signalé (conservé avec un drapeau), rejeté
(écarté vers la table des rejets avec son motif). Un rejet l'emporte
sur un signalement. On rejette seulement ce qui est impossible.

## Règles
- R1 Année du départ hors 2023-2024 : rejet (5 lignes).
- R2 Départ hors du mois mais plausible : signalée (13 lignes).
  Risque de doublon avec les fichiers voisins, à vérifier au chargement incrémental.
- R3 Durée négative, ou nulle avec distance > 0 : rejet (112 lignes).
- R4 Vitesse > 100 mph : rejet (1 024). De 60 à 100 mph : signalée (265).
- R5 Distance 0 ou durée 0 : même zone, acceptée ; zones différentes
  ou durée 0, signalée.
- R6 total_amount < 0 : types 3 ou 4 acceptés, autres signalés.
  fare_amount < 0 seul : signalé.
- R7 total_amount = 0 : types 3 ou 4 acceptés, autres signalés.
- R8 Colonnes vides avec payment_type = 0 (Flex Fare) : acceptées.

## Limites connues
- Seuils de vitesse fondés sur la distribution de janvier 2024, à revalider
  avec février et mars.
- 2 064 lignes avec fare_amount < 0 et total_amount >= 0 non analysées.
- Sur janvier à mars, les tarifs négatifs avec total positif (21 011 lignes) concernent presque exclusivement le type de paiement 0 (Flex Fare). Ils sont signalés, non rejetés.

## Implémentation dbt (janvier à mars 2024)
Les règles sont appliquées une seule fois, dans le modèle `yellow_trips_checked`.
Les modèles `yellow_trips` (acceptées) et `yellow_trips_rejects` (rejetées) ne
font que séparer les lignes selon `reject_reason`. Ils ne contiennent aucune règle.

Rejets (une seule raison par ligne, la première règle rencontrée l'emporte) :
- R1 année hors 2023-2024 : 9 lignes
- R3 durée invalide : 345 lignes
- R4 vitesse supérieure à 100 mph : 3 085 lignes

Total : 3 439 lignes rejetées, 9 551 339 conservées, soit 9 554 778 lignes comme dans Bronze.

Signalements sur les lignes conservées (une ligne peut en avoir plusieurs) :
- R2 départ hors du mois du fichier : 47
- R4 vitesse de 60 à 100 mph : 800
- R5 course nulle (distance 0 avec zones différentes, ou durée 0) : 134 600
- R6 montant négatif : 48 641 (type 2 : 27 532 totaux négatifs ; type 1 : 87 ; type 0 : 11 totaux négatifs et 21 011 tarifs négatifs seuls)
- R7 total à 0 : 573

Contrôles automatiques : 7 tests dbt, dont un test qui vérifie que
acceptées + rejetées = nombre de lignes de Bronze.
