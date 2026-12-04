-- =====================================================================
-- master / Device/Camera / schema.sql
-- Camera: camera details of a Device of kind CAMERA (one-to-one).
-- Needs: _common, Device/Device
-- Field names from FIWARE Smart Data Models (CC BY 4.0), in snake_case.
-- Not stored: type and dataProvider (export only); live state (occupancy, status) comes from the stream.
-- =====================================================================
CREATE TABLE master.camera (
  ref_device         text NOT NULL UNIQUE REFERENCES master.device (id),
  id                 text GENERATED ALWAYS AS ('urn:ngsi-ld:Camera:' || split_part(ref_device, ':', 4)) STORED PRIMARY KEY,
  camera_usage       text NOT NULL
                     CHECK (camera_usage IN ('ANPR/LPR', 'BAY_OCCUPANCY', 'MOBILE_LPR', 'SURVEILLANCE', 'RLVD', 'TRAFFIC')),
  camera_type        text CHECK (camera_type IN ('FIXED', 'PTZ', 'DOME', 'DAY/NIGHT', 'C-MOUNT', 'BULLET')),
  camera_orientation jsonb,
  annotations        text[],
  source             text NOT NULL,
  date_created       timestamptz NOT NULL DEFAULT now(),
  date_modified      timestamptz NOT NULL DEFAULT now()
);

-- A camera row may only point to a device of kind CAMERA
CREATE FUNCTION master.camera_device_is_camera() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM master.device d WHERE d.id = NEW.ref_device AND d.device_kind = 'CAMERA') THEN
    RAISE EXCEPTION 'camera.ref_device % must point to a device of kind CAMERA', NEW.ref_device;
  END IF;
  RETURN NEW;
END $$;

CREATE TRIGGER camera_kind_check BEFORE INSERT OR UPDATE ON master.camera
  FOR EACH ROW EXECUTE FUNCTION master.camera_device_is_camera();

CREATE TRIGGER camera_modified BEFORE UPDATE ON master.camera
  FOR EACH ROW EXECUTE FUNCTION master.set_date_modified();
CREATE TRIGGER camera_code_fixed BEFORE UPDATE OF ref_device ON master.camera
  FOR EACH ROW EXECUTE FUNCTION master.block_code_change('ref_device');

COMMENT ON TABLE  master.camera IS 'Camera (SDM). Subtype of Device, one-to-one. Name, location and links live on master.device.';
COMMENT ON COLUMN master.camera.ref_device IS 'refDevice -> master.device.id (kind CAMERA). Never changed.';
