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
), (
    -- Earns too little for a loan on WEGO, but enough to rent it.
    '5e1a9c42-7b3d-4f6e-9a8c-2d4f6b8a0c13', '012555111', 'Keo Sophea', 'កែវ សោភា', 4.70, false,
    'Bajaj RE', 'TUK_TUK', 'PETROL', 60,
    4.00, 11.00, CURRENT_TIMESTAMP
), (
    -- Earns too little for any way to pay for WEGO.
    '8d2b4f61-3a5c-4e7d-8b9f-6c1e3a5d7f24', '012555222', 'Mao Rithy', 'ម៉ៅ រិទ្ធី', 4.60, false,
    'Bajaj RE', 'TUK_TUK', 'PETROL', 40,
    3.00, 8.00, CURRENT_TIMESTAMP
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

-- Ways to pay for each vehicle, compared to suggest the best one for a driver.
-- Grab staff will manage the daily auto-loans; the others are partners' terms.
-- A NULL deposit isn't known yet. Running this again never changes an offer.
INSERT INTO "vehicle_offers" (
    "id", "vehicle_id", "type", "lender_name",
    "deposit_usd", "payment_usd", "payment_period", "term_months", "updated_at"
)
SELECT
    o."id"::uuid, v."id", o."type"::"OfferType", o."lender_name",
    o."deposit_usd"::numeric, o."payment_usd", o."payment_period"::"PaymentPeriod", o."term_months", CURRENT_TIMESTAMP
FROM (VALUES
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000001', 'wego', 'DAILY_AUTO_LOAN', 'Grab', 780.00, 3.00, 'DAY', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000002', 'wego', 'AUTO_LOAN', 'WEGO', 300.00, 100.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000003', 'wego', 'AUTO_LOAN', 'Woori Bank', NULL, 125.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000004', 'tvs_king_ev_max', 'DAILY_AUTO_LOAN', 'Grab', 634.00, 2.35, 'DAY', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000005', 'tvs_king_ev_max', 'AUTO_LOAN', 'TVS', 290.00, 80.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000006', 'tvs_king_ev_max', 'AUTO_LOAN', 'Woori Bank', NULL, 102.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000007', 'mahindra_treo', 'DAILY_AUTO_LOAN', 'Grab', 696.00, 2.60, 'DAY', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000008', 'mahindra_treo', 'AUTO_LOAN', 'Mahindra', 240.00, 90.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000009', 'mahindra_treo', 'AUTO_LOAN', 'Woori Bank', NULL, 111.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000010', 'mahindra_treo_plus', 'DAILY_AUTO_LOAN', 'Grab', 812.00, 3.05, 'DAY', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000011', 'mahindra_treo_plus', 'AUTO_LOAN', 'Mahindra', 280.00, 105.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000012', 'mahindra_treo_plus', 'AUTO_LOAN', 'Woori Bank', NULL, 130.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000013', 'chetak', 'DAILY_AUTO_LOAN', 'Grab', 320.00, 1.20, 'DAY', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000014', 'chetak', 'AUTO_LOAN', 'Chetak', 150.00, 50.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000015', 'chetak', 'AUTO_LOAN', 'ABA Bank', NULL, 47.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000016', 'tvs_iqube', 'DAILY_AUTO_LOAN', 'Grab', 320.00, 1.20, 'DAY', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000017', 'tvs_iqube', 'AUTO_LOAN', 'TVS', 160.00, 40.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000018', 'tvs_iqube', 'AUTO_LOAN', 'ABA Bank', NULL, 51.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000019', 'vinfast_evo', 'DAILY_AUTO_LOAN', 'Grab', 276.00, 1.05, 'DAY', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000020', 'vinfast_evo', 'AUTO_LOAN', 'VinFast', 120.00, 25.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000021', 'vinfast_evo', 'AUTO_LOAN', 'ABA Bank', NULL, 44.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000022', 'vinfast_feliz_ii', 'DAILY_AUTO_LOAN', 'Grab', 282.00, 1.05, 'DAY', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000023', 'vinfast_feliz_ii', 'AUTO_LOAN', 'VinFast', 150.00, 35.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000024', 'vinfast_feliz_ii', 'AUTO_LOAN', 'ABA Bank', NULL, 45.00, 'MONTH', 36),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000025', 'byd_m6', 'DAILY_AUTO_LOAN', 'Grab', 6580.00, 14.00, 'DAY', 60),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000026', 'byd_m6', 'AUTO_LOAN', 'BYD', 1000.00, 660.00, 'MONTH', 60),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000027', 'byd_m6', 'AUTO_LOAN', 'ABA Bank', NULL, 639.00, 'MONTH', 60),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000028', 'changan_eado', 'DAILY_AUTO_LOAN', 'Grab', 3380.00, 8.00, 'DAY', 60),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000029', 'changan_eado', 'AUTO_LOAN', 'Changan', 500.00, 345.00, 'MONTH', 60),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000030', 'changan_eado', 'AUTO_LOAN', 'Woori Bank', NULL, 333.00, 'MONTH', 60),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000031', 'gac_aion_y_plus', 'DAILY_AUTO_LOAN', 'Grab', 5200.00, 12.00, 'DAY', 60),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000032', 'gac_aion_y_plus', 'AUTO_LOAN', 'GAC Aion', 800.00, 525.00, 'MONTH', 60),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000033', 'gac_aion_y_plus', 'AUTO_LOAN', 'ABA Bank', NULL, 510.00, 'MONTH', 60),
    ('b7e4c2a0-6d1f-4e83-9a5c-000000000034', 'wego', 'RENT', 'WEGO', 150.00, 70.00, 'MONTH', 12)
) AS o ("id", "code", "type", "lender_name", "deposit_usd", "payment_usd", "payment_period", "term_months")
JOIN "vehicles" v ON v."code" = o."code"
ON CONFLICT DO NOTHING;

