from src.config import PROCESSED_DIR, get_engine


def load_all(clean):
    PROCESSED_DIR.mkdir(parents=True, exist_ok=True)

    for table, df in clean.items():
        out_path = PROCESSED_DIR / f"{table}_clean.csv"
        df.to_csv(out_path, index=False)
        print(f"Saved {len(df):>4} rows to {out_path.name}")

    engine = get_engine()

    with engine.begin() as connection:
        for table, df in clean.items():
            df.to_sql(
                table,
                connection,
                if_exists="append",
                index=False,
                method="multi",
                chunksize=500,
            )
            print(f"Loaded {len(df):>4} rows into PostgreSQL table {table}")