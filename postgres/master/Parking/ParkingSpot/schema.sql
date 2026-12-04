-- =====================================================================
-- master / Parking/ParkingSpot / schema.sql
-- ParkingSpot: one bay. Child of OnStreetParking; watched by a Device.
-- Needs: _common, Parking/OnStreetParking, Device/Device
-- Field names from FIWARE Smart Data Models (CC BY 4.0), in snake_case.
-- Not stored: type and dataProvider (export only); live state (occupancy, status) comes from the stream.
-- =====================================================================
CREATE TABLE master.parking_spot (
  spot_id          master.code NOT NULL UNIQUE,
  id               text GENERATED ALWAYS AS ('urn:ngsi-ld:ParkingSpot:' || spot_id) STORED PRIMARY KEY,
  ref_parking_site text NOT NULL REFERENCES master.on_street_parking (id),
  ref_device       text REFERENCES master.device (id),
  name             text NOT NULL,
  description      text,
  category         text[] NOT NULL DEFAULT ARRAY['onStreet']
                   CHECK (cardinality(category) > 0 AND category <@ ARRAY['onStreet', 'offStreet']::text[]),
  location         geometry(Geometry, 4326) NOT NULL
                   CHECK (GeometryType(location) IN ('POINT', 'POLYGON')),
  length           numeric CHECK (length > 0),
  width            numeric CHECK (width > 0),
  color            text,
  image            text,
  annotations      text[],
  owner            text[],
  source           text NOT NULL,
  date_created     timestamptz NOT NULL DEFAULT now(),
  date_modified    timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT spot_same_council_as_street
    CHECK (master.council_of(spot_id) = master.council_of(ref_parking_site)),
  CONSTRAINT spot_same_council_as_device
    CHECK (ref_device IS NULL OR master.council_of(spot_id) = master.council_of(ref_device))
);

CREATE TRIGGER parking_spot_modified BEFORE UPDATE ON master.parking_spot
  FOR EACH ROW EXECUTE FUNCTION master.set_date_modified();
CREATE TRIGGER parking_spot_code_fixed BEFORE UPDATE OF spot_id ON master.parking_spot
  FOR EACH ROW EXECUTE FUNCTION master.block_code_change('spot_id');

CREATE INDEX parking_spot_ref_site_idx   ON master.parking_spot (ref_parking_site);
CREATE INDEX parking_spot_ref_device_idx ON master.parking_spot (ref_device);
CREATE INDEX parking_spot_location_idx   ON master.parking_spot USING gist (location);

COMMENT ON TABLE  master.parking_spot IS 'ParkingSpot (SDM). One bay. Parent: OnStreetParking; watched by Device.';
COMMENT ON COLUMN master.parking_spot.spot_id          IS 'pvParkingSpotId - business code, same council as its street, never edited';
COMMENT ON COLUMN master.parking_spot.ref_parking_site IS 'refParkingSite -> master.on_street_parking.id';
COMMENT ON COLUMN master.parking_spot.ref_device       IS 'refDevice -> master.device.id';
