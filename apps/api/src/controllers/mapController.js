import query from '../database/postgre.js'

export const getMapCenters = async (_request, reply) => {
  try {
    const response = await query(`
      WITH map_centers AS (
        SELECT
          c.id,
          c.nombre,
          c.descripcion,
          c.organismo,
          c.tipo_organismo,
          1::integer AS cantidad,
          jsonb_build_array(
            jsonb_build_object('id', c.id, 'tipo_organismo', c.tipo_organismo)
          ) AS tipos_organismo,
          c.direccion,
          ARRAY(
            SELECT image_url
            FROM (
              SELECT NULLIF(BTRIM(image_url), '') AS image_url, image_order
              FROM unnest(ARRAY[c.foto, c.foto2]) WITH ORDINALITY AS images(image_url, image_order)
            ) ordered_images
            WHERE image_url IS NOT NULL
            GROUP BY image_url
            ORDER BY MIN(image_order)
            LIMIT 2
          ) AS fotos,
          COALESCE(p.nombre, 'No indicada') AS parroquia,
          '[]'::json AS defensoras,
          m.nombre AS municipio,
          e.nombre AS estado,
          c.latitud::double precision AS latitud,
          c.longitud::double precision AS longitud,
          c.calificacion::double precision AS calificacion
        FROM centros c
        JOIN municipios m ON m.id = c.municipio_id
        JOIN estados e ON e.id = m.estado_id
        LEFT JOIN parroquias p ON p.id = c.parroquia_id
        WHERE c.latitud IS NOT NULL
          AND c.longitud IS NOT NULL
          AND c.tipo_registro = 'MAPA'
          AND c.eliminado = false

        UNION ALL

        SELECT
          MIN(c.id) AS id,
          STRING_AGG(DISTINCT COALESCE(NULLIF(BTRIM(c.organismo), ''), c.nombre), ' / '
            ORDER BY COALESCE(NULLIF(BTRIM(c.organismo), ''), c.nombre)) AS nombre,
          STRING_AGG(DISTINCT NULLIF(BTRIM(c.descripcion), ''), ' '
            ORDER BY NULLIF(BTRIM(c.descripcion), '')) AS descripcion,
          STRING_AGG(DISTINCT COALESCE(NULLIF(BTRIM(c.organismo), ''), c.nombre), ' / '
            ORDER BY COALESCE(NULLIF(BTRIM(c.organismo), ''), c.nombre)) AS organismo,
          CASE
            WHEN COUNT(DISTINCT c.tipo_organismo) = 1 THEN MAX(c.tipo_organismo)
            ELSE 'MIXTO'
          END AS tipo_organismo,
          COUNT(DISTINCT c.id)::integer AS cantidad,
          jsonb_agg(DISTINCT jsonb_build_object('id', c.id, 'tipo_organismo', c.tipo_organismo)) AS tipos_organismo,
          MAX(c.direccion) AS direccion,
          ARRAY(
            SELECT image_url
            FROM (
              SELECT
                NULLIF(BTRIM(photo.foto), '') AS image_url,
                photo_center.id AS center_id,
                photo.image_order
              FROM centros photo_center
              CROSS JOIN LATERAL (VALUES
                (photo_center.foto, 1),
                (photo_center.foto2, 2)
              ) AS photo(foto, image_order)
              WHERE photo_center.tipo_registro = 'DIRECTORIO'
                AND photo_center.publicado = true
                AND photo_center.municipio_id = m.id
                AND photo_center.latitud = c.latitud
                AND photo_center.longitud = c.longitud
                AND LOWER(BTRIM(photo_center.direccion)) = LOWER(BTRIM(MAX(c.direccion)))
            ) grouped_urls
            WHERE image_url IS NOT NULL
            GROUP BY image_url
            ORDER BY MIN(center_id), MIN(image_order)
            LIMIT 2
          ) AS fotos,
          COALESCE(MAX(p.nombre), 'No indicada') AS parroquia,
          COALESCE(
            json_agg(
              jsonb_build_object(
                'id', d.id,
                'centro_id', c.id,
                'nombre', c.nombre,
                'telefono', d.telefono,
                'correo', d.correo
              )
              ORDER BY d.id
            ) FILTER (WHERE d.id IS NOT NULL),
            '[]'::json
          ) AS defensoras,
          m.nombre AS municipio,
          e.nombre AS estado,
          c.latitud::double precision AS latitud,
          c.longitud::double precision AS longitud,
          MAX(c.calificacion)::double precision AS calificacion
        FROM centros c
        JOIN municipios m ON m.id = c.municipio_id
        JOIN estados e ON e.id = m.estado_id
        LEFT JOIN parroquias p ON p.id = c.parroquia_id
        LEFT JOIN defensoras d ON d.centro_id = c.id AND d.eliminado = false
        WHERE c.latitud IS NOT NULL
          AND c.longitud IS NOT NULL
          AND c.tipo_registro = 'DIRECTORIO'
          AND c.publicado = true
          AND c.eliminado = false
        GROUP BY
          m.id,
          e.id,
          c.latitud,
          c.longitud,
          c.municipio_id,
          LOWER(BTRIM(c.direccion))
      )
      SELECT *
      FROM map_centers
      ORDER BY estado, nombre
    `)

    return reply.code(200).send({
      status: 'OK',
      data: response.rows,
      count: response.rowCount
    })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({
      status: 'failed',
      error: 'No se pudieron cargar las sedes del mapa'
    })
  }
}