-- DEMO: VinFast Evo's brand auto-loan is made cheaper than its daily
-- auto-loan ($25 a month ≈ $0.83 a day, against $1.05 a day), so an
-- auto-loan suggestion can be shown. Not a real partner term.
UPDATE "vehicle_offers"
SET "payment_usd" = 25.00, "updated_at" = CURRENT_TIMESTAMP
WHERE "id" = 'b7e4c2a0-6d1f-4e83-9a5c-000000000020';

-- The documents Grab holds for each demo driver. Stands in for Grab's
-- records, so running this again puts them back. Mao Rithy's driving licence
-- has expired and Grab hasn't checked his registration, to show both.
INSERT INTO "driver_documents" (
    "id", "driver_id", "type", "number", "expires_on", "verified_by_grab", "updated_at"
) VALUES
    ('c3a1e5f7-2b4d-4c6e-8f1a-000000000001', '0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60', 'NATIONAL_ID', '010203040', '2031-05-14', true, CURRENT_TIMESTAMP),
    ('c3a1e5f7-2b4d-4c6e-8f1a-000000000002', '0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60', 'DRIVING_LICENCE', 'PP-118204', '2029-08-01', true, CURRENT_TIMESTAMP),
    ('c3a1e5f7-2b4d-4c6e-8f1a-000000000003', '0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60', 'VEHICLE_REGISTRATION', 'PP 1AB-2345', NULL, true, CURRENT_TIMESTAMP),
    ('c3a1e5f7-2b4d-4c6e-8f1a-000000000004', '3c8d2a71-5e4f-4b9a-8c6d-1f2e3a4b5c62', 'NATIONAL_ID', '020304050', '2030-11-02', true, CURRENT_TIMESTAMP),
    ('c3a1e5f7-2b4d-4c6e-8f1a-000000000005', '3c8d2a71-5e4f-4b9a-8c6d-1f2e3a4b5c62', 'DRIVING_LICENCE', 'PP-220977', '2028-03-19', true, CURRENT_TIMESTAMP),
    ('c3a1e5f7-2b4d-4c6e-8f1a-000000000006', '3c8d2a71-5e4f-4b9a-8c6d-1f2e3a4b5c62', 'VEHICLE_REGISTRATION', 'PP 2CD-6789', NULL, true, CURRENT_TIMESTAMP),
    ('c3a1e5f7-2b4d-4c6e-8f1a-000000000007', '5e1a9c42-7b3d-4f6e-9a8c-2d4f6b8a0c13', 'NATIONAL_ID', '030405060', '2032-01-27', true, CURRENT_TIMESTAMP),
    ('c3a1e5f7-2b4d-4c6e-8f1a-000000000008', '5e1a9c42-7b3d-4f6e-9a8c-2d4f6b8a0c13', 'DRIVING_LICENCE', 'PP-331845', '2027-09-30', true, CURRENT_TIMESTAMP),
    ('c3a1e5f7-2b4d-4c6e-8f1a-000000000009', '5e1a9c42-7b3d-4f6e-9a8c-2d4f6b8a0c13', 'VEHICLE_REGISTRATION', 'PP 3EF-1122', NULL, true, CURRENT_TIMESTAMP),
    ('c3a1e5f7-2b4d-4c6e-8f1a-000000000010', '8d2b4f61-3a5c-4e7d-8b9f-6c1e3a5d7f24', 'NATIONAL_ID', '040506070', '2029-06-08', true, CURRENT_TIMESTAMP),
    ('c3a1e5f7-2b4d-4c6e-8f1a-000000000011', '8d2b4f61-3a5c-4e7d-8b9f-6c1e3a5d7f24', 'DRIVING_LICENCE', 'PP-442310', '2026-10-31', true, CURRENT_TIMESTAMP),
    ('c3a1e5f7-2b4d-4c6e-8f1a-000000000012', '8d2b4f61-3a5c-4e7d-8b9f-6c1e3a5d7f24', 'VEHICLE_REGISTRATION', 'PP 4GH-3344', NULL, false, CURRENT_TIMESTAMP)
