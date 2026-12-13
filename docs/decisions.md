# Décisions d'architecture

Format court inspiré des ADR (Architecture Decision Records).

## ADR-001 : DuckDB comme entrepôt local
- **Contexte** : projet de démonstration qui doit tourner sur un simple poste.
- **Décision** : DuckDB (fichier unique, aucun serveur, SQL analytique complet).
- **Conséquence** : remplaçable par un entrepôt cloud en changeant l'adaptateur dbt.

## ADR-002 : dbt isolé dans son propre environnement Python
- **Contexte** : conflits de dépendances entre Airflow 2.10 et les versions récentes de dbt.
- **Décision** : dbt installé dans un venv dédié (`/home/airflow/dbt_venv`) dans l'image Docker.
- **Conséquence** : builds rapides et reproductibles, versions de DuckDB alignées des deux côtés.

## ADR-003 : image Docker personnalisée
- **Contexte** : installer les paquets au démarrage (`_PIP_ADDITIONAL_REQUIREMENTS`) est fragile.
- **Décision** : dépendances figées au build dans un `Dockerfile`.
- **Conséquence** : démarrage fiable, même avec une connexion lente.

## ADR-004 : séparation staging / marts
- **Contexte** : la logique legacy mélangeait nettoyage et règles métier.
- **Décision** : staging en vues (nettoyage), marts en tables (agrégats métier).
- **Conséquence** : chaque couche est testable séparément.

## ADR-005 : environnements dev et prod
- **Contexte** : en entreprise, le même code passe par plusieurs environnements.
- **Décision** : deux cibles dbt (`dev`, `prod`) écrivant dans des schémas distincts.
- **Conséquence** : promotion du code sans modification, uniquement par changement de cible.

## ADR-006 : données synthétiques
- **Contexte** : les données de mission (banque, industrie) sont confidentielles.
- **Décision** : jeu de données généré, aucun élément client.
- **Conséquence** : projet publiable en open source, conforme aux règles de sécurité des données.

## ADR-007 : travail par Merge Request
- **Contexte** : qualité et traçabilité des changements.
- **Décision** : pas de push direct sur `main` ; chaque évolution passe par une branche et une MR relue.
- **Conséquence** : historique lisible et revue de code systématique.
