-- Actualiza las parroquias de los centros del directorio.
-- Requiere create_table.sql, inster_data.sql, parroquias.sql e insert_directorios.sql.
-- Usa fuente_id (1-133), porque data_centros.sql reemplaza las descripciones originales.
-- Si una parroquia sugerida no existe en el municipio, asigna "Por Confirmar".

BEGIN;

CREATE TEMP TABLE parroquias_centros_solicitadas (
    fuente_ids integer[] NOT NULL,
    estado_id integer NOT NULL,
    municipio_id integer NOT NULL,
    parroquia_sugerida varchar
) ON COMMIT DROP;

INSERT INTO parroquias_centros_solicitadas
    (fuente_ids, estado_id, municipio_id, parroquia_sugerida)
VALUES
    (ARRAY[100, 102, 103], 1, 1, NULL),
    (ARRAY[95], 1, 1, 'Antímano'),
    (ARRAY[97], 1, 1, 'Caricuao'),
    (ARRAY[98, 104, 107], 1, 1, 'Catedral'),
    (ARRAY[96], 1, 1, 'El Valle'),
    (ARRAY[105], 1, 1, 'La Candelaria'),
    (ARRAY[108], 1, 1, 'La Pastora'),
    (ARRAY[99], 1, 1, 'Macarao'),
    (ARRAY[106], 1, 1, 'San Juan'),
    (ARRAY[101], 1, 1, 'San Pedro'),
    (ARRAY[109], 1, 1, 'Sucre'),
    (ARRAY[4], 2, 4, NULL),
    (ARRAY[5], 2, 13, 'Edmundo Barrios'),
    (ARRAY[6], 2, 14, NULL),
    -- El municipio 15 es Guanipa; Edmundo Barrios no se asigna si no pertenece a ese municipio.
    (ARRAY[7], 2, 15, 'Edmundo Barrios'),
    (ARRAY[8], 2, 20, NULL),
    (ARRAY[10], 3, 23, 'Achaguas'),
    (ARRAY[11], 3, 25, 'Guasdualito'),
    (ARRAY[13], 3, 27, 'Elorza'),
    (ARRAY[12], 3, 28, 'San Fernando'),
    (ARRAY[9], 3, 29, NULL),
    (ARRAY[15], 4, 30, NULL),
    (ARRAY[14, 19], 4, 30, 'Las Delicias'),
    (ARRAY[16], 4, 35, NULL),
    (ARRAY[18], 4, 42, NULL),
    (ARRAY[17], 4, 46, NULL),
    (ARRAY[20, 21, 24, 25], 5, 49, NULL),
    (ARRAY[22], 5, 51, 'Santa Bárbara'),
    (ARRAY[23], 5, 53, NULL),
    (ARRAY[27, 29, 30, 31, 34, 35], 6, 60, NULL),
    (ARRAY[28, 33, 36], 6, 62, NULL),
    (ARRAY[32], 6, 65, NULL),
    (ARRAY[26], 6, 68, 'Santa Elena de Uairén'),
    (ARRAY[40], 7, 77, NULL),
    (ARRAY[37, 38, 39], 7, 79, 'La Candelaria'),
    (ARRAY[41, 42, 43], 8, 90, 'San Carlos de Austria'),
    (ARRAY[51], 9, 97, 'Carirubana'),
    (ARRAY[50], 9, 102, 'Mene de Mauroa'),
    (ARRAY[48, 49], 9, 103, NULL),
    (ARRAY[54], 10, 119, 'Valle de la Pascua'),
    (ARRAY[52, 53], 10, 124, 'San Juan de los Morros'),
    (ARRAY[59, 60], 11, 135, NULL),
    (ARRAY[61, 62], 11, 135, 'Catedral'),
    (ARRAY[64, 65], 11, 140, 'Siquisique'),
    (ARRAY[63], 11, 142, 'Sarare'),
    (ARRAY[66, 67, 68, 69, 70, 71], 12, 150, NULL),
    (ARRAY[75], 13, 166, 'Caucagua'),
    (ARRAY[72, 74], 13, 167, 'Higuerote'),
    (ARRAY[76], 13, 168, 'Los Teques'),
    (ARRAY[81, 82, 85], 13, 170, 'Ocumare del Tuy'),
    (ARRAY[77], 13, 172, 'Santa Lucía del Tuy'),
    (ARRAY[78, 79], 13, 173, 'Guarenas'),
    (ARRAY[80, 84], 13, 175, 'Cúa'),
    (ARRAY[83], 13, 182, 'Carrizal'),
    (ARRAY[73], 13, 183, 'Chacao'),
    (ARRAY[86, 88], 14, 193, NULL),
    (ARRAY[87, 89], 14, 193, 'Boquerón'),
    (ARRAY[90], 15, 200, 'La Asunción'),
    (ARRAY[91], 15, 201, 'San Juan Bautista'),
    (ARRAY[92, 93, 94], 16, 213, 'Guanare'),
    (ARRAY[111], 17, 227, NULL),
    (ARRAY[115], 17, 231, 'Cariaco'),
    (ARRAY[110, 112, 113, 114], 17, 233, NULL),
    (ARRAY[117, 118], 18, 247, NULL),
    (ARRAY[116], 18, 251, NULL),
    (ARRAY[121], 19, 270, NULL),
    (ARRAY[120], 19, 275, 'Boconó'),
    (ARRAY[119], 19, 288, NULL),
    (ARRAY[122, 123, 124], 20, 292, 'San Felipe'),
    (ARRAY[133], 21, 306, NULL),
    (ARRAY[125, 126, 128, 129], 21, 307, NULL),
    (ARRAY[131, 132], 21, 310, NULL),
    (ARRAY[130], 21, 318, NULL),
    (ARRAY[127], 21, 320, NULL),
    (ARRAY[1], 22, 324, 'Fernando Girón Tovar'),
    (ARRAY[2], 22, 327, 'Casiquiare'),
    (ARRAY[3], 22, 329, 'San Juan de Manapiare'),
    (ARRAY[44, 45, 46], 23, 331, 'San José'),
    (ARRAY[47], 23, 332, 'Pedernales'),
    (ARRAY[55, 56, 57, 58], 24, 335, NULL);

