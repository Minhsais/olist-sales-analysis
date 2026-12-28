# run_all.py: rebuilds olist.duckdb by running sql/*.sql in name order
import sys
import os
import time
from pathlib import Path
import duckdb

ROOT = Path(__file__).resolve().parent   # project folder, wherever you run from
DB_PATH = ROOT / "olist.duckdb"
SQL_DIR = ROOT / "sql"

def main():
    os.chdir(ROOT) 
    # 1. Find the SQL files: only directly in sql/, so sql/checks/ is skipped
    sql_files = sorted(SQL_DIR.glob("*.sql"))
    if not sql_files:
        print(f"No .sql files found in {SQL_DIR}")
        sys.exit(1)

    # 2. Open (or create) the database file
    con = duckdb.connect(str(DB_PATH))

    # 3. Run each file in order
    for path in sql_files:
        print(f"Running {path.name} ...", end=" ", flush=True)
        sql_text = path.read_text()
        start = time.perf_counter()

        # 4. Stop at the first failing file: later files depend on earlier ones
        try:
            con.execute(sql_text)   # DuckDB runs every statement in the text
        except Exception as e:
            print("FAILED")
            print(f"\nError in {path.name}:\n{e}")
            con.close()
            sys.exit(1)

        elapsed = time.perf_counter() - start
        print(f"ok ({elapsed:.2f} s)")

    # 5. Clean up and report
    con.close()
    print(f"Done: {len(sql_files)} files")


if __name__ == "__main__":
    main()