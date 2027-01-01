-- A rejection now has a reason the app can show in the driver's language,
-- the document it's about, and an optional note from staff.

-- CreateEnum
CREATE TYPE "RejectionReason" AS ENUM ('DOCUMENT_EXPIRED', 'DOCUMENT_NOT_VERIFIED', 'PAYMENT_TOO_HIGH', 'NOT_ENOUGH_HISTORY', 'OTHER');

-- AlterTable
ALTER TABLE "loan_applications"
ADD COLUMN "rejection_code" "RejectionReason",
ADD COLUMN "rejection_document" "DriverDocumentType",
ADD COLUMN "rejection_note" TEXT;

-- Keeps what staff already wrote, as the note of an "other" reason.
UPDATE "loan_applications"
SET "rejection_code" = 'OTHER', "rejection_note" = "rejection_reason"
WHERE "rejection_reason" IS NOT NULL;

-- AlterTable
ALTER TABLE "loan_applications" DROP COLUMN "rejection_reason";
