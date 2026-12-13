.PHONY: help build up down logs password ingest dbt-dev dbt-prod docs pipeline

help: ## Affiche cette aide
	@grep -E "^[a-z-]+:.*## " Makefile | sed "s/:.*## /\t/"

build: ## Construit l'image Docker (première fois)
	docker compose build

up: ## Démarre Airflow
	docker compose up -d

down: ## Arrête Airflow
	docker compose down

logs: ## Affiche les logs d'Airflow
	docker compose logs -f airflow

password: ## Affiche le mot de passe admin d'Airflow
	@docker exec airflow_elt cat /opt/airflow/standalone_admin_password.txt; echo

ingest: ## Lance l'ingestion Python
	docker exec airflow_elt python /opt/airflow/project/ingestion/ingest.py

dbt-dev: ## dbt build sur la cible dev
	docker exec airflow_elt bash -c "cd /opt/airflow/project/dbt_elt && dbt build --profiles-dir . --target dev"

dbt-prod: ## dbt build sur la cible prod
	docker exec airflow_elt bash -c "cd /opt/airflow/project/dbt_elt && dbt build --profiles-dir . --target prod"

docs: ## Génère la documentation dbt
	docker exec airflow_elt bash -c "cd /opt/airflow/project/dbt_elt && dbt docs generate --profiles-dir ."

pipeline: ingest dbt-dev ## Ingestion puis dbt en dev
