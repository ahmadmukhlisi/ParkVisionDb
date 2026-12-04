"""Export master.camera as NGSI-LD Camera entities (keyValues).

    python camera_to_ngsi_ld.py                      # print (dry run)
    python camera_to_ngsi_ld.py --out camera.json   # write a file
    python camera_to_ngsi_ld.py --broker http://localhost:1026   # upsert into Orion-LD

Links: refDevice -> Device
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "_common" / "code"))
from ngsi_export import Field, main  # noqa: E402

FIELDS = [
    Field("id", "id"),
    Field("refDevice", "ref_device"),
    Field("cameraUsage", "camera_usage"),
    Field("cameraType", "camera_type"),
    Field("cameraOrientation", "camera_orientation"),
    Field("annotations", "annotations"),
    Field("source", "source"),
    Field("dateCreated", "date_created"),
    Field("dateModified", "date_modified"),
]

if __name__ == "__main__":
    main("Camera", "master.camera", FIELDS, Path(__file__).resolve().parent.parent / "schema.json")
