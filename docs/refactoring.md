# Refactoring : procédure stockée → dbt

Exemple synthétique illustrant une démarche appliquée en mission :
remplacer une procédure stockée monolithique par des modèles dbt
testés et documentés.

## Avant : `legacy/sp_load_daily_revenue.sql`

- Une seule procédure mélange nettoyage, filtrage et agrégation.
- Rechargement complet (`TRUNCATE` + `INSERT`) sans contrôle.
- Aucun test : doublons, valeurs nulles ou statuts inattendus passent.
- Pas de documentation ni de lignage : difficile à maintenir et à auditer.

## Après : modèles dbt

| Couche | Modèle | Rôle |
|---|---|---|
| Source | `raw.orders` | Données brutes chargées par `ingestion/ingest.py` |
| Staging | `stg_orders` (vue) | Typage, nettoyage, normalisation du statut |
| Marts | `fct_daily_revenue` (table) | Chiffre d'affaires quotidien des commandes finalisées |

## Ce que le refactoring apporte

| Critère | Procédure stockée | dbt |
|---|---|---|
| Lisibilité | Une requête monolithique | Une responsabilité par modèle |
| Qualité | Aucun test | 8 tests automatisés (unicité, non-nullité, valeurs autorisées, CA positif) |
| Documentation | Absente | Descriptions dans `schema.yml`, `dbt docs generate` |
| Lignage | Implicite | Graphe de dépendances généré par dbt |
| Environnements | Code dupliqué ou modifié à la main | Cibles `dev` et `prod` dans `profiles.yml` |
| Déploiement | Manuel | CI GitLab + orchestration Airflow |

## Vérifier soi-même

```bash
make dbt-dev     # construit et teste en dev
make dbt-prod    # même code, cible prod
```
