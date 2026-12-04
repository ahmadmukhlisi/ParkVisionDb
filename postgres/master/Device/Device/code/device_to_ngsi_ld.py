"""Export master.device as NGSI-LD Device entities (keyValues).

    python device_to_ngsi_ld.py                      # print (dry run)
    python device_to_ngsi_ld.py --out device.json   # write a file
    python device_to_ngsi_ld.py --broker http://localhost:1026   # upsert into Orion-LD

Links: refParkingZone -> ParkingZone, refParkingSite -> OnStreetParking, refCouncil -> Council
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "_common" / "code"))
from ngsi_export import Field, main  # noqa: E402

FIELDS = [
    Field("id", "id"),
    Field("name", "name"),
    Field("description", "description"),
    Field("pvDeviceId", "device_id"),
    Field("pvDeviceKind", "device_kind"),
    Field("controlledProperty", "controlled_property"),
    Field("deviceCategory", "device_category"),
    Field("serialNumber", "serial_number"),
    Field("provider", "provider"),
    Field("location", "location", geo=True),
    Field("direction", "direction"),
    Field("pvMountingHeight", "mounting_height"),
    Field("refParkingZone", "ref_parking_zone"),
    Field("refParkingSite", "ref_parking_site"),
    Field("refCouncil", "ref_council"),
    Field("refDeviceModel", "ref_device_model"),
    Field("dateFirstUsed", "date_first_used"),
    Field("dateLastCalibration", "date_last_calibration"),
    Field("pvStatus", "status"),
    Field("pvDateRetired", "date_retired"),
    Field("owner", "owner"),
    Field("source", "source"),
    Field("dateCreated", "date_created"),
    Field("dateModified", "date_modified"),
]

if __name__ == "__main__":
    main("Device", "master.device", FIELDS, Path(__file__).resolve().parent.parent / "schema.json")
