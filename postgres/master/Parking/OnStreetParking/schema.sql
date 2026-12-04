-- =====================================================================
-- master / Parking/OnStreetParking / schema.sql
-- OnStreetParking: one street. Child of ParkingZone; parent of ParkingGroup, ParkingSpot, street devices.
-- Needs: _common, Parking/ParkingZone
-- Field names from FIWARE Smart Data Models (CC BY 4.0), in snake_case.
-- Not stored: type and dataProvider (export only); live state (occupancy, status) comes from the stream.
-- =====================================================================
CREATE TABLE master.on_street_parking (
  street_id                      master.code NOT NULL UNIQUE,
  id                             text GENERATED ALWAYS AS ('urn:ngsi-ld:OnStreetParking:' || street_id) STORED PRIMARY KEY,
  ref_parking_zone               text NOT NULL REFERENCES master.parking_zone (id),
  name                           text NOT NULL,
  description                    text,
  street_nr                      text,
  street_address                 text,
  postal_code                    text,
  address_locality               text,
  address_district               text,
  address_region                 text,
  address_country                text,
  location                       geometry(Geometry, 4326),   -- not captured yet; master.dq_issues warns while empty
  allowed_vehicle_type           text[] CHECK (allowed_vehicle_type <@ ARRAY['agriculturalVehicle', 'anyVehicle', 'articulatedVehicle', 'bicycle', 'bus', 
                                                                            'car', 'caravan', 'carOrLightVehicle', 'carWithCaravan', 'carWithTrailer', 
                                                                            'constructionOrMaintenanceVehicle', 'fourWheelDrive', 'highSidedVehicle', 'lorry', 
                                                                            'moped', 'motorcycle', 'motorcycleWithSideCar', 'motorscooter', 'tanker', 'threeWheeledVehicle', 
                                                                            'trailer', 'tram', 'twoWheeledVehicle', 'van', 'vehicleWithCatalyticConverter', 
                                                                            'vehicleWithoutCatalyticConverter', 'vehicleWithCaravan', 'vehicleWithTrailer', 
                                                                            'withEvenNumberedRegistrationPlates', 'withOddNumberedRegistrationPlates', 'other']::text[]),
  are_borders_marked             boolean,
  total_spot_number              integer NOT NULL CHECK (total_spot_number >= 0),
  four_wheeler_total_slot_number integer CHECK (four_wheeler_total_slot_number >= 0),
  category                       text[] CHECK (category <@ ARRAY['barrierAccess', 'blueZone', 'feeCharged', 'forDisabled', 'forElectricalCharging', 
                                                                'forLoadUnload', 'forResidents', 'free', 'greenZone', 'mediumTerm', 'onlyWithPermit', 
                                                                'public', 'shortTerm', 'taxiStop', 'underground']::text[]),
  average_spot_length            numeric CHECK (average_spot_length > 0),
  average_spot_width             numeric CHECK (average_spot_width > 0),
  lpr_cams_installed             boolean,
  occupancy_detection_type       text[] CHECK (occupancy_detection_type <@ ARRAY['balancing', 'manual', 'modelBased', 'none', 'singleSpaceDetection']::text[]),
  parking_mode                   text CHECK (parking_mode = ANY (ARRAY['echelonParking', 'parallelParking', 'perpendicularParking']::text[])),
  parking_site_id                text,   -- SDM parkingSiteId: source system street id
  owner                          text[],
  source                         text NOT NULL,
  date_created                   timestamptz NOT NULL DEFAULT now(),
  date_modified                  timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT street_same_council_as_zone
    CHECK (master.council_of(street_id) = master.council_of(ref_parking_zone)),
  CONSTRAINT street_four_wheeler_within_total
    CHECK (four_wheeler_total_slot_number IS NULL OR four_wheeler_total_slot_number <= total_spot_number)
);

CREATE TRIGGER on_street_parking_modified BEFORE UPDATE ON master.on_street_parking
  FOR EACH ROW EXECUTE FUNCTION master.set_date_modified();
CREATE TRIGGER on_street_parking_code_fixed BEFORE UPDATE OF street_id ON master.on_street_parking
  FOR EACH ROW EXECUTE FUNCTION master.block_code_change('street_id');

CREATE INDEX on_street_parking_ref_zone_idx ON master.on_street_parking (ref_parking_zone);
CREATE INDEX on_street_parking_location_idx ON master.on_street_parking USING gist (location);

COMMENT ON TABLE  master.on_street_parking IS 'OnStreetParking (SDM). One street. Parent: ParkingZone.';
COMMENT ON COLUMN master.on_street_parking.street_id        IS 'pvStreetId - business code, same council as its zone, never edited';
COMMENT ON COLUMN master.on_street_parking.ref_parking_zone IS 'refParkingZone -> master.parking_zone.id';
COMMENT ON COLUMN master.on_street_parking.lpr_cams_installed IS 'pvCamsInstalled';
COMMENT ON COLUMN master.on_street_parking.four_wheeler_total_slot_number IS 'fourWheelerSlots.totalSlotNumber';