ON CONFLICT ("driver_id", "type") DO UPDATE SET
    "number" = EXCLUDED."number",
    "expires_on" = EXCLUDED."expires_on",
    "verified_by_grab" = EXCLUDED."verified_by_grab",
    "updated_at" = CURRENT_TIMESTAMP;

-- Two example applications for WEGO's daily auto-loan, so the admin portal
-- has something to review. Running this again never changes a decision.
INSERT INTO "loan_applications" (
    "id", "driver_id", "offer_id", "deposit_usd", "daily_payment_usd", "term_months",
    "status", "rejection_code", "rejection_document", "rejection_note",
    "reviewed_at", "created_at", "updated_at"
) VALUES
    ('d4b2f6a8-3c5e-4d7f-9a2b-000000000001', '5e1a9c42-7b3d-4f6e-9a8c-2d4f6b8a0c13',
     'b7e4c2a0-6d1f-4e83-9a5c-000000000001', 780.00, 3.00, 36,
     'PENDING', NULL, NULL, NULL,
     NULL, CURRENT_TIMESTAMP - interval '2 hours', CURRENT_TIMESTAMP),
    ('d4b2f6a8-3c5e-4d7f-9a2b-000000000002', '8d2b4f61-3a5c-4e7d-8b9f-6c1e3a5d7f24',
     'b7e4c2a0-6d1f-4e83-9a5c-000000000001', 780.00, 3.00, 36,
     'REJECTED', 'DOCUMENT_EXPIRED', 'DRIVING_LICENCE', 'It expired on 31 Oct 2026.',
     CURRENT_TIMESTAMP - interval '1 day', CURRENT_TIMESTAMP - interval '2 days', CURRENT_TIMESTAMP)
ON CONFLICT DO NOTHING;

