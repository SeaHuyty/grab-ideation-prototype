-- CreateTable
CREATE TABLE "test_drive_events" (
    "id" UUID NOT NULL,
    "title_en" TEXT NOT NULL,
    "title_km" TEXT NOT NULL,
    "poster_url" TEXT NOT NULL,
    "place_en" TEXT NOT NULL,
    "place_km" TEXT NOT NULL,
    "maps_query" TEXT NOT NULL,
    "starts_on" DATE,
    "ends_on" DATE NOT NULL,
    "opens_at" TEXT NOT NULL,
    "closes_at" TEXT NOT NULL,
    "models_en" TEXT NOT NULL,
    "models_km" TEXT NOT NULL,
    "booking_needed" BOOLEAN NOT NULL,
    "bring_en" TEXT NOT NULL,
    "bring_km" TEXT NOT NULL,
    "closed_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "test_drive_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ev_videos" (
    "id" UUID NOT NULL,
    "title_en" TEXT NOT NULL,
    "title_km" TEXT NOT NULL,
    "source_en" TEXT NOT NULL,
    "source_km" TEXT NOT NULL,
    "duration" TEXT NOT NULL,
    "thumbnail_url" TEXT NOT NULL,
    "video_url" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "ev_videos_pkey" PRIMARY KEY ("id")
);
