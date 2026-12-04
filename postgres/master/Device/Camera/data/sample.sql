-- DEV ONLY - camera details for the example devices (needs Device sample).
INSERT INTO master.camera (ref_device, camera_usage, camera_type, source)
VALUES ('urn:ngsi-ld:Device:MBSJ-C002F',   'ANPR/LPR',      'FIXED',  'HCP server'),
       ('urn:ngsi-ld:Device:MPKU-CAM-001', 'BAY_OCCUPANCY', 'FIXED',  'camera config'),
       ('urn:ngsi-ld:Device:MBSJ-BIKE-01', 'MOBILE_LPR',    'BULLET', 'HCP server');
