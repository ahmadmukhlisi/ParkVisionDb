"""Export master.parking_group as NGSI-LD ParkingGroup entities (keyValues).

    python parking_group_to_ngsi_ld.py                      # print (dry run)
    python parking_group_to_ngsi_ld.py --out parking_group.json   # write a file
    python parking_group_to_ngsi_ld.py --broker http://localhost:1026   # upsert into Orion-LD

Links: refParkingSite -> OnStreetParking
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "_common" / "code"))
from ngsi_export import Field, main  # noqa: E402

FIELDS = [
    Field("id", "id"),
    Field("name", "name"),
    Field("description", "description"),
    Field("pvGroupId", "group_id"),
    Field("refParkingSite", "ref_parking_site"),
    Field("allowedVehicleType", "allowed_vehicle_type"),
    Field("areBordersMarked", "are_borders_marked"),
    Field("totalSpotNumber", "total_spot_number"),
    Field("category", "category"),
    Field("averageSpotLength", "average_spot_length"),
    Field("averageSpotWidth", "average_spot_width"),
    Field("maximumAllowedHeight", "maximum_allowed_height"),
    Field("maximumAllowedWidth", "maximum_allowed_width"),
    Field("maximumParkingDuration", "maximum_parking_duration"),
    Field("location", "location", geo=True),
    Field("occupancyDetectionType", "occupancy_detection_type"),
    Field("chargeType", "charge_type"),
    Field("parkingMode", "parking_mode"),
    Field("owner", "owner"),
    Field("source", "source"),
    Field("dateCreated", "date_created"),
    Field("dateModified", "date_modified"),
]

if __name__ == "__main__":
    main("ParkingGroup", "master.parking_group", FIELDS, Path(__file__).resolve().parent.parent / "schema.json")
