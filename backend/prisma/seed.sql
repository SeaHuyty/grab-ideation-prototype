-- Prototype data: one fake driver, the same as the Flutter app's mock data.
-- Run with `npm run db:seed`. Running it again resets the driver.
INSERT INTO "drivers" (
    "id", "phone", "name", "khmer_name", "rating", "is_online",
    "vehicle_model", "vehicle_type", "fuel_type", "km_per_day",
    "fuel_spend_per_day", "earnings_per_day",
    "switch_save_consent_at", "updated_at"
) VALUES (
    '0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60', '012345678', 'Sok Dara', 'សុខ ដារ៉ា', 4.85, false,
    'TVS', 'TUK_TUK', 'PETROL', 90,
    6.00, 22.00,
    NULL, CURRENT_TIMESTAMP
)
ON CONFLICT ("id") DO UPDATE SET
    "phone" = EXCLUDED."phone",
    "name" = EXCLUDED."name",
    "khmer_name" = EXCLUDED."khmer_name",
    "rating" = EXCLUDED."rating",
    "is_online" = EXCLUDED."is_online",
    "vehicle_model" = EXCLUDED."vehicle_model",
    "vehicle_type" = EXCLUDED."vehicle_type",
    "fuel_type" = EXCLUDED."fuel_type",
    "km_per_day" = EXCLUDED."km_per_day",
    "fuel_spend_per_day" = EXCLUDED."fuel_spend_per_day",
    "earnings_per_day" = EXCLUDED."earnings_per_day",
    "switch_save_consent_at" = EXCLUDED."switch_save_consent_at",
    "updated_at" = CURRENT_TIMESTAMP;

-- Partner companies and their vehicles. Running this again adds only what is
-- missing and never changes a row, so edits made by staff are kept. The fixed
-- IDs and codes still match after staff rename something.
INSERT INTO "partner_companies" ("id", "name", "name_key", "updated_at") VALUES
    ('5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1001', 'WEGO', 'wego', CURRENT_TIMESTAMP),
    ('5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1002', 'Chetak', 'chetak', CURRENT_TIMESTAMP),
    ('5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1003', 'BYD', 'byd', CURRENT_TIMESTAMP),
    ('5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1004', 'Changan', 'changan', CURRENT_TIMESTAMP),
    ('5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1005', 'GAC Aion', 'gac aion', CURRENT_TIMESTAMP),
    ('5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1006', 'TVS', 'tvs', CURRENT_TIMESTAMP),
    ('5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1007', 'Mahindra', 'mahindra', CURRENT_TIMESTAMP),
    ('5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1008', 'VinFast', 'vinfast', CURRENT_TIMESTAMP)
ON CONFLICT DO NOTHING;

INSERT INTO "vehicles" (
    "id", "code", "company_id", "name", "name_key", "type",
    "price_usd", "battery_kwh", "range_km",
    "home_charge_hours", "fast_charge_minutes", "updated_at"
)
SELECT
    v."id"::uuid, v."code", c."id", v."name", lower(v."name"), v."type"::"VehicleType",
    v."price_usd", v."battery_kwh", v."range_km",
    v."home_charge_hours"::integer, v."fast_charge_minutes"::integer, CURRENT_TIMESTAMP
FROM (VALUES
    ('7c4e1f20-9a2b-4d63-a102-8e3f0c5b2001', 'wego', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1001', 'wego', 'WEGO', 'TUK_TUK', 3900, 7.2, 120, 5, NULL),
    ('7c4e1f20-9a2b-4d63-a102-8e3f0c5b2002', 'chetak', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1002', 'chetak', 'Chetak', 'MOTORBIKE', 1600, 3.5, 113, 4, NULL),
    ('7c4e1f20-9a2b-4d63-a102-8e3f0c5b2003', 'byd_m6', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1003', 'byd', 'BYD M6', 'CAR', 32900, 71.8, 530, 10, 35),
    ('7c4e1f20-9a2b-4d63-a102-8e3f0c5b2004', 'changan_eado', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1004', 'changan', 'Changan EADO EV', 'CAR', 16900, 53, 410, 8, 30),
    ('7c4e1f20-9a2b-4d63-a102-8e3f0c5b2005', 'gac_aion_y_plus', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1005', 'gac aion', 'GAC Aion Y Plus', 'CAR', 26000, 63, 490, 9, 40),
    ('7c4e1f20-9a2b-4d63-a102-8e3f0c5b2006', 'tvs_king_ev_max', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1006', 'tvs', 'TVS King EV MAX', 'TUK_TUK', 3170, 9.2, 179, NULL, NULL),
    ('7c4e1f20-9a2b-4d63-a102-8e3f0c5b2007', 'mahindra_treo', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1007', 'mahindra', 'Mahindra Treo', 'TUK_TUK', 3480, 7.4, 139, NULL, NULL),
    ('7c4e1f20-9a2b-4d63-a102-8e3f0c5b2008', 'mahindra_treo_plus', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1007', 'mahindra', 'Mahindra Treo Plus', 'TUK_TUK', 4060, 10.24, 167, NULL, NULL),
    ('7c4e1f20-9a2b-4d63-a102-8e3f0c5b2009', 'tvs_iqube', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1006', 'tvs', 'TVS iQube 3.5 kWh', 'MOTORBIKE', 1600, 3.5, 145, NULL, NULL),
    ('7c4e1f20-9a2b-4d63-a102-8e3f0c5b2010', 'vinfast_evo', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1008', 'vinfast', 'VinFast Evo', 'MOTORBIKE', 1380, 3, 150, NULL, NULL),
    ('7c4e1f20-9a2b-4d63-a102-8e3f0c5b2011', 'vinfast_feliz_ii', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1008', 'vinfast', 'VinFast Feliz II', 'MOTORBIKE', 1410, 3, 145, NULL, NULL)
) AS v (
    "id", "code", "company_id", "company_key", "name", "type",
    "price_usd", "battery_kwh", "range_km", "home_charge_hours", "fast_charge_minutes"
)
-- The company with the fixed ID, or else one that staff added with that name.
JOIN "partner_companies" c ON c."id" = COALESCE(
    (SELECT "id" FROM "partner_companies" WHERE "id" = v."company_id"::uuid),
    (SELECT "id" FROM "partner_companies" WHERE "name_key" = v."company_key")
)
ON CONFLICT DO NOTHING;
