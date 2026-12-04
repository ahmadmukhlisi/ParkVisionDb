-- DEV ONLY - example zones (needs Council seed). Replace with real zones.
INSERT INTO master.parking_zone (zone_id, ref_council, name, address_locality, address_region, address_country, location, total_spot_number, occupancy_detection_type, charge_type, category, source)
VALUES ('MBSJ-BPP-JLN-PUTERI-5', 'urn:ngsi-ld:Council:MBSJ', 'BPP JALAN PUTERI 5', 'Puchong', 'Selangor', 'Malaysia',
        ST_GeomFromText('POLYGON((101.600 3.020, 101.610 3.020, 101.610 3.030, 101.600 3.030, 101.600 3.020))', 4326),
        40, ARRAY['modelBased'], ARRAY['temporaryFee'], ARRAY['feeCharged'], 'zone master file'),
       ('MPKU-JLN-KENANGA', 'urn:ngsi-ld:Council:MPKU', 'JALAN KENANGA, KULAI', 'Kulai', 'Johor', 'Malaysia',
        ST_GeomFromText('POLYGON((103.600 1.650, 103.610 1.650, 103.610 1.660, 103.600 1.660, 103.600 1.650))', 4326),
        2, ARRAY['modelBased'], ARRAY['temporaryFee'], ARRAY['feeCharged'], 'zone master file');
