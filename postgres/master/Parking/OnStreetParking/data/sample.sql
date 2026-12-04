-- DEV ONLY - example streets (needs ParkingZone sample).
INSERT INTO master.on_street_parking (street_id, ref_parking_zone, name, street_address, location, total_spot_number, category, occupancy_detection_type, lpr_cams_installed, source)
VALUES ('MBSJ-BPP-JLN-PUTERI-5-3', 'urn:ngsi-ld:ParkingZone:MBSJ-BPP-JLN-PUTERI-5', 'JALAN PUTERI 5/3', 'JALAN PUTERI 5/3',
        ST_GeomFromText('LINESTRING(101.602 3.022, 101.606 3.024)', 4326), 40, ARRAY['feeCharged'], ARRAY['modelBased'], true, 'zone master file'),
       ('MPKU-JLN-KENANGA-29-11', 'urn:ngsi-ld:ParkingZone:MPKU-JLN-KENANGA', 'JALAN KENANGA 29/11', 'JALAN KENANGA 29/11',
        ST_GeomFromText('LINESTRING(103.602 1.652, 103.606 1.654)', 4326), 2, ARRAY['feeCharged'], ARRAY['modelBased'], true, 'zone master file');
