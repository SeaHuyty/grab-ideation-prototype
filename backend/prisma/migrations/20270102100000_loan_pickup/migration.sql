-- AlterTable
ALTER TABLE "loan_applications" ADD COLUMN     "picked_up_on" DATE,
ADD COLUMN     "pickup_on" DATE,
ADD COLUMN     "pickup_showroom_id" UUID;

-- CreateTable
CREATE TABLE "showrooms" (
    "id" UUID NOT NULL,
    "company_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "address" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "showrooms_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "showrooms_company_id_idx" ON "showrooms"("company_id");

-- AddForeignKey
ALTER TABLE "loan_applications" ADD CONSTRAINT "loan_applications_pickup_showroom_id_fkey" FOREIGN KEY ("pickup_showroom_id") REFERENCES "showrooms"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "showrooms" ADD CONSTRAINT "showrooms_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "partner_companies"("id") ON DELETE CASCADE ON UPDATE CASCADE;


-- Loans that already exist were started at approval: count their vehicles
-- as collected the day before the loan's first day.
UPDATE "loan_applications" a
SET "pickup_on" = l."starts_on" - 1, "picked_up_on" = l."starts_on" - 1
FROM "loans" l
WHERE l."application_id" = a."id";
