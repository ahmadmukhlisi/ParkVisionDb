"""Export master.council as NGSI-LD Council entities (keyValues).

    python council_to_ngsi_ld.py                      # print (dry run)
    python council_to_ngsi_ld.py --out council.json   # write a file
    python council_to_ngsi_ld.py --broker http://localhost:1026   # upsert into Orion-LD

Council is the top of the chain: it has no parent. Children point to it via refCouncil.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "_common" / "code"))
from ngsi_export import Field, main  # noqa: E402

FIELDS = [
    Field("id", "id"),
    Field("name", "name"),
    Field("description", "description"),
    Field("pvCouncilId", "council_id"),
    Field("address.addressLocality", "address_locality"),
    Field("address.district", "address_district"),
    Field("address.addressRegion", "address_region"),
    Field("address.addressCountry", "address_country"),
    Field("url", "url"),
    Field("pvParkingVendor", "parking_vendor"),
    Field("pvTimeZone", "time_zone"),
    Field("pvOperatingHours", "operating_hours"),
    Field("pvStatus", "status"),
    Field("pvDateOnboarded", "date_onboarded"),
    Field("source", "source"),
    Field("dateCreated", "date_created"),
    Field("dateModified", "date_modified"),
]

if __name__ == "__main__":
    main("Council", "master.council", FIELDS, Path(__file__).resolve().parent.parent / "schema.json")
