from pathlib import Path

SEED = 42

ROOT = Path(__file__).parent.parent

DATA_DIR = ROOT / "data"
CSV_PATH = DATA_DIR / "tickets.csv"
DB_PATH = DATA_DIR / "tickets.db"
SQL_DIR = ROOT / "sql"
