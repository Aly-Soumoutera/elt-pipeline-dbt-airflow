FROM apache/airflow:2.10.3-python3.11

# Même version de DuckDB des deux côtés : la base écrite par l'ingestion
# doit pouvoir être lue par dbt.
ARG DUCKDB_VERSION=2.0.1
ARG DBT_DUCKDB_VERSION=1.11.1

# 1) DuckDB dans l'environnement Airflow (pour l'ingestion Python)
RUN pip install --no-cache-dir --default-timeout=300 --retries 10 \
    "duckdb==${DUCKDB_VERSION}"

# 2) dbt dans un environnement séparé : aucun conflit avec Airflow
RUN python -m venv /home/airflow/dbt_venv && \
    /home/airflow/dbt_venv/bin/pip install --no-cache-dir \
      --default-timeout=300 --retries 10 \
      "duckdb==${DUCKDB_VERSION}" "dbt-duckdb==${DBT_DUCKDB_VERSION}"

# 3) Rendre la commande "dbt" disponible partout
USER root
RUN ln -s /home/airflow/dbt_venv/bin/dbt /usr/local/bin/dbt
USER airflow
