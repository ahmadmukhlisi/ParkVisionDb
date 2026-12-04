-- =====================================================================
-- master / Parking/ParkingGroup / schema.sql
-- ParkingGroup: bays on one street sharing one rule. Child of OnStreetParking.
-- Needs: _common, Parking/OnStreetParking
-- Field names from FIWARE Smart Data Models (CC BY 4.0), in snake_case.
-- Not stored: type and dataProvider (export only); live state (occupancy, status) comes from the stream.
-- =====================================================================
CREATE TABLE master.parking_group (
  group_id                 master.code NOT NULL UNIQUE,
  id                       text GENERATED ALWAYS AS ('urn:ngsi-ld:ParkingGroup:' || group_id) STORED PRIMARY KEY,
  ref_parking_site         text NOT NULL REFERENCES master.on_street_parking (id),
  name                     text NOT NULL,
  description              text,
  allowed_vehicle_type     text NOT NULL CHECK (allowed_vehicle_type = ANY (ARRAY['bicycle', 'bus', 'car', 'caravan', 'motorcycle', 'motorscooter', 'truck']::text[])),
  are_borders_marked       boolean,
  total_spot_number        integer NOT NULL CHECK (total_spot_number >= 0),
  category                 text[] CHECK (category <@ ARRAY['adjacentSpaces', 'blueZone', 'completeFloor', 'free', 'feeCharged', 'greenZone', 'loadUnloadZone', 'nonAdjacentSpaces', 'offStreet', 'onlyDisabled', 'onlyElectricalCharging', 'onlyResidents', 'onlyWithPermit', 'onStreet', 'particularConditionsSpaces', 'shortTermMediumTermLongTerm', 'statisticsOnly', 'vehicleTypeSpaces']::text[]),
  average_spot_length      numeric CHECK (average_spot_length > 0),
  average_spot_width       numeric CHECK (average_spot_width > 0),
  maximum_allowed_height   numeric CHECK (maximum_allowed_height > 0),
  maximum_allowed_width    numeric CHECK (maximum_allowed_width > 0),
  maximum_parking_duration text CHECK (maximum_parking_duration ~ '^P(\d+Y)?(\d+M)?(\d+W)?(\d+D)?(T(\d+H)?(\d+M)?(\d+S)?)?$'
                                       AND maximum_parking_duration NOT IN ('P', 'PT')),   -- ISO 8601, e.g. PT2H
  location                 geometry(Geometry, 4326),
  occupancy_detection_type text[] CHECK (occupancy_detection_type <@ ARRAY['balancing', 'manual', 'modelBased', 'none', 'singleSpaceDetection']::text[]),
  charge_type              text[] CHECK (charge_type <@ ARRAY['additionalIntervalPrice', 'annualPayment', 'firstIntervalPrice', 'flat', 'free', 'minimum', 'maximum', 'monthlyPayment', 'seasonTicket', 'temporaryFee', 'temporaryPrice', 'unknown', 'other']::text[]),
  parking_mode             text[] CHECK (parking_mode <@ ARRAY['echelonParking', 'parallelParking', 'perpendicularParking']::text[]),
  owner                    text[],
  source                   text NOT NULL,
  date_created             timestamptz NOT NULL DEFAULT now(),
  date_modified            timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT group_same_council_as_street
    CHECK (master.council_of(group_id) = master.council_of(ref_parking_site))
);

CREATE TRIGGER parking_group_modified BEFORE UPDATE ON master.parking_group
  FOR EACH ROW EXECUTE FUNCTION master.set_date_modified();
CREATE TRIGGER parking_group_code_fixed BEFORE UPDATE OF group_id ON master.parking_group
  FOR EACH ROW EXECUTE FUNCTION master.block_code_change('group_id');

CREATE INDEX parking_group_ref_site_idx ON master.parking_group (ref_parking_site);
CREATE INDEX parking_group_location_idx ON master.parking_group USING gist (location);

COMMENT ON TABLE  master.parking_group IS 'ParkingGroup (SDM). Bays on one street with one rule. Parent: OnStreetParking.';
COMMENT ON COLUMN master.parking_group.group_id         IS 'pvGroupId - business code, same council as its street, never edited';
COMMENT ON COLUMN master.parking_group.ref_parking_site IS 'refParkingSite -> master.on_street_parking.id';
