"""Ingestion : génère un jeu de commandes (si absent) et le charge dans DuckDB (schéma raw)."""
import random
from datetime import date, timedelta
from pathlib import Path

import duckdb
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = ROOT / "data" / "raw"
DB_PATH = ROOT / "data" / "warehouse" / "elt.duckdb"
PRODUCTS = ["Compte courant", "Carte premium", "Assurance habitation", "Credit auto", "Livret epargne"]


def build_csv(path: Path, n: int = 5000) -> None:
    """Jeu de données synthétique et reproductible (seed fixe)."""
    rng = random.Random(42)
    rows = []
    for i in range(1, n + 1):
        rows.append({
            "order_id": i,
            "order_date": (date(2026, 1, 1) + timedelta(days=rng.randint(0, 330))).isoformat(),
            "customer_id": f"C{rng.randint(1, 800):04d}",
            "product": rng.choice(PRODUCTS),
            "amount": round(rng.uniform(5, 500), 2),
            "status": rng.choice(["completed"] * 8 + ["cancelled", "refunded"]),
        })
    pd.DataFrame(rows).to_csv(path, index=False)


def main() -> None:
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)

    csv_path = RAW_DIR / "orders.csv"
    if not csv_path.exists():
        build_csv(csv_path)

    df = pd.read_csv(csv_path)
    if df["order_id"].duplicated().any():
        raise ValueError("Doublons détectés sur order_id : ingestion interrompue.")

    with duckdb.connect(str(DB_PATH)) as con:
        con.execute("CREATE SCHEMA IF NOT EXISTS raw")
        con.register("df_orders", df)
        con.execute(
            "CREATE OR REPLACE TABLE raw.orders AS "
            "SELECT *, current_timestamp AS _loaded_at FROM df_orders"
        )
        n = con.execute("SELECT count(*) FROM raw.orders").fetchone()[0]

    print(f"{n} lignes chargées dans raw.orders ({DB_PATH})")


if __name__ == "__main__":
    main()