-- Demo loans for the admin portal's Loan repayments page: drivers with
-- approved daily auto-loans, paid and missed days, reminders and a pause.
-- Dates are relative to today in Phnom Penh; running this again brings
-- the paid days up to date. Sok Dara has no loan, to show applying.
INSERT INTO "drivers" (
    "id", "phone", "name", "khmer_name", "rating", "is_online",
    "vehicle_model", "vehicle_type", "fuel_type", "km_per_day",
    "fuel_spend_per_day", "earnings_per_day", "updated_at"
) VALUES
    ('f1a2b3c4-5d6e-4f70-8a9b-000000000001', '012555014', 'Nhem Sophal', 'ញឹម សុផល', 4.70, false, 'Honda Dream', 'MOTORBIKE', 'PETROL', 70, 2.50, 14.00, CURRENT_TIMESTAMP),
    ('f1a2b3c4-5d6e-4f70-8a9b-000000000002', '096333707', 'Vann Dina', 'វ៉ាន់ ឌីណា', 4.70, false, 'Bajaj RE', 'TUK_TUK', 'PETROL', 90, 6.00, 22.00, CURRENT_TIMESTAMP),
    ('f1a2b3c4-5d6e-4f70-8a9b-000000000003', '088444919', 'Pich Sambath', 'ពេជ្រ សម្បត្តិ', 4.70, false, 'Bajaj RE', 'TUK_TUK', 'PETROL', 90, 6.00, 22.00, CURRENT_TIMESTAMP),
    ('f1a2b3c4-5d6e-4f70-8a9b-000000000004', '017222303', 'Mao Sokha', 'ម៉ៅ សុខា', 4.70, false, 'Bajaj RE', 'TUK_TUK', 'PETROL', 90, 6.00, 22.00, CURRENT_TIMESTAMP),
    ('f1a2b3c4-5d6e-4f70-8a9b-000000000005', '015777222', 'Chhay Bora', 'ឆាយ បូរ៉ា', 4.70, false, 'Bajaj RE', 'TUK_TUK', 'PETROL', 90, 6.00, 22.00, CURRENT_TIMESTAMP),
    ('f1a2b3c4-5d6e-4f70-8a9b-000000000006', '093111404', 'Chan Vuthy', 'ចាន់ វុទ្ធី', 4.70, false, 'Bajaj RE', 'TUK_TUK', 'PETROL', 90, 6.00, 22.00, CURRENT_TIMESTAMP)
ON CONFLICT ("id") DO NOTHING;

