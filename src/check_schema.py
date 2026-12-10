import pandas as pd
from sqlalchemy import inspect

from src.config import RAW_DIR, get_engine
from src.extract import TABLES


def main():
    engine = get_engine()
    inspector = inspect(engine)

    for table in TABLES:
        csv_columns = list(pd.read_csv(RAW_DIR / f"{table}.csv", nrows=0).columns)
        db_columns = {col["name"] for col in inspector.get_columns(table)}

        missing = [col for col in csv_columns if col not in db_columns]
        if missing:
            print(f"{table:<28} missing: {missing}")
        else:
            print(f"{table:<28} OK")


if __name__ == "__main__":
    main()