CREATE TEMP TABLE parroquias_centros_por_fuente ON COMMIT DROP AS
SELECT
    fuente_id,
    s.estado_id,
    s.municipio_id,
    s.parroquia_sugerida
FROM parroquias_centros_solicitadas s
CROSS JOIN LATERAL unnest(s.fuente_ids) AS ids(fuente_id);

DO $$
DECLARE
    fuente_ids_faltantes text;
    fuente_ids_con_ubicacion_incorrecta text;
BEGIN
    IF (SELECT count(*) FROM parroquias_centros_por_fuente) <> 133
       OR (SELECT count(DISTINCT fuente_id) FROM parroquias_centros_por_fuente) <> 133
       OR (SELECT min(fuente_id) FROM parroquias_centros_por_fuente) <> 1
       OR (SELECT max(fuente_id) FROM parroquias_centros_por_fuente) <> 133 THEN
        RAISE EXCEPTION 'El mapeo debe incluir exactamente los fuente_id del directorio del 1 al 133.';
    END IF;

    SELECT string_agg(s.fuente_id::text, ', ' ORDER BY s.fuente_id)
    INTO fuente_ids_faltantes
    FROM parroquias_centros_por_fuente s
    LEFT JOIN centros c
      ON c.fuente = 'DIRECTORIO'
     AND c.tipo_registro = 'DIRECTORIO'
     AND c.fuente_id = s.fuente_id
    WHERE c.id IS NULL;

    IF fuente_ids_faltantes IS NOT NULL THEN
        RAISE EXCEPTION 'No se encontraron centros para fuente_id: %', fuente_ids_faltantes
            USING HINT = 'Ejecute insert_directorios.sql y data_centros.sql antes de esta migración.';
    END IF;

    SELECT string_agg(s.fuente_id::text, ', ' ORDER BY s.fuente_id)
    INTO fuente_ids_con_ubicacion_incorrecta
    FROM parroquias_centros_por_fuente s
    JOIN centros c
      ON c.fuente = 'DIRECTORIO'
     AND c.tipo_registro = 'DIRECTORIO'
     AND c.fuente_id = s.fuente_id
    JOIN municipios m ON m.id = c.municipio_id
    WHERE c.estado_id <> s.estado_id
       OR c.municipio_id <> s.municipio_id
       OR m.estado_id <> s.estado_id;

    IF fuente_ids_con_ubicacion_incorrecta IS NOT NULL THEN
        RAISE EXCEPTION 'Ubicación no coincide para fuente_id: %', fuente_ids_con_ubicacion_incorrecta
            USING HINT = 'Revise los estado_id y municipio_id de data_centros.sql.';
    END IF;
END $$;

INSERT INTO parroquias (nombre, municipio_id)
SELECT DISTINCT 'Por Confirmar', municipio_id
FROM parroquias_centros_por_fuente
ON CONFLICT (municipio_id, nombre) DO NOTHING;

UPDATE centros c
SET parroquia_id = COALESCE(parroquia_sugerida.id, parroquia_pendiente.id)
FROM parroquias_centros_por_fuente s
JOIN parroquias parroquia_pendiente
  ON parroquia_pendiente.municipio_id = s.municipio_id
 AND parroquia_pendiente.nombre = 'Por Confirmar'
LEFT JOIN parroquias parroquia_sugerida
  ON parroquia_sugerida.municipio_id = s.municipio_id
 AND parroquia_sugerida.nombre = s.parroquia_sugerida
WHERE c.fuente = 'DIRECTORIO'
  AND c.tipo_registro = 'DIRECTORIO'
  AND c.fuente_id = s.fuente_id;

COMMIT;
