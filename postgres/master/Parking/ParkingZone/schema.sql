-- =====================================================================
-- master / Parking/ParkingZone / schema.sql
-- ParkingZone: a zone of a council. Parent of OnStreetParking. PV entity (attributes from SDM OnStreetParking).
-- Needs: _common, Organization/Council
-- Field names from FIWARE Smart Data Models (CC BY 4.0), in snake_case.
-- Not stored: type and dataProvider (export only); live state (occupancy, status) comes from the stream.
-- =====================================================================
CREATE TABLE master.parking_zone (
  zone_id                  master.code NOT NULL UNIQUE,
  id                       text GENERATED ALWAYS AS ('urn:ngsi-ld:ParkingZone:' || zone_id) STORED PRIMARY KEY,
  ref_council              text NOT NULL REFERENCES master.council (id),
  name                     text NOT NULL,
  description              text,
  address_locality         text,
  address_district         text,
  address_region           text,
  address_country          text,
  location                 geometry(Geometry, 4326) NOT NULL
                           CHECK (GeometryType(location) IN ('POLYGON', 'MULTIPOLYGON')),
  allowed_vehicle_type     text[] CHECK (allowed_vehicle_type <@ ARRAY['agriculturalVehicle', 'anyVehicle', 'articulatedVehicle', 'bicycle', 'bus', 'car', 'caravan', 'carOrLightVehicle', 'carWithCaravan', 'carWithTrailer', 'constructionOrMaintenanceVehicle', 'fourWheelDrive', 'highSidedVehicle', 'lorry', 'moped', 'motorcycle', 'motorcycleWithSideCar', 'motorscooter', 'tanker', 'threeWheeledVehicle', 'trailer', 'tram', 'twoWheeledVehicle', 'van', 'vehicleWithCatalyticConverter', 'vehicleWithoutCatalyticConverter', 'vehicleWithCaravan', 'vehicleWithTrailer', 'withEvenNumberedRegistrationPlates', 'withOddNumberedRegistrationPlates', 'other']::text[]),
  total_spot_number        integer CHECK (total_spot_number >= 0),
  accepted_payment_method  text[],   -- SDM enum has no local methods: values to be agreed with councils
  occupancy_detection_type text[] CHECK (occupancy_detection_type <@ ARRAY['balancing', 'manual', 'modelBased', 'none', 'singleSpaceDetection']::text[]),
  charge_type              text[] CHECK (charge_type <@ ARRAY['additionalIntervalPrice', 'annualPayment', 'firstIntervalPrice', 'flat', 'free', 'minimum', 'maximum', 'monthlyPayment', 'seasonTicket', 'temporaryFee', 'temporaryPrice', 'unknown', 'other']::text[]),
  category                 text[] CHECK (category <@ ARRAY['barrierAccess', 'blueZone', 'feeCharged', 'forDisabled', 'forElectricalCharging', 'forLoadUnload', 'forResidents', 'free', 'greenZone', 'mediumTerm', 'onlyWithPermit', 'public', 'shortTerm', 'taxiStop', 'underground']::text[]),
  owner                    text[],
  source                   text NOT NULL,
  date_created             timestamptz NOT NULL DEFAULT now(),
  date_modified            timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT zone_code_has_council_prefix CHECK (zone_id LIKE master.council_of(ref_council) || '-%')
);

CREATE TRIGGER parking_zone_modified BEFORE UPDATE ON master.parking_zone
  FOR EACH ROW EXECUTE FUNCTION master.set_date_modified();
CREATE TRIGGER parking_zone_code_fixed BEFORE UPDATE OF zone_id ON master.parking_zone
  FOR EACH ROW EXECUTE FUNCTION master.block_code_change('zone_id');

CREATE INDEX parking_zone_ref_council_idx ON master.parking_zone (ref_council);
CREATE INDEX parking_zone_location_idx    ON master.parking_zone USING gist (location);

COMMENT ON TABLE  master.parking_zone IS 'ParkingZone (PV entity). NGSI-LD type: ParkingZone. Parent: Council.';
COMMENT ON COLUMN master.parking_zone.zone_id     IS 'pvZoneId - business code, council-prefixed, never edited';
COMMENT ON COLUMN master.parking_zone.ref_council IS 'refCouncil -> master.council.id';
