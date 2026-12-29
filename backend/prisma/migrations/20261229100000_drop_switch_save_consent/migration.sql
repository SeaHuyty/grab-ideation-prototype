-- Switch & Save no longer asks for a separate consent.
-- AlterTable
ALTER TABLE "drivers" DROP COLUMN "switch_save_consent_at";
