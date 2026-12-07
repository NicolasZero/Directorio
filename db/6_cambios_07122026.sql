BEGIN;
-- Archivo de ejemplo. No es necesario ejecutar


ALTER TABLE news
   ADD COLUMN IF NOT EXISTS status varchar NOT NULL DEFAULT 'Publicado';

ALTER TABLE news
   ADD COLUMN IF NOT EXISTS carousel_images text[] NOT NULL DEFAULT '{}';

ALTER TABLE denounce_cases
    ADD COLUMN IF NOT EXISTS priority varchar(10) NOT NULL DEFAULT 'Media';

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'denounce_cases_priority_check'
          AND conrelid = 'denounce_cases'::regclass
    ) THEN
        ALTER TABLE denounce_cases
            ADD CONSTRAINT denounce_cases_priority_check
            CHECK (priority IN ('Baja', 'Media', 'Alta'));
    END IF;
END
$$;

UPDATE denounce_cases
SET priority = 'Alta'
WHERE (form_data->>'age') ~ '^[0-9]+$'
  AND (form_data->>'age')::integer < 17
  AND priority <> 'Alta';

COMMIT;