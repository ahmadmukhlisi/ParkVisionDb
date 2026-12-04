-- master / Organization / Council / data/seed.sql
-- Councils known today. Re-runnable: inserts new councils, updates editable fields of existing ones.
-- Blank values (url, district, hours) are not confirmed yet - fill them in, do not guess.
INSERT INTO master.council
  (council_id, name, address_locality, address_district, address_region, address_country,
   parking_vendor, status, date_onboarded, source)
VALUES
  ('MPKU', 'Majlis Perbandaran Kulai',     'Kulai',       'Kulai',       'Johor',    'Malaysia', 'Parkmax', 'ACTIVE',     DATE '2026-07-17', 'council master file'),
  ('MBJB', 'Majlis Bandaraya Johor Bahru', 'Johor Bahru', 'Johor Bahru', 'Johor',    'Malaysia', NULL,      'ONBOARDING', NULL,              'council master file'),
  ('MBSJ', 'Majlis Bandaraya Subang Jaya', 'Subang Jaya', 'Petaling',    'Selangor', 'Malaysia', 'LiTS',    'ONBOARDING', NULL,              'council master file'),
  ('MBSA', 'Majlis Bandaraya Shah Alam',   'Shah Alam',   'Petaling',    'Selangor', 'Malaysia', 'LiTS',    'ONBOARDING', NULL,              'council master file')
  -- Penang: add once confirmed which council (MBPP or MBSP)
ON CONFLICT (council_id) DO UPDATE SET
  name             = EXCLUDED.name,
  address_locality = EXCLUDED.address_locality,
  address_district = EXCLUDED.address_district,
  address_region   = EXCLUDED.address_region,
  address_country  = EXCLUDED.address_country,
  parking_vendor   = EXCLUDED.parking_vendor,
  status           = EXCLUDED.status,
  date_onboarded   = EXCLUDED.date_onboarded,
  source           = EXCLUDED.source;
