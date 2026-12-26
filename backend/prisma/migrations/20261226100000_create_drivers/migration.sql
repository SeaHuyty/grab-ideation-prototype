-- CreateEnum
CREATE TYPE "VehicleType" AS ENUM ('TUK_TUK', 'MOTORBIKE', 'CAR');

-- CreateEnum
CREATE TYPE "FuelType" AS ENUM ('PETROL', 'DIESEL', 'LPG', 'ELECTRIC');

-- CreateTable
CREATE TABLE "drivers" (
    "id" UUID NOT NULL,
    "phone" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "khmer_name" TEXT NOT NULL,
    "rating" DECIMAL(3,2) NOT NULL,
    "is_online" BOOLEAN NOT NULL DEFAULT false,
    "vehicle_model" TEXT NOT NULL,
    "vehicle_type" "VehicleType" NOT NULL,
    "fuel_type" "FuelType" NOT NULL,
    "km_per_day" INTEGER NOT NULL,
    "fuel_spend_per_day" DECIMAL(8,2) NOT NULL,
    "earnings_per_day" DECIMAL(8,2) NOT NULL,
    "switch_save_consent_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "drivers_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "drivers_phone_key" ON "drivers"("phone");
