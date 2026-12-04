-- DEV ONLY - example group (needs OnStreetParking sample).
INSERT INTO master.parking_group (group_id, ref_parking_site, name, allowed_vehicle_type, total_spot_number, category, maximum_parking_duration, charge_type, source)
VALUES ('MBSJ-BPP-JLN-PUTERI-5-3-2JAM', 'urn:ngsi-ld:OnStreetParking:MBSJ-BPP-JLN-PUTERI-5-3', '2 Jam', 'car', 10,
        ARRAY['onStreet', 'feeCharged', 'shortTermMediumTermLongTerm'], 'PT2H', ARRAY['temporaryFee'], 'LiTS');
