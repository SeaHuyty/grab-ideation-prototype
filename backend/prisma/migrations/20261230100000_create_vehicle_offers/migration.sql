-- CreateEnum
CREATE TYPE "OfferType" AS ENUM ('DAILY_AUTO_LOAN', 'AUTO_LOAN', 'RENT');

-- CreateEnum
CREATE TYPE "PaymentPeriod" AS ENUM ('DAY', 'MONTH');

-- CreateTable
CREATE TABLE "vehicle_offers" (
    "id" UUID NOT NULL,
    "vehicle_id" UUID NOT NULL,
    "type" "OfferType" NOT NULL,
    "lender_name" TEXT NOT NULL,
    "deposit_usd" DECIMAL(10,2),
    "payment_usd" DECIMAL(10,2) NOT NULL,
    "payment_period" "PaymentPeriod" NOT NULL,
    "term_months" INTEGER NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "vehicle_offers_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "vehicle_offers_vehicle_id_idx" ON "vehicle_offers"("vehicle_id");

-- AddForeignKey
ALTER TABLE "vehicle_offers" ADD CONSTRAINT "vehicle_offers_vehicle_id_fkey" FOREIGN KEY ("vehicle_id") REFERENCES "vehicles"("id") ON DELETE CASCADE ON UPDATE CASCADE;
