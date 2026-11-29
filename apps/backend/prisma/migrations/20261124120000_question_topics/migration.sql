-- P8c (ADR-0020, 07 §5.9, 08 §8.1): what a round is about, for room filters. Empty = General only.
ALTER TABLE "questions" ADD COLUMN "topics" TEXT[] DEFAULT ARRAY[]::TEXT[];

-- Topic names from bundle manifests; never deleted, rooms hold slugs.
CREATE TABLE "question_topics" (
    "slug" TEXT NOT NULL,
    "names" JSONB NOT NULL,

    CONSTRAINT "question_topics_pkey" PRIMARY KEY ("slug")
);

-- `topics && $1` (any of the room's topics) in content selection.
CREATE INDEX "questions_topics_idx" ON "questions" USING GIN ("topics");
