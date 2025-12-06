# database.py
from sqlalchemy import create_engine, text
import pandas as pd

DATABASE_URL = "postgresql+psycopg2://postgres:1221@localhost:5432/smart_travel_dev"

engine = create_engine(DATABASE_URL)

def fetch_table(table_name: str):
    """Fetch a full table as DataFrame."""
    with engine.connect() as conn:
        result = conn.execute(text(f"SELECT * FROM {table_name}"))
        df = pd.DataFrame(result.fetchall(), columns=result.keys())
    return df
