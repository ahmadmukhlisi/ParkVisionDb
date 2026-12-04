# ParkVision master data

One folder per entity, grouped like FIWARE Smart Data Models (Organization / Parking / Device).
Field names follow SDM (CC BY 4.0) in snake_case; PV-only fields start with `pv` in NGSI-LD.

## How the entities connect
Every child stores the URN of its parent in a `ref_*` column (a foreign key).

```
Council ──< ParkingZone ──< OnStreetParking ──< ParkingGroup
   │             │                 │
   │             │                 └──< ParkingSpot >── Device
   └─────────────┴─────────────────────────────< Device ──1:1── Camera
                       (a device links to exactly ONE of zone / street / council)
```

| Child | Column | Parent |
|---|---|---|
| ParkingZone | ref_council | Council |
| OnStreetParking | ref_parking_zone | ParkingZone |
| ParkingGroup | ref_parking_site | OnStreetParking |
| ParkingSpot | ref_parking_site | OnStreetParking |
| ParkingSpot | ref_device | Device |
| Device | ref_parking_zone / ref_parking_site / ref_council (one) | ParkingZone / OnStreetParking / Council |
| Camera | ref_device (1:1) | Device |

The database also checks that a child and its parent belong to the same council
(the council is the first part of every code: `MBSJ-...`).

## Folder layout (per entity)
```
<Domain>/<Entity>/
  schema.sql        the table, its rules, triggers, indexes
  schema.json       JSON Schema of the NGSI-LD keyValues form
  model.yaml        readable summary: SDM name <-> column, parents, children
  data/             seed.sql (real rows) or sample.sql (dev only), example-keyvalues.json
  code/             <entity>_to_ngsi_ld.py - export to JSON or upsert into Orion-LD
_common/            shared types and functions (00_...), cross-entity views (99_...), export module
```

## Build and load
```bash
./build.sh                      # -> dist/20_master_schema.sql, 30_master_seed.sql, 40_master_sample.sql
psql -f dist/20_master_schema.sql
psql -f dist/30_master_seed.sql
psql -f dist/40_master_sample.sql   # dev only
```
`./build.sh <folder>` writes into another folder, e.g. a Docker `docker-entrypoint-initdb.d` mount.
Run order is in `deploy_order.txt`: parents before children. Add new entities there.

## Export to NGSI-LD
```bash
pip install -r _common/code/requirements.txt
export PGHOST=... PGPORT=... PGDATABASE=... PGUSER=... PGPASSWORD=...
python Parking/ParkingZone/code/parking_zone_to_ngsi_ld.py                       # print
python Parking/ParkingZone/code/parking_zone_to_ngsi_ld.py --broker http://localhost:1026
```
Export parents before children (Council, ParkingZone, OnStreetParking, ...), same as deploy_order.txt.

## Useful views
- `master.v_location_hierarchy` - council -> zone -> street -> group / bay on one row
- `master.v_device_council` - every device with the council it serves
- `master.dq_issues` - data-quality findings (empty = clean)
