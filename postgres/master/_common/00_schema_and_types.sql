-- =====================================================================
-- master / _common / 00_schema_and_types.sql
-- Shared objects for every master entity. Runs first.
-- =====================================================================
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE SCHEMA IF NOT EXISTS master;
COMMENT ON SCHEMA master IS 'ParkVision master data (current state). Field names from FIWARE Smart Data Models (CC BY 4.0).';

-- Business code: uppercase, hyphenated, council-prefixed. e.g. MBSJ, MBSJ-BPP-JLN-PUTERI-5
CREATE DOMAIN master.code AS text
  CHECK (VALUE ~ '^[A-Z0-9]+(-[A-Z0-9]+)*$' AND length(VALUE) <= 64);

-- Council part of a URN or code: 'urn:ngsi-ld:ParkingZone:MBSJ-BPP-X' -> 'MBSJ'
CREATE FUNCTION master.council_of(urn_or_code text) RETURNS text
LANGUAGE sql IMMUTABLE PARALLEL SAFE AS $$
  SELECT split_part(
           CASE WHEN urn_or_code LIKE 'urn:ngsi-ld:%'
                THEN split_part(urn_or_code, ':', 4) ELSE urn_or_code END,
           '-', 1)
$$;

-- Weekly hours: {"mon":[{"opens":"08:00","closes":"18:00"}], ...}
-- Keys mon..sun, each a list of opens/closes pairs (HH:MM, closes after opens).
CREATE FUNCTION master.is_valid_weekly_hours(h jsonb) RETURNS boolean
LANGUAGE sql IMMUTABLE PARALLEL SAFE AS $$
  SELECT h IS NULL OR (
    jsonb_typeof(h) = 'object'
    AND NOT EXISTS (SELECT 1 FROM jsonb_object_keys(h) k
                    WHERE k NOT IN ('mon','tue','wed','thu','fri','sat','sun'))
    AND NOT EXISTS (SELECT 1 FROM jsonb_each(h) d WHERE jsonb_typeof(d.value) <> 'array')
    AND NOT EXISTS (
      SELECT 1 FROM jsonb_each(h) d, jsonb_array_elements(d.value) s
      WHERE jsonb_typeof(s) <> 'object'
         OR NOT (s ? 'opens' AND s ? 'closes')
         OR (s ->> 'opens')  !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'
         OR (s ->> 'closes') !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'
         OR (s ->> 'closes') <= (s ->> 'opens'))
  )
$$;

-- date_modified is set on every update
CREATE FUNCTION master.set_date_modified() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  NEW.date_modified := now();
  RETURN NEW;
END $$;

-- Business codes are never edited: retire the record and create a new one instead
CREATE FUNCTION master.block_code_change() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE col text := TG_ARGV[0];
BEGIN
  IF to_jsonb(NEW) ->> col IS DISTINCT FROM to_jsonb(OLD) ->> col THEN
    RAISE EXCEPTION '%.% is a business code and cannot be changed (% -> %). Retire the record and create a new one.',
      TG_TABLE_NAME, col, to_jsonb(OLD) ->> col, to_jsonb(NEW) ->> col;
  END IF;
  RETURN NEW;
END $$;
