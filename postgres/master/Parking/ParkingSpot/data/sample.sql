-- DEV ONLY - example bays (needs OnStreetParking + Device samples).
INSERT INTO master.parking_spot (spot_id, ref_parking_site, ref_device, name, location, source)
VALUES ('MPKU-JLN-KENANGA-29-11-B001', 'urn:ngsi-ld:OnStreetParking:MPKU-JLN-KENANGA-29-11', 'urn:ngsi-ld:Device:MPKU-CAM-001', 'BAY-001',
        ST_SetSRID(ST_MakePoint(103.6030, 1.6525), 4326), 'camera config'),
       ('MPKU-JLN-KENANGA-29-11-B002', 'urn:ngsi-ld:OnStreetParking:MPKU-JLN-KENANGA-29-11', 'urn:ngsi-ld:Device:MPKU-CAM-001', 'BAY-002',
        ST_SetSRID(ST_MakePoint(103.6032, 1.6526), 4326), 'camera config');
