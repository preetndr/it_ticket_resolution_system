import sqlite3
import pandas as pd
from src.config import CSV_PATH, DB_PATH


def load_data_to_sqlite():
    conn = sqlite3.connect(DB_PATH)

    rows_loaded = 0
    try:
        for i, chunk in enumerate(pd.read_csv(CSV_PATH, chunksize=200000)):
            chunk.to_sql(
                "tickets",
                conn,
                if_exists="replace" if i == 0 else "append",
                index=False,
            )
            rows_loaded += len(chunk)
            print(f"Loaded chunk {i} ({rows_loaded:,} rows so far)")

        print(f"{rows_loaded} rows saved to {DB_PATH}")
    finally:
        conn.close()


if __name__ == "__main__":
    load_data_to_sqlite()
