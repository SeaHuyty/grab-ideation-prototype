-- CreateEnum
CREATE TYPE "LoanPlanType" AS ENUM ('CATCH_UP', 'PAUSE');

-- CreateEnum
CREATE TYPE "PauseReason" AS ENUM ('ILLNESS', 'REPAIR');

-- CreateEnum
CREATE TYPE "CallResult" AS ENUM ('REACHED', 'NO_ANSWER');

-- CreateTable
CREATE TABLE "loans" (
    "id" UUID NOT NULL,
    "application_id" UUID NOT NULL,
    "driver_id" UUID NOT NULL,
    "vehicle_id" UUID NOT NULL,
    "daily_payment_usd" DECIMAL(10,2) NOT NULL,
    "total_usd" DECIMAL(10,2) NOT NULL,
    "starts_on" DATE NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "loans_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "loan_payments" (
    "id" UUID NOT NULL,
    "loan_id" UUID NOT NULL,
    "due_on" DATE NOT NULL,
    "amount_usd" DECIMAL(10,2) NOT NULL,
    "paid_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "loan_payments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "loan_calls" (
    "id" UUID NOT NULL,
    "loan_id" UUID NOT NULL,
    "called_on" DATE NOT NULL,
    "result" "CallResult" NOT NULL,
    "note" TEXT NOT NULL,
    "plan_type" "LoanPlanType",
    "plan_ends_on" DATE,
    "pause_reason" "PauseReason",
    "admin_id" UUID,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "loan_calls_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "loan_reminders" (
    "id" UUID NOT NULL,
    "loan_id" UUID NOT NULL,
    "sent_on" DATE NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "loan_reminders_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "loans_application_id_key" ON "loans"("application_id");

-- CreateIndex
CREATE INDEX "loans_driver_id_idx" ON "loans"("driver_id");

-- CreateIndex
CREATE INDEX "loan_payments_loan_id_paid_at_idx" ON "loan_payments"("loan_id", "paid_at");

-- CreateIndex
CREATE UNIQUE INDEX "loan_payments_loan_id_due_on_key" ON "loan_payments"("loan_id", "due_on");

-- CreateIndex
CREATE INDEX "loan_calls_loan_id_created_at_idx" ON "loan_calls"("loan_id", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "loan_reminders_loan_id_sent_on_key" ON "loan_reminders"("loan_id", "sent_on");

-- AddForeignKey
ALTER TABLE "loans" ADD CONSTRAINT "loans_application_id_fkey" FOREIGN KEY ("application_id") REFERENCES "loan_applications"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "loans" ADD CONSTRAINT "loans_driver_id_fkey" FOREIGN KEY ("driver_id") REFERENCES "drivers"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "loans" ADD CONSTRAINT "loans_vehicle_id_fkey" FOREIGN KEY ("vehicle_id") REFERENCES "vehicles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "loan_payments" ADD CONSTRAINT "loan_payments_loan_id_fkey" FOREIGN KEY ("loan_id") REFERENCES "loans"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "loan_calls" ADD CONSTRAINT "loan_calls_loan_id_fkey" FOREIGN KEY ("loan_id") REFERENCES "loans"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "loan_calls" ADD CONSTRAINT "loan_calls_admin_id_fkey" FOREIGN KEY ("admin_id") REFERENCES "admins"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "loan_reminders" ADD CONSTRAINT "loan_reminders_loan_id_fkey" FOREIGN KEY ("loan_id") REFERENCES "loans"("id") ON DELETE CASCADE ON UPDATE CASCADE;


-- Loans for applications approved before repayments existed. They start the
-- day after the approval, in Phnom Penh.
INSERT INTO "loans" (
    "id", "application_id", "driver_id", "vehicle_id",
    "daily_payment_usd", "total_usd", "starts_on", "updated_at"
)
SELECT
    gen_random_uuid(), a."id", a."driver_id", o."vehicle_id",
    a."daily_payment_usd", a."daily_payment_usd" * a."term_months" * 30,
    (a."reviewed_at" AT TIME ZONE 'Asia/Phnom_Penh')::date + 1, CURRENT_TIMESTAMP
FROM "loan_applications" a
JOIN "vehicle_offers" o ON o."id" = a."offer_id"
WHERE a."status" = 'APPROVED' AND a."reviewed_at" IS NOT NULL;
