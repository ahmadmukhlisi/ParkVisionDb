"""Export master.on_street_parking as NGSI-LD OnStreetParking entities (keyValues).

    python on_street_parking_to_ngsi_ld.py                      # print (dry run)
    python on_street_parking_to_ngsi_ld.py --out on_street_parking.json   # write a file
    python on_street_parking_to_ngsi_ld.py --broker http://localhost:1026   # upsert into Orion-LD

Links: refParkingZone -> ParkingZone
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "_common" / "code"))
from ngsi_export import Field, main  # noqa: E402

FIELDS = [
    Field("id", "id"),
    Field("name", "name"),
    Field("description", "description"),
    Field("pvStreetId", "street_id"),
    Field("refParkingZone", "ref_parking_zone"),
    Field("address.streetNr", "street_nr"),
    Field("address.streetAddress", "street_address"),
    Field("address.postalCode", "postal_code"),
    Field("address.addressLocality", "address_locality"),
    Field("address.district", "address_district"),
    Field("address.addressRegion", "address_region"),
    Field("address.addressCountry", "address_country"),
    Field("location", "location", geo=True),
    Field("allowedVehicleType", "allowed_vehicle_type"),
    Field("areBordersMarked", "are_borders_marked"),
    Field("totalSpotNumber", "total_spot_number"),
    Field("fourWheelerSlots.totalSlotNumber", "four_wheeler_total_slot_number"),
    Field("category", "category"),
    Field("averageSpotLength", "average_spot_length"),
    Field("averageSpotWidth", "average_spot_width"),
    Field("pvCamsInstalled", "lpr_cams_installed"),
    Field("occupancyDetectionType", "occupancy_detection_type"),
    Field("parkingMode", "parking_mode"),
    Field("parkingSiteId", "parking_site_id"),
    Field("owner", "owner"),
    Field("source", "source"),
    Field("dateCreated", "date_created"),
    Field("dateModified", "date_modified"),
]

if __name__ == "__main__":
    main("OnStreetParking", "master.on_street_parking", FIELDS, Path(__file__).resolve().parent.parent / "schema.json")
