-- DEV ONLY - example devices: LPR camera (zone), bay camera (street), bike camera (council only).
INSERT INTO master.device (device_id, device_kind, name, controlled_property, device_category, location, direction, ref_parking_zone, ref_parking_site, ref_council, source)
VALUES ('MBSJ-C002F', 'CAMERA', 'C002F JLN PUTERI 5', ARRAY['trafficFlow'], ARRAY['sensor'],
        ST_SetSRID(ST_MakePoint(101.601, 3.021), 4326), 'Entry', 'urn:ngsi-ld:ParkingZone:MBSJ-BPP-JLN-PUTERI-5', NULL, NULL, 'HCP server'),
       ('MPKU-CAM-001', 'CAMERA', 'CAM-001 JLN KENANGA 29/11', ARRAY['occupancy'], ARRAY['sensor'],
        ST_SetSRID(ST_MakePoint(103.604, 1.653), 4326), NULL, NULL, 'urn:ngsi-ld:OnStreetParking:MPKU-JLN-KENANGA-29-11', NULL, 'camera config'),
       ('MBSJ-BIKE-01', 'CAMERA', 'Bike scanner 1', ARRAY['occupancy'], ARRAY['sensor'],
        NULL, NULL, NULL, NULL, 'urn:ngsi-ld:Council:MBSJ', 'HCP server');
