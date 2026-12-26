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
