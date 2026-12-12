"""DAG Airflow : ingestion Python puis dbt build (modèles + tests)."""
from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator

PROJECT_DIR = "/opt/airflow/project"

default_args = {
    "owner": "aly",
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}

with DAG(
    dag_id="elt_pipeline",
    start_date=datetime(2026, 1, 1),
    schedule="@daily",
    catchup=False,
    default_args=default_args,
    tags=["elt", "dbt", "duckdb"],
) as dag:
    ingest = BashOperator(
        task_id="ingest_raw",
        bash_command=f"python {PROJECT_DIR}/ingestion/ingest.py",
    )
    dbt_build = BashOperator(
        task_id="dbt_build",
        bash_command=f"cd {PROJECT_DIR}/dbt_elt && dbt build --profiles-dir .",
    )

    ingest >> dbt_build
