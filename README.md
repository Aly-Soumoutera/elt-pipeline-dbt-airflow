# Pipeline ELT : Python · dbt · Airflow · DuckDB

Pipeline de données de bout en bout : ingestion en Python, transformations
et tests de qualité avec dbt, orchestration avec Airflow, CI sur GitLab.

## Contexte
Ce projet reproduit, sur des **données synthétiques**, une architecture ELT
mise en œuvre en environnement bancaire : migration de procédures stockées
vers dbt, tests de qualité automatisés et orchestration Airflow. Les données
et le code d'origine étant confidentiels, aucun élément client n'est utilisé ici.

- Refactoring avant/après : [docs/refactoring.md](docs/refactoring.md)
- Décisions d'architecture : [docs/decisions.md](docs/decisions.md)
- Environnements dbt : `dev` (par défaut) et `prod` (`make dbt-dev`, `make dbt-prod`)

## Architecture

```
 CSV (données synthétiques)
        │  ingestion/ingest.py  (Python, pandas, contrôle des doublons)
        ▼
 DuckDB  ── schéma raw ──►  dbt staging (vues)  ──►  dbt marts (tables)
                stg_orders              fct_daily_revenue
        ▲
        └── orchestré par Airflow (DAG elt_pipeline : ingest_raw >> dbt_build)
```

## Stack
| Rôle | Outil |
|---|---|
| Ingestion | Python, pandas |
| Entrepôt | DuckDB |
| Transformation et tests | dbt (dbt-duckdb) |
| Orchestration | Apache Airflow 2.10 (Docker) |
| CI/CD | GitLab CI auto-hébergé + miroir vers GitHub |

## Lancer le projet

### Option 1 : en local, sans Airflow
```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python ingestion/ingest.py
cd dbt_elt && dbt build --profiles-dir .
```

### Option 2 : avec Airflow (Docker)
```bash
docker compose build      # première fois seulement
docker compose up -d
# attendre 2 à 4 minutes que le webserver démarre
docker exec airflow_elt cat /opt/airflow/standalone_admin_password.txt
```
Ouvre http://localhost:8080 (utilisateur `admin`), active le DAG `elt_pipeline` et lance-le.

## Qualité des données
- Tests dbt : unicité et non-nullité des clés, valeurs autorisées du statut.
- Test métier : aucun chiffre d'affaires journalier négatif.
- La CI GitLab lance `ruff` puis `dbt build` à chaque push.

## Résultats

![DAG Airflow](docs/dag_graph.png)

- Lignes traitées : 5 000 commandes ingérées dans DuckDB
- Durée du pipeline complet : environ 22 secondes (dont 1,5 s de transformations dbt)
- Tests dbt passés : 8 / 8 (2 modèles construits, 0 erreur)

## Auteur
Aly Soumoutera, Data Engineer · [LinkedIn](https://www.linkedin.com/in/aly-soumoutera-b11638252)
