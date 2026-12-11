import sqlite3
import pandas as pd
from src.config import CSV_PATH, DB_PATH


def create_indexes():
    conn = sqlite3.connect(DB_PATH)
    try:
        print("Building indexes for fast queries...")
        conn.execute("CREATE INDEX IF NOT EXISTS ix_created ON tickets (created_at)")
        conn.execute("CREATE INDEX IF NOT EXISTS ix_priority ON tickets (priority)")
        conn.execute("CREATE INDEX IF NOT EXISTS ix_category ON tickets (category)")
        conn.execute("CREATE INDEX IF NOT EXISTS ix_team ON tickets (assigned_team)")
        conn.commit()
        print("Indexes created!")
    finally:
        conn.close()


def load_data_to_sqlite():
    conn = sqlite3.connect(DB_PATH)

    rows_loaded = 0
    try:
        for i, chunk in enumerate(pd.read_csv(CSV_PATH, chunksize=200000), start=1):
            chunk.to_sql(
                "tickets",
                conn,
                if_exists="replace" if i == 1 else "append",
                index=False,
            )
            rows_loaded += len(chunk)
            print(f"Loaded Chunk {i} ({rows_loaded:,} rows so far)")

        print(f"{rows_loaded} rows saved to {DB_PATH}")

    finally:
        conn.close()
        create_indexes()


if __name__ == "__main__":
    load_data_to_sqlite()
