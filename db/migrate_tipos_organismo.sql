-- Clasifica los 133 registros de origen del directorio en tipos de organismo.
-- Los grupos siguen la tabla de sedes unificadas y sus fuente_ids.
-- Ejecutar con respaldo previo; la transaccion se revierte si falta algun registro.

BEGIN;

CREATE TEMP TABLE tipos_organismo_suministrados (
    fuente_id integer PRIMARY KEY,
    tipo_organismo varchar NOT NULL
) ON COMMIT DROP;

INSERT INTO tipos_organismo_suministrados (fuente_id, tipo_organismo)
SELECT fuente_id, tipos.tipo_organismo
FROM (
    VALUES
        ('INAMUJER', ARRAY[4, 125, 126, 128, 129, 130, 131, 127]::integer[]),
        ('MINISTERIO', ARRAY[86, 88, 90, 91, 110, 112, 113, 114, 119, 121, 123, 124]::integer[]),
        ('CAFIM', ARRAY[1, 6, 8, 9, 20, 21, 24, 25, 27, 29, 30, 31, 33, 34, 35, 48, 49, 52, 53, 59, 60, 63, 66, 67, 68, 69, 70, 71, 72, 73, 74, 92, 93, 94, 116, 117, 118]::integer[]),
        ('CAFIM_UAIM', ARRAY[14]::integer[]),
        ('UAIM', ARRAY[19, 41, 42, 43, 64, 65, 76, 77, 78, 79, 80, 83, 84]::integer[]),
        ('CIAC', ARRAY[81, 82, 85, 109]::integer[]),
        ('INSTITUTO_MUJER', ARRAY[10, 11, 12, 13, 22, 40, 44, 45, 46, 54, 75, 115, 120, 133]::integer[]),
        ('CENTRO_MUNICIPAL_MUJER', ARRAY[15, 16, 17, 18, 50]::integer[]),
        ('JUSTICIA_DEFENSORIA', ARRAY[5, 7, 37, 38, 39, 55, 56, 57, 58, 61, 62, 87, 89, 98, 99, 100, 101, 102, 103, 104, 105, 122]::integer[]),
        ('GOBIERNO_LOCAL', ARRAY[2, 3, 28, 32, 36, 132]::integer[]),
        ('GOBIERNO_REGIONAL', ARRAY[26]::integer[]),
        ('CASA_MUJER', ARRAY[23, 47]::integer[]),
        ('SALUD_MATERNO', ARRAY[96, 97, 106]::integer[]),
        ('BANMUJER', ARRAY[51]::integer[]),
        ('AUTOGOBIERNO_COMUNAL', ARRAY[95, 107, 108]::integer[]),
        ('FUNDACION_ENLACE', ARRAY[111]::integer[])
) AS tipos(tipo_organismo, fuente_ids)
CROSS JOIN LATERAL unnest(tipos.fuente_ids) AS ids(fuente_id);

DO $$
BEGIN
    IF (SELECT count(*) FROM tipos_organismo_suministrados) <> 133
       OR (SELECT count(DISTINCT fuente_id) FROM tipos_organismo_suministrados) <> 133
       OR (SELECT min(fuente_id) FROM tipos_organismo_suministrados) <> 1
       OR (SELECT max(fuente_id) FROM tipos_organismo_suministrados) <> 133 THEN
        RAISE EXCEPTION 'La clasificacion debe contener una sola categoria para cada fuente_id del 1 al 133.';
    END IF;

    IF to_regclass('public.centros') IS NULL THEN
        RAISE EXCEPTION 'No existe public.centros. No se modifico ningun dato.';
    END IF;

    IF (
        SELECT count(*)
        FROM tipos_organismo_suministrados t
        JOIN centros c
          ON c.fuente = 'DIRECTORIO'
         AND c.tipo_registro = 'DIRECTORIO'
         AND c.fuente_id = t.fuente_id
    ) <> 133 THEN
        RAISE EXCEPTION 'No se encontraron los 133 fuente_id del directorio; revise insert_directorios.sql y data_centros.sql.';
    END IF;
END;
$$;

DO $$
DECLARE
    restriccion record;
BEGIN
    FOR restriccion IN
        SELECT conname
        FROM pg_constraint
        WHERE conrelid = 'public.centros'::regclass
          AND contype = 'c'
          AND pg_get_constraintdef(oid) ILIKE '%tipo_organismo%'
    LOOP
        EXECUTE format('ALTER TABLE public.centros DROP CONSTRAINT %I', restriccion.conname);
    END LOOP;
END;
$$;

UPDATE centros c
SET tipo_organismo = t.tipo_organismo
FROM tipos_organismo_suministrados t
WHERE c.fuente = 'DIRECTORIO'
  AND c.tipo_registro = 'DIRECTORIO'
  AND c.fuente_id = t.fuente_id;

UPDATE centros
SET tipo_organismo = 'JUSTICIA_DEFENSORIA'
WHERE tipo_registro = 'DIRECTORIO'
  AND fuente = 'ADMIN'
  AND tipo_organismo IS NULL
  AND nombre ILIKE '%Defensora Nacional%';

DO $$
DECLARE
    tipos_antiguos text;
    centros_sin_tipo integer;
BEGIN
    SELECT string_agg(format('%s (%s/%s)', id, tipo_registro, fuente_id), ', ')
    INTO tipos_antiguos
    FROM centros
    WHERE tipo_organismo = 'OTRA';

    IF tipos_antiguos IS NOT NULL THEN
        RAISE EXCEPTION 'Quedan centros con tipo_organismo OTRA sin clasificar: %', tipos_antiguos;
    END IF;

    SELECT count(*) INTO centros_sin_tipo
    FROM centros
    WHERE tipo_organismo IS NULL;

    IF centros_sin_tipo > 0 THEN
        RAISE EXCEPTION 'Quedan % centros sin tipo_organismo. Clasifiquelos antes de aplicar la restriccion.', centros_sin_tipo;
    END IF;
END;
$$;

ALTER TABLE public.centros
    ADD CONSTRAINT centros_tipo_organismo_check CHECK (
        tipo_organismo IN (
            'INAMUJER',
            'MINISTERIO',
            'CAFIM',
            'CAFIM_UAIM',
            'UAIM',
            'CIAC',
            'INSTITUTO_MUJER',
            'CENTRO_MUNICIPAL_MUJER',
            'JUSTICIA_DEFENSORIA',
            'GOBIERNO_LOCAL',
            'GOBIERNO_REGIONAL',
            'CASA_MUJER',
            'SALUD_MATERNO',
            'BANMUJER',
            'AUTOGOBIERNO_COMUNAL',
            'FUNDACION_ENLACE'
        )
    );

SELECT tipo_organismo, count(*) AS centros
FROM centros
WHERE fuente = 'DIRECTORIO'
  AND tipo_registro = 'DIRECTORIO'
  AND fuente_id BETWEEN 1 AND 133
GROUP BY tipo_organismo
ORDER BY tipo_organismo;

COMMIT;