INSERT INTO "loan_applications" (
    "id", "driver_id", "offer_id", "deposit_usd", "daily_payment_usd", "term_months",
    "status", "reviewed_at", "created_at", "updated_at"
) VALUES
    ('d4b2f6a8-3c5e-4d7f-9a2b-100000000001', 'f1a2b3c4-5d6e-4f70-8a9b-000000000001', 'b7e4c2a0-6d1f-4e83-9a5c-000000000013', 320.00, 1.20, 36, 'APPROVED', (((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 75) - 1)::timestamp + interval '10 hours', (((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 75) - 2)::timestamp + interval '9 hours', CURRENT_TIMESTAMP),
    ('d4b2f6a8-3c5e-4d7f-9a2b-100000000002', 'f1a2b3c4-5d6e-4f70-8a9b-000000000002', 'b7e4c2a0-6d1f-4e83-9a5c-000000000001', 780.00, 3.00, 36, 'APPROVED', (((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 40) - 1)::timestamp + interval '10 hours', (((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 40) - 2)::timestamp + interval '9 hours', CURRENT_TIMESTAMP),
    ('d4b2f6a8-3c5e-4d7f-9a2b-100000000003', 'f1a2b3c4-5d6e-4f70-8a9b-000000000003', 'b7e4c2a0-6d1f-4e83-9a5c-000000000001', 780.00, 3.00, 36, 'APPROVED', (((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 52) - 1)::timestamp + interval '10 hours', (((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 52) - 2)::timestamp + interval '9 hours', CURRENT_TIMESTAMP),
    ('d4b2f6a8-3c5e-4d7f-9a2b-100000000004', 'f1a2b3c4-5d6e-4f70-8a9b-000000000004', 'b7e4c2a0-6d1f-4e83-9a5c-000000000001', 780.00, 3.00, 36, 'APPROVED', (((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 11) - 1)::timestamp + interval '10 hours', (((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 11) - 2)::timestamp + interval '9 hours', CURRENT_TIMESTAMP),
    ('d4b2f6a8-3c5e-4d7f-9a2b-100000000005', 'f1a2b3c4-5d6e-4f70-8a9b-000000000005', 'b7e4c2a0-6d1f-4e83-9a5c-000000000001', 780.00, 3.00, 36, 'APPROVED', (((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 20) - 1)::timestamp + interval '10 hours', (((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 20) - 2)::timestamp + interval '9 hours', CURRENT_TIMESTAMP),
    ('d4b2f6a8-3c5e-4d7f-9a2b-100000000006', 'f1a2b3c4-5d6e-4f70-8a9b-000000000006', 'b7e4c2a0-6d1f-4e83-9a5c-000000000001', 780.00, 3.00, 36, 'APPROVED', (((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 64) - 1)::timestamp + interval '10 hours', (((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 64) - 2)::timestamp + interval '9 hours', CURRENT_TIMESTAMP)
ON CONFLICT DO NOTHING;

INSERT INTO "loans" (
    "id", "application_id", "driver_id", "vehicle_id",
    "daily_payment_usd", "total_usd", "starts_on", "updated_at"
) VALUES
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000001', 'd4b2f6a8-3c5e-4d7f-9a2b-100000000001', 'f1a2b3c4-5d6e-4f70-8a9b-000000000001', (SELECT "vehicle_id" FROM "vehicle_offers" WHERE "id" = 'b7e4c2a0-6d1f-4e83-9a5c-000000000013'), 1.20, 1296.00, ((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 75), CURRENT_TIMESTAMP),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000002', 'd4b2f6a8-3c5e-4d7f-9a2b-100000000002', 'f1a2b3c4-5d6e-4f70-8a9b-000000000002', (SELECT "vehicle_id" FROM "vehicle_offers" WHERE "id" = 'b7e4c2a0-6d1f-4e83-9a5c-000000000001'), 3.00, 3240.00, ((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 40), CURRENT_TIMESTAMP),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000003', 'd4b2f6a8-3c5e-4d7f-9a2b-100000000003', 'f1a2b3c4-5d6e-4f70-8a9b-000000000003', (SELECT "vehicle_id" FROM "vehicle_offers" WHERE "id" = 'b7e4c2a0-6d1f-4e83-9a5c-000000000001'), 3.00, 3240.00, ((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 52), CURRENT_TIMESTAMP),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000004', 'd4b2f6a8-3c5e-4d7f-9a2b-100000000004', 'f1a2b3c4-5d6e-4f70-8a9b-000000000004', (SELECT "vehicle_id" FROM "vehicle_offers" WHERE "id" = 'b7e4c2a0-6d1f-4e83-9a5c-000000000001'), 3.00, 3240.00, ((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 11), CURRENT_TIMESTAMP),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000005', 'd4b2f6a8-3c5e-4d7f-9a2b-100000000005', 'f1a2b3c4-5d6e-4f70-8a9b-000000000005', (SELECT "vehicle_id" FROM "vehicle_offers" WHERE "id" = 'b7e4c2a0-6d1f-4e83-9a5c-000000000001'), 3.00, 3240.00, ((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 20), CURRENT_TIMESTAMP),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000006', 'd4b2f6a8-3c5e-4d7f-9a2b-100000000006', 'f1a2b3c4-5d6e-4f70-8a9b-000000000006', (SELECT "vehicle_id" FROM "vehicle_offers" WHERE "id" = 'b7e4c2a0-6d1f-4e83-9a5c-000000000001'), 3.00, 3240.00, ((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 64), CURRENT_TIMESTAMP)
ON CONFLICT DO NOTHING;

-- The demo drivers pay by hand, so the page has missed payments to follow.
UPDATE "loans" SET "auto_pay" = false WHERE "id" IN ('e5c3a7b9-4d6f-4e8a-9b3c-100000000001', 'e5c3a7b9-4d6f-4e8a-9b3c-100000000002', 'e5c3a7b9-4d6f-4e8a-9b3c-100000000003', 'e5c3a7b9-4d6f-4e8a-9b3c-100000000004', 'e5c3a7b9-4d6f-4e8a-9b3c-100000000005', 'e5c3a7b9-4d6f-4e8a-9b3c-100000000006');

INSERT INTO "loan_payments" ("id", "loan_id", "due_on", "amount_usd", "paid_at")
SELECT gen_random_uuid(), p.* FROM (
SELECT 'e5c3a7b9-4d6f-4e8a-9b3c-100000000001'::uuid, d::date, 1.20, d::timestamp + interval '12 hours' FROM generate_series(((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 75), (now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 15, interval '1 day') AS d
UNION ALL
SELECT 'e5c3a7b9-4d6f-4e8a-9b3c-100000000002'::uuid, d::date, 3.00, d::timestamp + interval '12 hours' FROM generate_series(((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 40), (now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 8, interval '1 day') AS d
UNION ALL
SELECT 'e5c3a7b9-4d6f-4e8a-9b3c-100000000003'::uuid, d::date, 3.00, d::timestamp + interval '12 hours' FROM generate_series(((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 52), (now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 5, interval '1 day') AS d
UNION ALL
SELECT 'e5c3a7b9-4d6f-4e8a-9b3c-100000000004'::uuid, d::date, 3.00, d::timestamp + interval '12 hours' FROM generate_series(((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 11), (now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 4, interval '1 day') AS d
UNION ALL
SELECT 'e5c3a7b9-4d6f-4e8a-9b3c-100000000005'::uuid, d::date, 3.00, d::timestamp + interval '12 hours' FROM generate_series(((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 20), (now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 3, interval '1 day') AS d
UNION ALL
SELECT 'e5c3a7b9-4d6f-4e8a-9b3c-100000000006'::uuid, d::date, 3.00, d::timestamp + interval '12 hours' FROM generate_series(((now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 64), (now() AT TIME ZONE 'Asia/Phnom_Penh')::date - 1, interval '1 day') AS d
UNION ALL
SELECT 'e5c3a7b9-4d6f-4e8a-9b3c-100000000006'::uuid, (now() AT TIME ZONE 'Asia/Phnom_Penh')::date, 3.00, now()
) AS p
ON CONFLICT ("loan_id", "due_on") DO NOTHING;

INSERT INTO "loan_reminders" ("id", "loan_id", "sent_on")
SELECT gen_random_uuid(), r.* FROM (VALUES
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000001'::uuid, (now() AT TIME ZONE 'Asia/Phnom_Penh')::date + -13),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000001'::uuid, (now() AT TIME ZONE 'Asia/Phnom_Penh')::date + -12),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000002'::uuid, (now() AT TIME ZONE 'Asia/Phnom_Penh')::date + -6),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000002'::uuid, (now() AT TIME ZONE 'Asia/Phnom_Penh')::date + -5),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000003'::uuid, (now() AT TIME ZONE 'Asia/Phnom_Penh')::date + -3),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000003'::uuid, (now() AT TIME ZONE 'Asia/Phnom_Penh')::date + -2),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000004'::uuid, (now() AT TIME ZONE 'Asia/Phnom_Penh')::date + -2),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000004'::uuid, (now() AT TIME ZONE 'Asia/Phnom_Penh')::date + -1),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000005'::uuid, (now() AT TIME ZONE 'Asia/Phnom_Penh')::date + -1),
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000005'::uuid, (now() AT TIME ZONE 'Asia/Phnom_Penh')::date + 0)
) AS r ("loan_id", "sent_on")
ON CONFLICT ("loan_id", "sent_on") DO NOTHING;

-- Pich Sambath's pause, agreed today the first time this runs.
INSERT INTO "loan_calls" ("id", "loan_id", "called_on", "result", "note", "plan_type", "plan_ends_on", "pause_reason")
SELECT gen_random_uuid(), c."loan_id"::uuid, c."called_on", c."result"::"CallResult", c."note", c."plan_type"::"LoanPlanType", c."plan_ends_on", c."pause_reason"::"PauseReason"
FROM (VALUES
    ('e5c3a7b9-4d6f-4e8a-9b3c-100000000003', (now() AT TIME ZONE 'Asia/Phnom_Penh')::date, 'REACHED', 'Tuk-tuk is in the garage.', 'PAUSE', (now() AT TIME ZONE 'Asia/Phnom_Penh')::date + 5, 'REPAIR')
) AS c ("loan_id", "called_on", "result", "note", "plan_type", "plan_ends_on", "pause_reason")
WHERE NOT EXISTS (SELECT 1 FROM "loan_calls" x WHERE x."loan_id" = c."loan_id"::uuid);


-- One showroom per partner company, where drivers collect vehicles. Staff
-- can add and edit more in the admin portal; this never changes theirs.
INSERT INTO "showrooms" ("id", "company_id", "name", "address", "updated_at")
SELECT s."id"::uuid, c."id", s."name", s."address", s."updated_at"
FROM (VALUES
    ('a9d1c3e5-7b2f-4a68-9c0e-000000001001', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1001', 'WEGO shop, Toul Kork', 'St. 289, Toul Kork, Phnom Penh', CURRENT_TIMESTAMP),
    ('a9d1c3e5-7b2f-4a68-9c0e-000000001002', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1002', 'Chetak showroom, Chamkar Mon', 'Norodom Blvd, Chamkar Mon, Phnom Penh', CURRENT_TIMESTAMP),
    ('a9d1c3e5-7b2f-4a68-9c0e-000000001003', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1003', 'BYD showroom, Sen Sok', 'Russian Federation Blvd, Sen Sok, Phnom Penh', CURRENT_TIMESTAMP),
    ('a9d1c3e5-7b2f-4a68-9c0e-000000001004', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1004', 'Changan showroom, Chroy Changvar', 'National Road 6A, Chroy Changvar, Phnom Penh', CURRENT_TIMESTAMP),
    ('a9d1c3e5-7b2f-4a68-9c0e-000000001005', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1005', 'GAC Aion showroom, Daun Penh', 'Preah Sisowath Quay, Daun Penh, Phnom Penh', CURRENT_TIMESTAMP),
    ('a9d1c3e5-7b2f-4a68-9c0e-000000001006', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1006', 'TVS shop, Meanchey', 'Monivong Blvd, Meanchey, Phnom Penh', CURRENT_TIMESTAMP),
    ('a9d1c3e5-7b2f-4a68-9c0e-000000001007', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1007', 'Mahindra shop, Russey Keo', 'St. 598, Russey Keo, Phnom Penh', CURRENT_TIMESTAMP),
    ('a9d1c3e5-7b2f-4a68-9c0e-000000001008', '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1008', 'VinFast showroom, Chamkar Mon', 'Mao Tse Toung Blvd, Chamkar Mon, Phnom Penh', CURRENT_TIMESTAMP)
) AS s ("id", "company_id", "name", "address", "updated_at")
JOIN "partner_companies" c ON c."id" = s."company_id"::uuid
ON CONFLICT DO NOTHING;

-- The demo loans' vehicles were collected the day before their loans
-- started, at their partner's first showroom.
UPDATE "loan_applications" a
SET "pickup_on" = l."starts_on" - 1,
    "picked_up_on" = l."starts_on" - 1,
    "pickup_showroom_id" = (
        SELECT s."id" FROM "showrooms" s
        JOIN "vehicles" v ON v."company_id" = s."company_id"
        WHERE v."id" = l."vehicle_id"
        ORDER BY s."created_at", s."name" LIMIT 1
    )
FROM "loans" l
WHERE l."application_id" = a."id" AND a."pickup_showroom_id" IS NULL;
