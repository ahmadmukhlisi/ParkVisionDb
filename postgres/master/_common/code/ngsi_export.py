"""Shared NGSI-LD export for master entities.

Each entity's code/<entity>_to_ngsi_ld.py lists its fields (SDM name -> column) and calls main().
Reads master.<table> from Postgres (PGHOST, PGPORT, PGDATABASE, PGUSER, PGPASSWORD),
builds NGSI-LD keyValues entities, checks them against the entity's schema.json, then
prints them, writes them to a file (--out) or upserts them into a broker (--broker).
"""
import argparse
import json
import logging
import sys
from dataclasses import dataclass
from datetime import date, datetime
from decimal import Decimal
from pathlib import Path

import psycopg
import requests
from jsonschema import Draft202012Validator
from psycopg import sql
from psycopg.rows import dict_row

DATA_PROVIDER = "SENA ParkVision"
# No published @context for PV entities yet: the NGSI-LD core context is used,
# so attribute names without an SDM context expand to the broker's default vocabulary.
CORE_CONTEXT = "https://uri.etsi.org/ngsi-ld/v1/ngsi-ld-core-context.jsonld"


def get_logger(name: str) -> logging.Logger:
    logger = logging.getLogger(name)
    if not logger.handlers:
        logger.setLevel(logging.INFO)
        handler = logging.StreamHandler(sys.stdout)
        handler.setFormatter(logging.Formatter("%(asctime)s - %(levelname)s - %(message)s", datefmt="%Y-%m-%d %H:%M:%S"))
        logger.addHandler(handler)
    return logger


@dataclass(frozen=True)
class Field:
    sdm: str            # NGSI-LD / SDM attribute name; dots = nested object (address.addressLocality)
    column: str         # column in master.<table>
    geo: bool = False   # PostGIS geometry -> GeoJSON


def _plain(value):
    if isinstance(value, datetime):
        return value.isoformat().replace("+00:00", "Z")
    if isinstance(value, date):
        return value.isoformat()
    if isinstance(value, Decimal):
        return float(value)
    return value


def fetch(table: str, fields: list[Field], order_by: str = "id") -> list[dict]:
    schema, name = table.split(".")
    cols = [
        sql.SQL("ST_AsGeoJSON({c})::jsonb AS {c}").format(c=sql.Identifier(f.column)) if f.geo
        else sql.Identifier(f.column)
        for f in fields
    ]
    query = sql.SQL("SELECT {cols} FROM {tbl} ORDER BY {order}").format(
        cols=sql.SQL(", ").join(cols), tbl=sql.Identifier(schema, name), order=sql.Identifier(order_by))
    with psycopg.connect(row_factory=dict_row) as conn, conn.cursor() as cur:
        cur.execute(query)
        return cur.fetchall()


def to_entity(entity_type: str, row: dict, fields: list[Field]) -> dict:
    entity: dict = {"id": row["id"], "type": entity_type}
    for f in fields:
        if f.sdm == "id":
            continue
        value = _plain(row[f.column])
        if value is None:
            continue                       # NGSI-LD has no null attributes
        target, *path = f.sdm.split(".")
        if path:
            entity.setdefault(target, {})[path[0]] = value
        else:
            entity[target] = value
    entity["dataProvider"] = DATA_PROVIDER
    return entity


def validate(entities: list[dict], schema_path: Path, logger: logging.Logger) -> None:
    validator = Draft202012Validator(json.loads(schema_path.read_text()))
    problems = [f"{e.get('id')}: {err.message}" for e in entities for err in validator.iter_errors(e)]
    for p in problems:
        logger.error("Schema check failed - %s", p)
    if problems:
        raise SystemExit(1)


def upsert(broker: str, entities: list[dict], logger: logging.Logger) -> None:
    if not entities:
        logger.info("Nothing to upsert")
        return
    url = f"{broker.rstrip('/')}/ngsi-ld/v1/entityOperations/upsert"
    headers = {
        "Content-Type": "application/json",
        "Link": f'<{CORE_CONTEXT}>; rel="http://www.w3.org/ns/json-ld#context"; type="application/ld+json"',
    }
    resp = requests.post(url, params={"options": "update"}, headers=headers, data=json.dumps(entities), timeout=30)
    if resp.status_code not in (201, 204, 207):
        logger.error("Broker returned %s: %s", resp.status_code, resp.text)
        raise SystemExit(1)
    if resp.status_code == 207:
        logger.warning("Partial success: %s", resp.text)
    logger.info("Upserted %d entities into %s (HTTP %s)", len(entities), broker, resp.status_code)


def main(entity_type: str, table: str, fields: list[Field], schema_path: Path) -> None:
    logger = get_logger(f"{entity_type}_to_ngsi_ld")
    parser = argparse.ArgumentParser(description=f"Export {table} as NGSI-LD {entity_type} entities (keyValues).")
    parser.add_argument("--broker", help="NGSI-LD broker base URL, e.g. http://localhost:1026")
    parser.add_argument("--out", help="Write the entities to this JSON file")
    args = parser.parse_args()

    rows = fetch(table, fields)
    entities = [to_entity(entity_type, r, fields) for r in rows]
    logger.info("Read %d row(s) from %s", len(entities), table)
    validate(entities, schema_path, logger)

    if args.out:
        Path(args.out).write_text(json.dumps(entities, indent=2, ensure_ascii=False))
        logger.info("Wrote %s", args.out)
    if args.broker:
        upsert(args.broker, entities, logger)
    if not args.out and not args.broker:
        print(json.dumps(entities, indent=2, ensure_ascii=False))
