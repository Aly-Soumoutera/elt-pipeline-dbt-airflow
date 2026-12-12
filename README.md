# Pipeline ELT : Python · dbt · Airflow · DuckDB

Pipeline de données de bout en bout : ingestion en Python, transformations
et tests de qualité avec dbt, orchestration avec Airflow, CI sur GitLab.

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
docker compose up -d
docker exec airflow_elt cat /opt/airflow/standalone_admin_password.txt
```
Ouvre http://localhost:8080 (utilisateur `admin`), active le DAG `elt_pipeline` et lance-le.

## Qualité des données
- Tests dbt : unicité et non-nullité des clés, valeurs autorisées du statut.
- Test métier : aucun chiffre d'affaires journalier négatif.
- La CI GitLab lance `ruff` puis `dbt build` à chaque push.

## Résultats
- Lignes traitées : [X]
- Durée du pipeline complet : [X] secondes
- Tests dbt passés : [X] / [X]

## Auteur
Aly Soumoutera, Data Engineer · [LinkedIn](https://www.linkedin.com/in/aly-soumoutera-b11638252)
