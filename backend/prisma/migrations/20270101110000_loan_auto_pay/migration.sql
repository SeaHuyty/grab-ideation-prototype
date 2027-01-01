-- Drivers choose between auto-pay from their earnings and tapping Pay.

-- AlterTable
ALTER TABLE "loans" ADD COLUMN "auto_pay" BOOLEAN NOT NULL DEFAULT true,
ADD COLUMN "auto_pay_since" DATE;

-- Existing loans pay automatically from their first day.
UPDATE "loans" SET "auto_pay_since" = "starts_on";
