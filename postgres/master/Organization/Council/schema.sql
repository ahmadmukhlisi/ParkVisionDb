-- =====================================================================
-- master / Organization / Council / schema.sql
-- Council: a local authority (majlis) that ParkVision serves.
-- PV entity; field names borrowed from SDM Organization + Common (CC BY 4.0).
-- Needs: _common/00_schema_and_types.sql
-- Not stored: type ('Council') and dataProvider ('SENA ParkVision') - added on export.
-- =====================================================================
CREATE TABLE master.council (
  council_id       master.code NOT NULL UNIQUE,
  id               text GENERATED ALWAYS AS ('urn:ngsi-ld:Council:' || council_id) STORED PRIMARY KEY,
  name             text NOT NULL,
  description      text,
  address_locality text,
  address_district text,
  address_region   text,
  address_country  text,
  url              text CHECK (url ~ '^https?://'),
  parking_vendor   text,
  time_zone        text NOT NULL DEFAULT 'Asia/Kuala_Lumpur'
                   CHECK (time_zone ~ '^[A-Za-z]+(/[A-Za-z0-9_+-]+)+$'),
  operating_hours  jsonb CHECK (master.is_valid_weekly_hours(operating_hours)),
  status           text NOT NULL DEFAULT 'ONBOARDING'
                   CHECK (status IN ('ONBOARDING', 'ACTIVE', 'INACTIVE')),
  date_onboarded   date,
  source           text NOT NULL,
  date_created     timestamptz NOT NULL DEFAULT now(),
  date_modified    timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT council_code_is_one_part CHECK (position('-' IN council_id) = 0),
  CONSTRAINT council_active_has_date  CHECK (status <> 'ACTIVE' OR date_onboarded IS NOT NULL)
);

CREATE TRIGGER council_modified   BEFORE UPDATE ON master.council
  FOR EACH ROW EXECUTE FUNCTION master.set_date_modified();
CREATE TRIGGER council_code_fixed BEFORE UPDATE OF council_id ON master.council
  FOR EACH ROW EXECUTE FUNCTION master.block_code_change('council_id');

CREATE INDEX council_status_idx ON master.council (status);

-- Column comments = SDM / NGSI-LD attribute name (used by the export)
COMMENT ON TABLE  master.council IS 'Council (PV entity). NGSI-LD type: Council. Based on SDM Organization.';
COMMENT ON COLUMN master.council.council_id       IS 'pvCouncilId - business code, e.g. MBSJ. Never edited.';
COMMENT ON COLUMN master.council.id               IS 'id - urn:ngsi-ld:Council:<council_id>, generated';
COMMENT ON COLUMN master.council.name             IS 'name - official name, e.g. Majlis Bandaraya Subang Jaya';
COMMENT ON COLUMN master.council.description      IS 'description';
COMMENT ON COLUMN master.council.address_locality IS 'address.addressLocality';
COMMENT ON COLUMN master.council.address_district IS 'address.district';
COMMENT ON COLUMN master.council.address_region   IS 'address.addressRegion';
COMMENT ON COLUMN master.council.address_country  IS 'address.addressCountry';
COMMENT ON COLUMN master.council.url              IS 'url';
COMMENT ON COLUMN master.council.parking_vendor   IS 'pvParkingVendor - summary; vendor council ids belong in council_source';
COMMENT ON COLUMN master.council.time_zone        IS 'pvTimeZone - IANA time zone';
COMMENT ON COLUMN master.council.operating_hours  IS 'pvOperatingHours - {"mon":[{"opens":"08:00","closes":"18:00"}], ...}';
COMMENT ON COLUMN master.council.status           IS 'pvStatus - ONBOARDING | ACTIVE | INACTIVE';
COMMENT ON COLUMN master.council.date_onboarded   IS 'pvDateOnboarded - go-live date';
COMMENT ON COLUMN master.council.source           IS 'source - where the record came from';
COMMENT ON COLUMN master.council.date_created     IS 'dateCreated - set by the database';
COMMENT ON COLUMN master.council.date_modified    IS 'dateModified - set by the database';
