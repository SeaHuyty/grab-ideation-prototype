-- Prototype data: fake drivers. Sok Dara is the same as the Flutter app's
-- mock data; pick another with `--dart-define=DRIVER_ID=<id>`.
-- Run with `npm run db:seed`. Running it again resets the drivers.
INSERT INTO "drivers" (
    "id", "phone", "name", "khmer_name", "rating", "is_online",
    "vehicle_model", "vehicle_type", "fuel_type", "km_per_day",
    "fuel_spend_per_day", "earnings_per_day", "updated_at"
) VALUES (
    '0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60', '012345678', 'Sok Dara', 'សុខ ដារ៉ា', 4.85, false,
    'TVS', 'TUK_TUK', 'PETROL', 90,
    6.00, 22.00, CURRENT_TIMESTAMP
), (
    -- A petrol car driver.
    '3c8d2a71-5e4f-4b9a-8c6d-1f2e3a4b5c62', '012876543', 'Chan Vanna', 'ចាន់ វណ្ណា', 4.92, false,
    'Toyota Camry', 'CAR', 'PETROL', 150,
    13.00, 45.00, CURRENT_TIMESTAMP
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

-- EV videos, the same as the Flutter app's mock data. The newest shows first.
-- Running this again never changes a video, but adds back deleted ones.
INSERT INTO "ev_videos" (
    "id", "title_en", "title_km", "source_en", "source_km",
    "duration", "thumbnail_url", "video_url", "created_at", "updated_at"
) VALUES
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3001', E'YADEA E8: up to 200 km\non one charge', E'YADEA E8៖ សាកម្តង\nជិះបានដល់ 200 គ.ម', 'Business Cambodia · EV moto', 'Business Cambodia · ម៉ូតូ EV', '12:32', 'https://i.ytimg.com/vi/Ai7UUW4wOAw/mqdefault.jpg', 'https://youtu.be/Ai7UUW4wOAw', CURRENT_TIMESTAMP - interval '1 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3002', E'WEGO tuk-tuk: up to 213 km\non one charge', E'រ៉ឺម៉ក WEGO៖ សាកម្តង\nបើកបានដល់ 213 គ.ម', 'Bajaj · Tuk-tuk', 'Bajaj · រ៉ឺម៉ក', '0:46', 'https://i.ytimg.com/vi/OEUDc_jpWu0/mqdefault.jpg', 'https://youtu.be/OEUDc_jpWu0', CURRENT_TIMESTAMP - interval '2 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3003', E'BYD Sealion 6 EV: charge\nin about 9 minutes', E'BYD Sealion 6 EV៖\nសាកប្រហែល 9 នាទី', 'Square Car · EV car', 'Square Car · ឡាន EV', '11:51', 'https://i.ytimg.com/vi/hAoIEptf1p8/mqdefault.jpg', 'https://youtu.be/hAoIEptf1p8', CURRENT_TIMESTAMP - interval '3 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3004', E'He changed his mind about\nEV motos', E'គាត់ប្តូរគំនិត\nអំពីម៉ូតូ EV', 'ONiON · EV moto', 'ONiON · ម៉ូតូ EV', '1:31', 'https://i.ytimg.com/vi/zYlXNs5IFCw/mqdefault.jpg', 'https://youtu.be/zYlXNs5IFCw', CURRENT_TIMESTAMP - interval '4 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3005', E'A look inside\nthe YADEA showroom', E'ចូលមើលម៉ូតូ EV\nនៅហាង YADEA', 'Ptric · EV moto', 'Ptric · ម៉ូតូ EV', '3:47', 'https://i.ytimg.com/vi/SYjy8uhB60M/mqdefault.jpg', 'https://youtu.be/SYjy8uhB60M', CURRENT_TIMESTAMP - interval '5 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3006', E'Meet the NIU electric moto', E'ស្គាល់ម៉ូតូអគ្គិសនី NIU', 'Sony NIU Cambodia · EV moto', 'Sony NIU Cambodia · ម៉ូតូ EV', '0:35', 'https://i.ytimg.com/vi/Kk9wPD8Cd8E/mqdefault.jpg', 'https://youtu.be/Kk9wPD8Cd8E', CURRENT_TIMESTAMP - interval '6 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3007', E'See a NIU electric moto\nup close', E'មើលម៉ូតូអគ្គិសនី NIU\nឱ្យកាន់តែច្បាស់', 'Ptric · EV moto', 'Ptric · ម៉ូតូ EV', '3:54', 'https://i.ytimg.com/vi/rwlKOcHRGFs/mqdefault.jpg', 'https://youtu.be/rwlKOcHRGFs', CURRENT_TIMESTAMP - interval '7 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3008', E'This Grab driver saves\n$300–$500 a month', E'អ្នកបើក Grab ម្នាក់នេះ\nសន្សំបាន $300–$500/ខែ', 'AION Cambodia · EV car', 'AION Cambodia · ឡាន EV', '3:20', 'https://i.ytimg.com/vi/boPvukTcD1k/mqdefault.jpg', 'https://youtu.be/boPvukTcD1k', CURRENT_TIMESTAMP - interval '8 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3009', E'5 reasons not to use\nan EV car', E'មូលហេតុ 5 ដែល\nមិនគួរប្រើឡាន EV', 'MCAR · EV car', 'MCAR · ឡាន EV', '9:34', 'https://i.ytimg.com/vi/JeyRGrTFXuE/mqdefault.jpg', 'https://youtu.be/JeyRGrTFXuE', CURRENT_TIMESTAMP - interval '9 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3010', E'Charge at home or swap\nthe battery', E'សាកអាគុយនៅផ្ទះក៏បាន\nប្តូរអាគុយក៏បាន', 'ONiON · Tuk-tuk', 'ONiON · រ៉ឺម៉ក', '0:35', 'https://i.ytimg.com/vi/kgFmTtw7tas/mqdefault.jpg', 'https://youtu.be/kgFmTtw7tas', CURRENT_TIMESTAMP - interval '10 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3011', E'See the BYD Sealion 5 EV', E'ស្គាល់ឡាន BYD Sealion 5 EV', 'Seng Long · EV car', 'Seng Long · ឡាន EV', '12:42', 'https://i.ytimg.com/vi/wF7Dm1gzkaM/mqdefault.jpg', 'https://youtu.be/wF7Dm1gzkaM', CURRENT_TIMESTAMP - interval '11 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3012', E'Earn money as a Grab EV driver', E'រកចំណូលជាអ្នកបើកបរ Grab EV', 'TAC · EV car', 'TAC · ឡាន EV', '2:14', 'https://i.ytimg.com/vi/nBDxrBTTPSY/mqdefault.jpg', 'https://youtu.be/nBDxrBTTPSY', CURRENT_TIMESTAMP - interval '12 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3013', E'EV moto or Honda Dream:\nwhich one saves more?', E'ម៉ូតូ EV ឬ Honda Dream\nមួយណាចំណេញជាង?', 'YTDevs · EV moto', 'YTDevs · ម៉ូតូ EV', '11:35', 'https://i.ytimg.com/vi/jPNX9Jwc60M/mqdefault.jpg', 'https://youtu.be/jPNX9Jwc60M', CURRENT_TIMESTAMP - interval '13 minutes', CURRENT_TIMESTAMP),
    ('9e2d4b60-7c3a-4f85-b203-1a6f8d0e3014', E'ONiON X3 Pro: up to 150 km\non one charge', E'ONiON X3 Pro៖ សាកម្តង\nជិះបានដល់ 150 គ.ម', 'ONiON · EV moto', 'ONiON · ម៉ូតូ EV', '0:49', 'https://i.ytimg.com/vi/d38EF1j3fCM/mqdefault.jpg', 'https://youtu.be/d38EF1j3fCM', CURRENT_TIMESTAMP - interval '14 minutes', CURRENT_TIMESTAMP)
ON CONFLICT DO NOTHING;
