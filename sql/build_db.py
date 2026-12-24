#!/usr/bin/env python3
"""Build the practice database from schema.sql and data/*.csv.

python sql/build_db.py                       writes sql/practice.sqlite
python sql/build_db.py --out my.sqlite       writes another file
python sql/build_db.py --run solution.sql    builds in memory and prints the result of one query

Python 3.10 or later, standard library only. An empty CSV field becomes NULL.
"""
import argparse
import csv
import sqlite3
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent


def build(target=":memory:"):
    con = sqlite3.connect(target)
    con.executescript((HERE / "schema.sql").read_text(encoding="utf-8"))
    tables = [r[0] for r in con.execute(
        "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY rowid")]
    for table in tables:
        with open(HERE / "data" / f"{table}.csv", newline="", encoding="utf-8") as f:
            rows = csv.reader(f)
            columns = next(rows)
            marks = ", ".join("?" * len(columns))
            # column affinity of the schema turns "12550" into an integer
            con.executemany(
                f"INSERT INTO {table} ({', '.join(columns)}) VALUES ({marks})",
                ([v if v != "" else None for v in row] for row in rows))
    con.commit()
    return con


def main():
    p = argparse.ArgumentParser(description="Build the practice database")
    p.add_argument("--out", default=str(HERE / "practice.sqlite"))
    p.add_argument("--run", metavar="FILE.sql")
    a = p.parse_args()
    if a.run:
        cur = build().execute(Path(a.run).read_text(encoding="utf-8"))
        print("\t".join(d[0] for d in cur.description))
        for row in cur:
            print("\t".join("" if v is None else str(v) for v in row))
        return
    out = Path(a.out)
    if out.exists():
        sys.exit(f"{out} exists already: delete it or choose another name with --out")
    con = build(str(out))
    n = con.execute("SELECT COUNT(*) FROM authorisations").fetchone()[0]
    con.close()
    print(f"{out}: {n} authorisations")


if __name__ == "__main__":
    main()
