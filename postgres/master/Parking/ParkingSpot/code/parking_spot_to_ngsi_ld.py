"""Export master.parking_spot as NGSI-LD ParkingSpot entities (keyValues).

    python parking_spot_to_ngsi_ld.py                      # print (dry run)
    python parking_spot_to_ngsi_ld.py --out parking_spot.json   # write a file
    python parking_spot_to_ngsi_ld.py --broker http://localhost:1026   # upsert into Orion-LD

Links: refParkingSite -> OnStreetParking, refDevice -> Device
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "_common" / "code"))
from ngsi_export import Field, main  # noqa: E402

FIELDS = [
    Field("id", "id"),
    Field("name", "name"),
    Field("description", "description"),
    Field("pvParkingSpotId", "spot_id"),
    Field("refParkingSite", "ref_parking_site"),
    Field("refDevice", "ref_device"),
    Field("category", "category"),
    Field("location", "location", geo=True),
    Field("length", "length"),
    Field("width", "width"),
    Field("color", "color"),
    Field("image", "image"),
    Field("annotations", "annotations"),
    Field("owner", "owner"),
    Field("source", "source"),
    Field("dateCreated", "date_created"),
    Field("dateModified", "date_modified"),
]

if __name__ == "__main__":
    main("ParkingSpot", "master.parking_spot", FIELDS, Path(__file__).resolve().parent.parent / "schema.json")
