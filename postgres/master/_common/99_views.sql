-- =====================================================================
-- master / _common / 99_views.sql
-- Views across entities. Runs last (needs every table).
-- =====================================================================

-- The whole chain on one row: bay -> street -> zone -> council (+ the device watching the bay)
CREATE VIEW master.v_location_hierarchy AS
SELECT c.id  AS council,       c.council_id,
       z.id  AS parking_zone,  z.zone_id,
       s.id  AS on_street_parking, s.street_id,
       g.id  AS parking_group, g.group_id,
       p.id  AS parking_spot,  p.spot_id,
       p.ref_device
FROM master.council c
JOIN master.parking_zone           z ON z.ref_council = c.id
LEFT JOIN master.on_street_parking s ON s.ref_parking_zone = z.id
LEFT JOIN master.parking_group     g ON g.ref_parking_site = s.id
LEFT JOIN master.parking_spot      p ON p.ref_parking_site = s.id;

-- Every device with the council it serves, whichever level it is linked to
CREATE VIEW master.v_device_council AS
SELECT d.id AS device, d.device_id, d.device_kind, d.status,
       coalesce(d.ref_parking_zone, d.ref_parking_site, d.ref_council) AS linked_to,
       'urn:ngsi-ld:Council:' || master.council_of(d.device_id) AS council
FROM master.device d;

-- Data-quality findings (rows = problems; empty = clean). block = fix before use, warn = review.
CREATE VIEW master.dq_issues AS
SELECT 'warn' AS severity, 'zone total <> sum of its streets' AS rule, z.id AS entity_id,
       format('zone %s, streets %s', z.total_spot_number, sum(s.total_spot_number)) AS detail
FROM master.parking_zone z JOIN master.on_street_parking s ON s.ref_parking_zone = z.id
GROUP BY z.id, z.total_spot_number
HAVING z.total_spot_number IS DISTINCT FROM sum(s.total_spot_number)
UNION ALL
SELECT 'warn', 'street outside its zone polygon', s.id, s.ref_parking_zone
FROM master.on_street_parking s JOIN master.parking_zone z ON z.id = s.ref_parking_zone
WHERE s.location IS NOT NULL AND NOT ST_Within(s.location, z.location)
UNION ALL
SELECT 'warn', 'street has no location yet', s.id, NULL FROM master.on_street_parking s WHERE s.location IS NULL
UNION ALL
SELECT 'warn', 'street has zero bays', s.id, NULL FROM master.on_street_parking s WHERE s.total_spot_number = 0
UNION ALL
SELECT 'warn', 'groups on a street exceed its bays', s.id,
       format('street %s, groups %s', s.total_spot_number, sum(g.total_spot_number))
FROM master.on_street_parking s JOIN master.parking_group g ON g.ref_parking_site = s.id
GROUP BY s.id, s.total_spot_number HAVING sum(g.total_spot_number) > s.total_spot_number
UNION ALL
SELECT 'warn', 'bays on a street exceed its total', s.id,
       format('street %s, bays %s', s.total_spot_number, count(p.*))
FROM master.on_street_parking s JOIN master.parking_spot p ON p.ref_parking_site = s.id
GROUP BY s.id, s.total_spot_number HAVING count(p.*) > s.total_spot_number
UNION ALL
SELECT 'block', 'camera device has no camera row', d.id, NULL
FROM master.device d
WHERE d.device_kind = 'CAMERA' AND NOT EXISTS (SELECT 1 FROM master.camera c WHERE c.ref_device = d.id)
UNION ALL
SELECT 'warn', 'bay watched by a retired device', p.id, p.ref_device
FROM master.parking_spot p JOIN master.device d ON d.id = p.ref_device WHERE d.status = 'RETIRED'
UNION ALL
SELECT 'warn', 'fixed device has no location', d.id, NULL
FROM master.device d WHERE d.location IS NULL AND d.ref_council IS NULL;

COMMENT ON VIEW master.v_location_hierarchy IS 'Council -> zone -> street -> group / bay on one row.';
COMMENT ON VIEW master.v_device_council     IS 'Each device with the council it serves.';
COMMENT ON VIEW master.dq_issues            IS 'Data-quality findings across master tables.';
