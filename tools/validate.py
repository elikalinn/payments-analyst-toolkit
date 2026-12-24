#!/usr/bin/env python3
"""Check the files of this repository. Runs in the pull request check and on your computer.

python tools/validate.py

Checks: file size, CSV structure, JSON and XML syntax, Office archives, links between
Markdown files, and every SQL solution against its expected result.
Python 3.10 or later, standard library only (YAML files are read if PyYAML is installed).
"""
import csv
import importlib.util
import json
import re
import sqlite3
import sys
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[1]
MAX_BYTES = 10 * 1024 * 1024
XML_TYPES = {".xml", ".xsd", ".svg", ".drawio", ".bpmn"}
BPMN = "{http://www.omg.org/spec/BPMN/20100524/MODEL}"
BPMNDI = "{http://www.omg.org/spec/BPMN/20100524/DI}"
problems = []
counts = {}


def bad(path, text):
    problems.append(f"{path.relative_to(ROOT).as_posix()}: {text}")


def count(kind):
    counts[kind] = counts.get(kind, 0) + 1


def files():
    for p in sorted(ROOT.rglob("*")):
        if p.is_file() and not {".git", "__pycache__"} & set(p.relative_to(ROOT).parts):
            yield p


def check_csv(p):
    try:
        with open(p, newline="", encoding="utf-8") as f:
            rows = list(csv.reader(f, strict=True))
    except (UnicodeDecodeError, csv.Error) as e:
        return bad(p, f"cannot be read as CSV in UTF-8: {e}")
    if len(rows) < 2:
        return bad(p, "no data rows")
    head = rows[0]
    if any(not h.strip() for h in head):
        bad(p, "a column has no name")
    # Jira expects one "Labels" column per label
    twice = {h for h in head if head.count(h) > 1} - {"Labels"}
    if twice:
        bad(p, f"column names used twice: {sorted(twice)}")
    for n, row in enumerate(rows[1:], 2):
        if len(row) != len(head):
            return bad(p, f"record {n} has {len(row)} fields, the header has {len(head)}")
    count("CSV")


def check_json(p):
    try:
        data = json.loads(p.read_text(encoding="utf-8"))
    except ValueError as e:
        return bad(p, f"not valid JSON: {e}")
    if "postman_collection" in p.name and "info" not in data:
        bad(p, "no info block: not a Postman collection")
    count("JSON")


def check_yaml(p):
    try:
        import yaml
    except ImportError:
        return count("YAML skipped, PyYAML is not installed")
    try:
        yaml.safe_load(p.read_text(encoding="utf-8"))
    except yaml.YAMLError as e:
        return bad(p, f"not valid YAML: {e}")
    count("YAML")


def check_xml(p):
    try:
        root = ET.parse(p).getroot()
    except ET.ParseError as e:
        return bad(p, f"not well-formed XML: {e}")
    if p.suffix == ".drawio" and root.tag != "mxfile":
        bad(p, "the root element is not mxfile")
    if p.suffix == ".bpmn":
        if root.tag != BPMN + "definitions":
            bad(p, "the root element is not BPMN 2.0 definitions")
        elif root.find(BPMNDI + "BPMNDiagram") is None:
            bad(p, "no diagram part: editors would show an empty page")
        ids = [e.get("id") for e in root.iter() if e.get("id")]
        if len(ids) != len(set(ids)):
            bad(p, "an id is used twice")
    count("XML")


def check_office(p):
    try:
        with zipfile.ZipFile(p) as z:
            broken = z.testzip()
            if broken:
                return bad(p, f"damaged part {broken}")
            if "[Content_Types].xml" not in z.namelist():
                return bad(p, "not an Office file")
            for n in z.namelist():
                if n.endswith((".xml", ".rels")):
                    ET.fromstring(z.read(n))
    except (zipfile.BadZipFile, ET.ParseError) as e:
        return bad(p, f"cannot be opened: {e}")
    count("Office")


def check_links(p):
    text = re.sub(r"```.*?```", "", p.read_text(encoding="utf-8"), flags=re.S)
    text = re.sub(r"`[^`\n]*`(?!\])", "", text)
    for target in re.findall(r"\]\(([^)\s]+)\)", text):
        if re.match(r"[a-z]+:", target) or target.startswith("#") or "issues/new" in target:
            continue
        if not (p.parent / unquote(target.split("#")[0])).exists():
            bad(p, f"link to a missing file: {target}")
    count("Markdown")


def same(got, want):
    if isinstance(got, (int, float)) and not isinstance(want, str):
        return abs(got - want) < 1e-9
    return str(got) == str(want)


def check_sql():
    folder = ROOT / "sql"
    spec = importlib.util.spec_from_file_location("build_db", folder / "build_db.py")
    build_db = importlib.util.module_from_spec(spec)
    sys.dont_write_bytecode = True
    spec.loader.exec_module(build_db)
    try:
        con = build_db.build()
    except (sqlite3.Error, OSError) as e:
        return problems.append(f"sql: the database cannot be built from the CSV files: {e}")
    if con.execute("PRAGMA foreign_key_check").fetchone():
        problems.append("sql/data: a row points to a record that does not exist")
    ready = sqlite3.connect((folder / "payments-sql-practice.sqlite").as_uri() + "?mode=ro", uri=True)
    for (table,) in con.execute("SELECT name FROM sqlite_master WHERE type = 'table'").fetchall():
        query = f"SELECT * FROM {table} ORDER BY 1, 2"
        if con.execute(query).fetchall() != ready.execute(query).fetchall():
            problems.append(f"sql: table {table} differs between the CSV file and the ready database")
        count("SQL tables")
    expected = json.loads((folder / "solutions" / "expected.json").read_text(encoding="utf-8"))
    solutions = {p.name: p for p in (folder / "solutions").glob("*.sql")}
    for name in sorted(set(expected) ^ set(solutions)):
        problems.append(f"sql/solutions/{name}: solution and expected.json do not match")
    for name in sorted(set(expected) & set(solutions)):
        p, want = solutions[name], expected[name]
        try:
            cur = con.execute(p.read_text(encoding="utf-8"))
            columns, rows = [d[0] for d in cur.description], cur.fetchall()
        except sqlite3.Error as e:
            bad(p, f"does not run: {e}")
            continue
        if columns != want["columns"]:
            bad(p, f"columns {columns}, expected {want['columns']}")
        elif len(rows) != want["rows"]:
            bad(p, f"{len(rows)} rows, expected {want['rows']}")
        elif not same(rows[0][columns.index(want["check"])], want["value"]):
            bad(p, f"first row, {want['check']} = {rows[0][columns.index(want['check'])]}, expected {want['value']}")
        count("SQL solutions")


CHECKS = {".csv": check_csv, ".json": check_json, ".yml": check_yaml, ".yaml": check_yaml,
          ".xlsx": check_office, ".docx": check_office, ".md": check_links}


def main():
    for p in files():
        if p.stat().st_size > MAX_BYTES:
            bad(p, f"larger than {MAX_BYTES // 1024 // 1024} MB")
        if p.suffix in XML_TYPES:
            check_xml(p)
        elif p.suffix in CHECKS:
            CHECKS[p.suffix](p)
    check_sql()
    print("Checked: " + ", ".join(f"{k} {v}" for k, v in sorted(counts.items())))
    for text in problems:
        print("PROBLEM " + text)
    print(f"{len(problems)} problems" if problems else "No problems found")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
