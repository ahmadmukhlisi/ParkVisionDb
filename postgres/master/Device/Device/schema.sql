-- =====================================================================
-- master / Device/Device / schema.sql
-- Device: a physical unit (supertype). Linked to exactly one of zone / street / council.
-- Needs: _common, Organization/Council, Parking/ParkingZone, Parking/OnStreetParking
-- Field names from FIWARE Smart Data Models (CC BY 4.0), in snake_case.
-- Not stored: type and dataProvider (export only); live state (occupancy, status) comes from the stream.
-- =====================================================================
CREATE TABLE master.device (
  device_id             master.code NOT NULL UNIQUE,
  id                    text GENERATED ALWAYS AS ('urn:ngsi-ld:Device:' || device_id) STORED PRIMARY KEY,
  device_kind           text NOT NULL CHECK (device_kind IN ('CAMERA')),
  name                  text NOT NULL,
  description           text,
  controlled_property   text[] NOT NULL CHECK (cardinality(controlled_property) > 0
                                               AND controlled_property <@ ARRAY['airPollution', 'atmosphericPressure', 'averageVelocity', 'batteryLife', 'batterySupply', 'cdom', 'conductance', 'conductivity', 'depth', 'eatingActivity', 'electricityConsumption', 'energy', 'fillingLevel', 'freeChlorine', 'gasConsumption', 'gateOpening', 'heading', 'humidity', 'light', 'location', 'milking', 'motion', 'movementActivity', 'noiseLevel', 'occupancy', 'orp', 'pH', 'power', 'precipitation', 'pressure', 'refractiveIndex', 'salinity', 'smoke', 'soilMoisture', 'solarRadiation', 'speed', 'tds', 'temperature', 'trafficFlow', 'tss', 'turbidity', 'uvLampIntensity', 'uvOrganicLoad', 'waterConsumption', 'waterFlow', 'waterLevel', 'waterPollution', 'weatherConditions', 'weight', 'windDirection', 'windSpeed']::text[]),
  device_category       text[] CHECK (device_category <@ ARRAY['actuator', 'beacon', 'endgun', 'HVAC', 'implement', 'irrSection', 'irrSystem', 'meter', 'multimedia', 'network', 'sensor']::text[]),
  serial_number         text,
  provider              text,
  owner                 text[],
  location              geometry(Point, 4326),   -- empty for bike-mounted cameras
  direction             text CHECK (direction IN ('Inlet', 'Outlet', 'Entry', 'Exit')),
  mounting_height       numeric(5,2) CHECK (mounting_height > 0),
  ref_parking_zone      text REFERENCES master.parking_zone (id),
  ref_parking_site      text REFERENCES master.on_street_parking (id),
  ref_council           text REFERENCES master.council (id),
  ref_device_model      text,   -- future DeviceModel
  date_first_used       timestamptz,
  date_last_calibration timestamptz,
  status                text NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'RETIRED')),
  date_retired          timestamptz,
  source                text NOT NULL,
  date_created          timestamptz NOT NULL DEFAULT now(),
  date_modified         timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT device_one_location_link
    CHECK (num_nonnulls(ref_parking_zone, ref_parking_site, ref_council) = 1),
  CONSTRAINT device_retired_has_date
    CHECK ((status = 'RETIRED') = (date_retired IS NOT NULL)),
  CONSTRAINT device_same_council_as_link
    CHECK (master.council_of(device_id) = master.council_of(coalesce(ref_parking_zone, ref_parking_site, ref_council)))
);

CREATE TRIGGER device_modified BEFORE UPDATE ON master.device
  FOR EACH ROW EXECUTE FUNCTION master.set_date_modified();
CREATE TRIGGER device_code_fixed BEFORE UPDATE OF device_id ON master.device
  FOR EACH ROW EXECUTE FUNCTION master.block_code_change('device_id');

CREATE INDEX device_ref_zone_idx    ON master.device (ref_parking_zone);
CREATE INDEX device_ref_site_idx    ON master.device (ref_parking_site);
CREATE INDEX device_ref_council_idx ON master.device (ref_council);
CREATE INDEX device_location_idx    ON master.device USING gist (location);

COMMENT ON TABLE  master.device IS 'Device (SDM). Supertype of Camera. Parent: one of ParkingZone / OnStreetParking / Council.';
COMMENT ON COLUMN master.device.device_id        IS 'pvDeviceId - business code, council-prefixed, never edited';
COMMENT ON COLUMN master.device.device_kind      IS 'pvDeviceKind - which subtype table holds the details';
COMMENT ON COLUMN master.device.mounting_height  IS 'pvMountingHeight (m)';
COMMENT ON COLUMN master.device.ref_parking_zone IS 'refParkingZone -> master.parking_zone.id (LPR cameras)';
COMMENT ON COLUMN master.device.ref_parking_site IS 'refParkingSite -> master.on_street_parking.id (bay cameras)';
COMMENT ON COLUMN master.device.ref_council      IS 'refCouncil -> master.council.id (bike cameras, no zone)';
COMMENT ON COLUMN master.device.status           IS 'pvStatus - ACTIVE | RETIRED (not the live online/offline state)';
COMMENT ON COLUMN master.device.date_retired     IS 'pvDateRetired';
