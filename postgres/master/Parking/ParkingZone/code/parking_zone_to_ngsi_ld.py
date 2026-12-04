"""Export master.parking_zone as NGSI-LD ParkingZone entities (keyValues).

    python parking_zone_to_ngsi_ld.py                      # print (dry run)
    python parking_zone_to_ngsi_ld.py --out parking_zone.json   # write a file
    python parking_zone_to_ngsi_ld.py --broker http://localhost:1026   # upsert into Orion-LD

Links: refCouncil -> Council
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "_common" / "code"))
from ngsi_export import Field, main  # noqa: E402

FIELDS = [
    Field("id", "id"),
    Field("name", "name"),
    Field("description", "description"),
    Field("pvZoneId", "zone_id"),
    Field("refCouncil", "ref_council"),
    Field("address.addressLocality", "address_locality"),
    Field("address.district", "address_district"),
    Field("address.addressRegion", "address_region"),
    Field("address.addressCountry", "address_country"),
    Field("location", "location", geo=True),
    Field("allowedVehicleType", "allowed_vehicle_type"),
    Field("totalSpotNumber", "total_spot_number"),
    Field("acceptedPaymentMethod", "accepted_payment_method"),
    Field("occupancyDetectionType", "occupancy_detection_type"),
    Field("chargeType", "charge_type"),
    Field("category", "category"),
    Field("owner", "owner"),
    Field("source", "source"),
    Field("dateCreated", "date_created"),
    Field("dateModified", "date_modified"),
]

if __name__ == "__main__":
    main("ParkingZone", "master.parking_zone", FIELDS, Path(__file__).resolve().parent.parent / "schema.json")
