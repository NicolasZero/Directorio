-- Carga idempotente de parroquias por estado y municipio de Venezuela.
-- Ejecutar despues de create_table.sql e inster_data.sql.
-- Desarrollador: Ing. Marco Quintana | Fecha: 2026-12-01

-- ============================================================================
-- Ejemplo de carga organizada por Estado y Municipio (Distrito Capital)
-- ============================================================================
BEGIN;

-- Estado: DISTRITO CAPITAL
-- Municipio: Libertador
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, p.nombre
FROM municipios m
JOIN estados e ON e.id = m.estado_id
CROSS JOIN (VALUES
    ('23 de Enero'),
    ('Altagracia'),
    ('Antímano'),
    ('Caricuao'),
    ('Catedral'),
    ('Coche'),
    ('El Junquito'),
    ('El Paraíso'),
    ('El Recreo'),
    ('El Valle'),
    ('La Candelaria'),
    ('La Pastora'),
    ('La Vega'),
    ('Macarao'),
    ('San Agustín'),
    ('San Bernardino'),
    ('San José'),
    ('San Juan'),
    ('San Pedro'),
    ('Santa Rosalía'),
    ('Sucre'),
    ('Santa Teresa')
) AS p(nombre)
WHERE (e.nombre ILIKE 'DISTRITO CAPITAL' OR e.nombre ILIKE 'CARACAS')
  AND m.nombre ILIKE 'LIBERTADOR'
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;

-- ============================================================================
-- Carga de Parroquias — Estado: MIRANDA (21 municipios)
-- ============================================================================
BEGIN;

WITH datos_miranda (municipio, parroquia) AS (
    VALUES
        -- Acevedo
        ('Acevedo', 'Caucagua'),
        ('Acevedo', 'Aragüita'),
        ('Acevedo', 'Arévalo González'),
        ('Acevedo', 'Capaya'),
        ('Acevedo', 'El Café'),
        ('Acevedo', 'Marizapa'),
        ('Acevedo', 'Panaquire'),
        ('Acevedo', 'Ribas'),

        -- Andrés Bello
        ('Andrés Bello', 'San José de Barlovento'),
        ('Andrés Bello', 'Cumbo'),

        -- Baruta
        ('Baruta', 'El Cafetal'),
        ('Baruta', 'Las Minas de Baruta'),
        ('Baruta', 'Nuestra Señora del Rosario de Baruta'),

        -- Brión
        ('Brión', 'Higuerote'),
        ('Brión', 'Curiepe'),
        ('Brión', 'Tacarigua de Brión'),

        -- Buroz
        ('Buroz', 'Mamporal'),

        -- Carrizal
        ('Carrizal', 'Carrizal'),

        -- Chacao
        ('Chacao', 'Chacao'),

        -- Cristóbal Rojas
        ('Cristóbal Rojas', 'Charallave'),
        ('Cristóbal Rojas', 'Las Brisas'),

        -- El Hatillo
        ('El Hatillo', 'El Hatillo'),

        -- Guaicaipuro
        ('Guaicaipuro', 'Los Teques'),
        ('Guaicaipuro', 'Altagracia de la Montaña'),
        ('Guaicaipuro', 'Cecilio Acosta'),
        ('Guaicaipuro', 'El Jarillo'),
        ('Guaicaipuro', 'Paracotos'),
        ('Guaicaipuro', 'San Pedro'),
        ('Guaicaipuro', 'Tácata'),

        -- Independencia
        ('Independencia', 'Santa Teresa del Tuy'),
        ('Independencia', 'El Cartanal'),

        -- Lander (Tomás Lander)
        ('Lander', 'Ocumare del Tuy'),
        ('Lander', 'La Democracia'),
        ('Lander', 'Santa Bárbara'),

        -- Los Salias
        ('Los Salias', 'San Antonio de los Altos'),

        -- Páez
        ('Páez', 'Río Chico'),
        ('Páez', 'El Guapo'),
        ('Páez', 'Lagunas'),
        ('Páez', 'Tacarigua de la Laguna'),

        -- Paz Castillo
        ('Paz Castillo', 'Santa Lucía del Tuy'),

        -- Pedro Gual
        ('Pedro Gual', 'Cúpira'),
        ('Pedro Gual', 'Machurucuto'),

        -- Plaza
        ('Plaza', 'Guarenas'),

        -- Simón Bolívar
        ('Simón Bolívar', 'San Francisco de Yare'),
        ('Simón Bolívar', 'San Antonio de Yare'),

        -- Sucre
        ('Sucre', 'Petare'),
        ('Sucre', 'Caujarito'),
        ('Sucre', 'Filas de Mariche'),
        ('Sucre', 'La Dolorita'),
        ('Sucre', 'Leoncio Martínez'),

        -- Urdaneta
        ('Urdaneta', 'Cúa'),
        ('Urdaneta', 'Nueva Cúa'),

        -- Zamora
        ('Zamora', 'Guatire'),
        ('Zamora', 'Bolívar')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_miranda d
JOIN estados e ON e.nombre ILIKE 'MIRANDA'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Lander' AND m.nombre ILIKE '%Lander%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;

-- ============================================================================
-- Carga de Parroquias — Estado: ZULIA (21 municipios)
-- ============================================================================
BEGIN;

WITH datos_zulia (municipio, parroquia) AS (
    VALUES
        -- Almirante Padilla
        ('Almirante Padilla', 'Isla de Toas'),
        ('Almirante Padilla', 'Monagas'),

        -- Baralt
        ('Baralt', 'San Timoteo'),
        ('Baralt', 'General Urdaneta'),
        ('Baralt', 'Libertador'),
        ('Baralt', 'Marcelino Briceño'),
        ('Baralt', 'Pueblo Nuevo'),
        ('Baralt', 'Manuel Guanipa Matos'),

        -- Cabimas
        ('Cabimas', 'Ambrosio'),
        ('Cabimas', 'Arístides Calvani'),
        ('Cabimas', 'Carmen Herrera'),
        ('Cabimas', 'Germán Ríos Linares'),
        ('Cabimas', 'Jorge Hernández'),
        ('Cabimas', 'La Rosa'),
        ('Cabimas', 'Punta Gorda'),
        ('Cabimas', 'Rómulo Betancourt'),
        ('Cabimas', 'San Benito'),

        -- Catatumbo
        ('Catatumbo', 'Encontrados'),
        ('Catatumbo', 'Udón Pérez'),

        -- Colón
        ('Colón', 'San Carlos del Zulia'),
        ('Colón', 'Moralito'),
        ('Colón', 'Santa Bárbara'),
        ('Colón', 'Santa Cruz del Zulia'),
        ('Colón', 'Urribarrí'),

        -- Francisco Javier Pulgar
        ('Francisco Javier Pulgar', 'Simón Rodríguez'),
        ('Francisco Javier Pulgar', 'Agustín Codazzi'),
        ('Francisco Javier Pulgar', 'Carlos Quevedo'),
        ('Francisco Javier Pulgar', 'Francisco Javier Pulgar'),

        -- Guajira (Páez)
        ('Guajira', 'Sinamaica'),
        ('Guajira', 'Alta Guajira'),
        ('Guajira', 'Elías Sánchez Rubio'),
        ('Guajira', 'Guajira'),

        -- Jesús Enrique Lossada
        ('Jesús Enrique Lossada', 'La Concepción'),
        ('Jesús Enrique Lossada', 'San José'),
        ('Jesús Enrique Lossada', 'Mariano Parra León'),
        ('Jesús Enrique Lossada', 'José Ramón Yépez'),

        -- Jesús María Semprún
        ('Jesús María Semprún', 'Jesús María Semprún'),
        ('Jesús María Semprún', 'Barí'),

        -- La Cañada de Urdaneta
        ('La Cañada de Urdaneta', 'Concepción'),
        ('La Cañada de Urdaneta', 'Andrés Bello'),
        ('La Cañada de Urdaneta', 'Chiquinquirá'),
        ('La Cañada de Urdaneta', 'El Carmelo'),
        ('La Cañada de Urdaneta', 'Potreritos'),

        -- Lagunillas
        ('Lagunillas', 'Alonso de Ojeda'),
        ('Lagunillas', 'Libertad'),
        ('Lagunillas', 'Eleazar López Contreras'),
        ('Lagunillas', 'Campo Lara'),
        ('Lagunillas', 'Venezuela'),
        ('Lagunillas', 'El Danto'),

        -- Machiques de Perijá
        ('Machiques de Perijá', 'Libertad'),
        ('Machiques de Perijá', 'Bartolomé de las Casas'),
        ('Machiques de Perijá', 'Río Negro'),
        ('Machiques de Perijá', 'San José de Perijá'),

        -- Mara
        ('Mara', 'San Rafael'),
        ('Mara', 'La Sierrita'),
        ('Mara', 'Las Parcelas'),
        ('Mara', 'Luis de Vicente'),
        ('Mara', 'Monseñor Marcos Sergio Godoy'),
        ('Mara', 'Ricaurte'),
        ('Mara', 'Tamare'),

        -- Maracaibo
        ('Maracaibo', 'Antonio Borjas Romero'),
        ('Maracaibo', 'Bolívar'),
        ('Maracaibo', 'Cacique Mara'),
        ('Maracaibo', 'Caracciolo Parra Pérez'),
        ('Maracaibo', 'Cecilio Acosta'),
        ('Maracaibo', 'Chiquinquirá'),
        ('Maracaibo', 'Coquivacoa'),
        ('Maracaibo', 'Cristo de Aranza'),
        ('Maracaibo', 'Francisco Eugenio Bustamante'),
        ('Maracaibo', 'Idelfonso Vásquez'),
        ('Maracaibo', 'Juana de Ávila'),
        ('Maracaibo', 'Luis Hurtado Higuera'),
        ('Maracaibo', 'Manuel Dagnino'),
        ('Maracaibo', 'Olegario Villalobos'),
        ('Maracaibo', 'Raúl Leoni'),
        ('Maracaibo', 'San Isidro'),
        ('Maracaibo', 'Santa Lucía'),
        ('Maracaibo', 'Venancio Pulgar'),

        -- Miranda
        ('Miranda', 'Altagracia'),
        ('Miranda', 'Ana María Campos'),
        ('Miranda', 'Faría'),
        ('Miranda', 'San Antonio'),
        ('Miranda', 'San José'),

        -- Rosario de Perijá
        ('Rosario de Perijá', 'El Rosario'),
        ('Rosario de Perijá', 'Donaldo García'),
        ('Rosario de Perijá', 'Sixto Zambrano'),

        -- San Francisco
        ('San Francisco', 'San Francisco'),
        ('San Francisco', 'El Bajo'),
        ('San Francisco', 'Domitila Flores'),
        ('San Francisco', 'Francisco Ochoa'),
        ('San Francisco', 'Los Cortijos'),
        ('San Francisco', 'Marcial Hernández'),
        ('San Francisco', 'José Domingo Rus'),

        -- Santa Rita
        ('Santa Rita', 'Santa Rita'),
        ('Santa Rita', 'El Mene'),
        ('Santa Rita', 'José Cenobio Urribarrí'),
        ('Santa Rita', 'Pedro Lucas Urribarrí'),

        -- Simón Bolívar
        ('Simón Bolívar', 'Manuel Manrique'),
        ('Simón Bolívar', 'Rafael María Baralt'),
        ('Simón Bolívar', 'Rafael Urdaneta'),

        -- Sucre
        ('Sucre', 'Bobures'),
        ('Sucre', 'El Batey'),
        ('Sucre', 'Gibraltar'),
        ('Sucre', 'Heras'),
        ('Sucre', 'Monseñor Arturo Álvarez'),
        ('Sucre', 'Rómulo Gallegos'),

        -- Valmore Rodríguez
        ('Valmore Rodríguez', 'Rafael Urdaneta'),
        ('Valmore Rodríguez', 'La Victoria'),
        ('Valmore Rodríguez', 'Raúl Cuenca')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_zulia d
JOIN estados e ON e.nombre ILIKE 'ZULIA'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Guajira' AND m.nombre ILIKE 'Páez')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;

-- ============================================================================
-- Carga de Parroquias — Estado: CARABOBO (14 municipios)
-- ============================================================================
BEGIN;

WITH datos_carabobo (municipio, parroquia) AS (
    VALUES
        -- Bejuma
        ('Bejuma', 'Bejuma'),
        ('Bejuma', 'Canoabo'),
        ('Bejuma', 'Simón Bolívar'),

        -- Carlos Arvelo
        ('Carlos Arvelo', 'Güigüe'),
        ('Carlos Arvelo', 'Belén'),
        ('Carlos Arvelo', 'Tacarigua'),

        -- Diego Ibarra
        ('Diego Ibarra', 'Mariara'),
        ('Diego Ibarra', 'Aguas Calientes'),

        -- Guacara
        ('Guacara', 'Guacara'),
        ('Guacara', 'Ciudad Alianza'),
        ('Guacara', 'Yagua'),

        -- Juan José Mora
        ('Juan José Mora', 'Morón'),
        ('Juan José Mora', 'Urama'),

        -- Libertador
        ('Libertador', 'Tocuyito'),
        ('Libertador', 'Independencia'),

        -- Los Guayos
        ('Los Guayos', 'Los Guayos'),

        -- Miranda
        ('Miranda', 'Miranda'),

        -- Montalbán
        ('Montalbán', 'Montalbán'),

        -- Naguanagua
        ('Naguanagua', 'Naguanagua'),

        -- Puerto Cabello
        ('Puerto Cabello', 'Bartolomé Salom'),
        ('Puerto Cabello', 'Democracia'),
        ('Puerto Cabello', 'Fraternidad'),
        ('Puerto Cabello', 'Goaigoaza'),
        ('Puerto Cabello', 'Juan José Flores'),
        ('Puerto Cabello', 'Patanemo'),
        ('Puerto Cabello', 'Unión'),
        ('Puerto Cabello', 'Borburata'),

        -- San Diego
        ('San Diego', 'San Diego'),

        -- San Joaquín
        ('San Joaquín', 'San Joaquín'),

        -- Valencia
        ('Valencia', 'Candelaria'),
        ('Valencia', 'Catedral'),
        ('Valencia', 'El Socorro'),
        ('Valencia', 'Miguel Peña'),
        ('Valencia', 'Rafael Urdaneta'),
        ('Valencia', 'San Blas'),
        ('Valencia', 'San José'),
        ('Valencia', 'Santa Rosa'),
        ('Valencia', 'Negro Primero')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_carabobo d
JOIN estados e ON e.nombre ILIKE 'CARABOBO'
JOIN municipios m ON m.estado_id = e.id
   AND m.nombre ILIKE d.municipio
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;

-- ============================================================================
-- Carga de Parroquias — Estado: LARA (9 municipios)
-- ============================================================================
BEGIN;

WITH datos_lara (municipio, parroquia) AS (
    VALUES
        -- Andrés Eloy Blanco
        ('Andrés Eloy Blanco', 'Quebrada Honda de Guache'),
        ('Andrés Eloy Blanco', 'Pío Tamayo'),
        ('Andrés Eloy Blanco', 'Yacambú'),

        -- Crespo
        ('Crespo', 'Freitez'),
        ('Crespo', 'José María Blanco'),

        -- Iribarren
        ('Iribarren', 'Catedral'),
        ('Iribarren', 'Concepción'),
        ('Iribarren', 'El Cují'),
        ('Iribarren', 'Juárez'),
        ('Iribarren', 'Juan de Villegas'),
        ('Iribarren', 'Santa Rosa'),
        ('Iribarren', 'Tamaca'),
        ('Iribarren', 'Unión'),
        ('Iribarren', 'Aguedo Felipe Alvarado'),
        ('Iribarren', 'Buena Vista'),

        -- Jiménez
        ('Jiménez', 'Juan Bautista Rodríguez'),
        ('Jiménez', 'Cuara'),
        ('Jiménez', 'Diego de Lozada'),
        ('Jiménez', 'Paraíso de San José'),
        ('Jiménez', 'San Miguel'),
        ('Jiménez', 'Tintorero'),
        ('Jiménez', 'José Bernardo Dorante'),
        ('Jiménez', 'Coronel Mariano Peraza'),

        -- Morán
        ('Morán', 'Anzoátegui'),
        ('Morán', 'Bolívar'),
        ('Morán', 'Guárico'),
        ('Morán', 'Hilario Luna y Luna'),
        ('Morán', 'Humocaro Bajo'),
        ('Morán', 'Humocaro Alto'),
        ('Morán', 'La Candelaria'),
        ('Morán', 'Morán'),

        -- Palavecino
        ('Palavecino', 'Cabudare'),
        ('Palavecino', 'José Gregorio Bastidas'),
        ('Palavecino', 'Agua Viva'),

        -- Simón Planas
        ('Simón Planas', 'Buría'),
        ('Simón Planas', 'Gustavo Vega'),
        ('Simón Planas', 'Sarare'),

        -- Torres
        ('Torres', 'Altagracia'),
        ('Torres', 'Antonio Díaz'),
        ('Torres', 'Camacaro'),
        ('Torres', 'Castañeda'),
        ('Torres', 'Cecilio Zubillaga'),
        ('Torres', 'Chiquinquirá'),
        ('Torres', 'El Blanco'),
        ('Torres', 'Espinoza de los Monteros'),
        ('Torres', 'Heriberto Arroyo'),
        ('Torres', 'Lara'),
        ('Torres', 'Las Mercedes'),
        ('Torres', 'Manuel Morillo'),
        ('Torres', 'Montaña Verde'),
        ('Torres', 'Montes de Oca'),
        ('Torres', 'Reyes Vargas'),
        ('Torres', 'Torres'),
        ('Torres', 'Trinidad Samuel'),

        -- Urdaneta
        ('Urdaneta', 'Xaguas'),
        ('Urdaneta', 'Siquisique'),
        ('Urdaneta', 'San Miguel'),
        ('Urdaneta', 'Moroturo')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_lara d
JOIN estados e ON e.nombre ILIKE 'LARA'
JOIN municipios m ON m.estado_id = e.id
   AND m.nombre ILIKE d.municipio
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;

-- ============================================================================
-- Carga de Parroquias — Estado: ARAGUA (18 municipios)
-- ============================================================================
BEGIN;

WITH datos_aragua (municipio, parroquia) AS (
    VALUES
        -- Bolívar
        ('Bolívar', 'San Mateo'),

        -- Camatagua
        ('Camatagua', 'Camatagua'),
        ('Camatagua', 'Carmen de Cura'),

        -- Francisco Linares Alcántara
        ('Francisco Linares Alcántara', 'Santa Rita'),
        ('Francisco Linares Alcántara', 'Francisco de Miranda'),
        ('Francisco Linares Alcántara', 'Monseñor Feliciano González'),

        -- Girardot
        ('Girardot', 'Pedro José Ovalles'),
        ('Girardot', 'Joaquín Crespo'),
        ('Girardot', 'José Casanova Godoy'),
        ('Girardot', 'Madre María de San José'),
        ('Girardot', 'Andrés Eloy Blanco'),
        ('Girardot', 'Los Tacarigua'),
        ('Girardot', 'Las Delicias'),
        ('Girardot', 'Choroní'),

        -- José Ángel Lamas
        ('José Ángel Lamas', 'Santa Cruz'),

        -- José Félix Ribas
        ('José Félix Ribas', 'Juan Vicente Bolívar y Ponte'),
        ('José Félix Ribas', 'Castor Nieves Ríos'),
        ('José Félix Ribas', 'Las Guacamayas'),
        ('José Félix Ribas', 'Pao de Zárate'),
        ('José Félix Ribas', 'Zuata'),

        -- José Rafael Revenga
        ('José Rafael Revenga', 'El Consejo'),

        -- Libertador
        ('Libertador', 'Palo Negro'),
        ('Libertador', 'San Martín de Porres'),

        -- Mario Briceño Iragorry
        ('Mario Briceño Iragorry', 'El Limón'),
        ('Mario Briceño Iragorry', 'Caña de Azúcar'),

        -- Ocumare de la Costa de Oro
        ('Ocumare de la Costa de Oro', 'Ocumare de la Costa'),

        -- San Casimiro
        ('San Casimiro', 'San Casimiro'),
        ('San Casimiro', 'Güiripa'),
        ('San Casimiro', 'Ollas de Caramacate'),
        ('San Casimiro', 'Valle Morín'),

        -- San Sebastián
        ('San Sebastián', 'San Sebastián'),

        -- Santiago Mariño
        ('Santiago Mariño', 'Turmero'),
        ('Santiago Mariño', 'Arévalo Aponte'),
        ('Santiago Mariño', 'Chuao'),
        ('Santiago Mariño', 'Samán de Güere'),
        ('Santiago Mariño', 'Alfredo Pacheco Miranda'),

        -- Santos Michelena
        ('Santos Michelena', 'Las Tejerías'),
        ('Santos Michelena', 'Tiara'),

        -- Sucre
        ('Sucre', 'Cagua'),
        ('Sucre', 'Bella Vista'),

        -- Tovar
        ('Tovar', 'Colonia Tovar'),

        -- Urdaneta
        ('Urdaneta', 'Barbacoas'),
        ('Urdaneta', 'Las Peñitas'),
        ('Urdaneta', 'San Francisco de Cara'),
        ('Urdaneta', 'Taguay'),

        -- Zamora
        ('Zamora', 'Villa de Cura'),
        ('Zamora', 'Magdaleno'),
        ('Zamora', 'San Francisco de Asís'),
        ('Zamora', 'Valles de Tucutunemo'),
        ('Zamora', 'Augusto Mijares')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_aragua d
JOIN estados e ON e.nombre ILIKE 'ARAGUA'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Francisco Linares Alcántara' AND m.nombre ILIKE '%Linares Alcántara%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: TÁCHIRA (29 municipios / 66 parroquias)
-- ============================================================================
BEGIN;

WITH datos_tachira (municipio, parroquia) AS (
    VALUES
        -- Andrés Bello
        ('Andrés Bello', 'Cordero'),

        -- Antonio Rómulo Costa
        ('Antonio Rómulo Costa', 'Virgen del Carmen'),

        -- Ayacucho
        ('Ayacucho', 'San Juan de Colón'),
        ('Ayacucho', 'Rivas Berti'),
        ('Ayacucho', 'San Pedro del Río'),

        -- Bolívar
        ('Bolívar', 'San Antonio del Táchira'),
        ('Bolívar', 'Isaías Medina Angarita'),
        ('Bolívar', 'Juan Vicente Gómez'),
        ('Bolívar', 'Palotal'),

        -- Cárdenas
        ('Cárdenas', 'Táriba'),
        ('Cárdenas', 'Amenodoro Rangel Lamús'),
        ('Cárdenas', 'La Florida'),

        -- Córdoba
        ('Córdoba', 'Santa Ana del Táchira'),

        -- Fernández Feo
        ('Fernández Feo', 'San Rafael del Piñal'),
        ('Fernández Feo', 'Alberto Adriani'),
        ('Fernández Feo', 'Santo Domingo'),

        -- Francisco de Miranda
        ('Francisco de Miranda', 'San José de Bolívar'),

        -- García de Hevia
        ('García de Hevia', 'La Fría'),
        ('García de Hevia', 'Boca de Grita'),
        ('García de Hevia', 'José Antonio Páez'),

        -- Guásimos
        ('Guásimos', 'Palmira'),

        -- Independencia
        ('Independencia', 'Capacho Nuevo'),
        ('Independencia', 'Juan Germán Roscio'),
        ('Independencia', 'Román Cárdenas'),

        -- Jáuregui
        ('Jáuregui', 'La Grita'),
        ('Jáuregui', 'Emilio Constantino Guerrero'),
        ('Jáuregui', 'Monseñor Miguel Antonio Salas'),

        -- José María Vargas
        ('José María Vargas', 'El Cobre'),

        -- Junín
        ('Junín', 'Rubio'),
        ('Junín', 'Bramón'),
        ('Junín', 'La Petrólea'),
        ('Junín', 'Quinimarí'),

        -- Libertad
        ('Libertad', 'Capacho Viejo'),
        ('Libertad', 'Cipriano Castro'),
        ('Libertad', 'Manuel Felipe Rugeles'),

        -- Libertador
        ('Libertador', 'Abejales'),
        ('Libertador', 'Doradas'),
        ('Libertador', 'Emeterio Ochoa'),
        ('Libertador', 'San Joaquín de Navay'),

        -- Lobatera
        ('Lobatera', 'Lobatera'),
        ('Lobatera', 'Constitución'),

        -- Michelena
        ('Michelena', 'Michelena'),

        -- Panamericano
        ('Panamericano', 'Coloncito'),
        ('Panamericano', 'La Palmita'),

        -- Pedro María Ureña
        ('Pedro María Ureña', 'Ureña'),
        ('Pedro María Ureña', 'Nueva Arcadia'),

        -- Rafael Urdaneta
        ('Rafael Urdaneta', 'Delicias'),

        -- Samuel Darío Maldonado
        ('Samuel Darío Maldonado', 'La Tendida'),
        ('Samuel Darío Maldonado', 'Boconó'),
        ('Samuel Darío Maldonado', 'Hernández'),

        -- San Cristóbal
        ('San Cristóbal', 'La Concordia'),
        ('San Cristóbal', 'San Juan Bautista'),
        ('San Cristóbal', 'Pedro María Morantes'),
        ('San Cristóbal', 'San Sebastián'),
        ('San Cristóbal', 'Francisco Romero Lobo'),

        -- San Judas Tadeo
        ('San Judas Tadeo', 'Umuquena'),

        -- Seboruco
        ('Seboruco', 'Seboruco'),

        -- Simón Rodríguez
        ('Simón Rodríguez', 'San Simón'),

        -- Sucre
        ('Sucre', 'Queniquea'),
        ('Sucre', 'Eleazar López Contreras'),
        ('Sucre', 'San Pablo'),

        -- Torbes
        ('Torbes', 'San Josecito'),

        -- Uribante
        ('Uribante', 'Pregonero'),
        ('Uribante', 'Cárdenas'),
        ('Uribante', 'Juan Pablo Peñaloza'),
        ('Uribante', 'Potosí')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_tachira d
JOIN estados e ON e.nombre ILIKE 'TÁCHIRA' OR e.nombre ILIKE 'TACHIRA'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Pedro María Ureña' AND m.nombre ILIKE '%Ureña%')
       OR (d.municipio = 'Samuel Darío Maldonado' AND m.nombre ILIKE '%Maldonado%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;

-- ============================================================================
-- Carga de Parroquias — Estado: BOLÍVAR (11 municipios)
-- ============================================================================
BEGIN;

WITH datos_bolivar (municipio, parroquia) AS (
    VALUES
        -- Angostura (Raúl Leoni)
        ('Angostura', 'Raúl Leoni'),
        ('Angostura', 'Barceloneta'),
        ('Angostura', 'Santa Bárbara'),
        ('Angostura', 'San Francisco'),

        -- Caroní
        ('Caroní', 'Simón Bolívar'),
        ('Caroní', 'Once de Abril'),
        ('Caroní', 'Vista al Sol'),
        ('Caroní', 'Chirica'),
        ('Caroní', 'Dalla Costa'),
        ('Caroní', 'Pozo Verde'),
        ('Caroní', 'Unare'),
        ('Caroní', 'Universidad'),
        ('Caroní', 'Yocoima'),
        ('Caroní', '5 de Julio'),

        -- Cedeño
        ('Cedeño', 'Caicara del Orinoco'),
        ('Cedeño', 'Altagracia'),
        ('Cedeño', 'Ascensión Farreras'),
        ('Cedeño', 'Guaniamo'),
        ('Cedeño', 'La Urbana'),
        ('Cedeño', 'Pijiguaos'),

        -- El Callao
        ('El Callao', 'El Callao'),

        -- Gran Sabana
        ('Gran Sabana', 'Gran Sabana'),
        ('Gran Sabana', 'Ikabarú'),

        -- Heres
        ('Heres', 'Catedral'),
        ('Heres', 'Agua Salada'),
        ('Heres', 'José Antonio Páez'),
        ('Heres', 'La Sabanita'),
        ('Heres', 'Marhuanta'),
        ('Heres', 'Orinoco'),
        ('Heres', 'Panapana'),
        ('Heres', 'Vista Hermosa'),
        ('Heres', 'Zea'),

        -- Padre Pedro Chien
        ('Padre Pedro Chien', 'El Palmar'),

        -- Piar
        ('Piar', 'Andrés Eloy Blanco'),
        ('Piar', 'Pedro Cova'),
        ('Piar', 'Upata'),

        -- Roscio
        ('Roscio', 'Guasipati'),
        ('Roscio', 'Salóm'),

        -- Sifontes
        ('Sifontes', 'Tumeremo'),
        ('Sifontes', 'Dalla Costa'),
        ('Sifontes', 'San Isidro'),

        -- Sucre
        ('Sucre', 'Maripa'),
        ('Sucre', 'Aripao'),
        ('Sucre', 'Guarataro'),
        ('Sucre', 'Las Majadas'),
        ('Sucre', 'Moitaco')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_bolivar d
JOIN estados e ON e.nombre ILIKE 'BOLÍVAR' OR e.nombre ILIKE 'BOLIVAR'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Angostura' AND (m.nombre ILIKE '%Angostura%' OR m.nombre ILIKE '%Raúl Leoni%' OR m.nombre ILIKE '%Raul Leoni%'))
       OR (d.municipio = 'Padre Pedro Chien' AND m.nombre ILIKE '%Chien%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: SUCRE (15 municipios)
-- ============================================================================
BEGIN;

WITH datos_sucre (municipio, parroquia) AS (
    VALUES
        -- Andrés Eloy Blanco
        ('Andrés Eloy Blanco', 'Mariño'),
        ('Andrés Eloy Blanco', 'Rómulo Gallegos'),

        -- Andrés Mata
        ('Andrés Mata', 'San José de Aerocuar'),
        ('Andrés Mata', 'Tavera Acosta'),

        -- Arismendi
        ('Arismendi', 'Río Caribe'),
        ('Arismendi', 'Antonio José de Sucre'),
        ('Arismendi', 'El Morro de Puerto Santo'),
        ('Arismendi', 'Puerto Santo'),
        ('Arismendi', 'San Juan de las Galdonas'),

        -- Benítez
        ('Benítez', 'El Pilar'),
        ('Benítez', 'El Rincón'),
        ('Benítez', 'General Francisco Antonio Vásquez'),
        ('Benítez', 'Guaraúnos'),
        ('Benítez', 'Tunapuicito'),
        ('Benítez', 'Unión'),

        -- Bermúdez
        ('Bermúdez', 'Santa Catalina'),
        ('Bermúdez', 'Santa Rosa'),
        ('Bermúdez', 'Santa Teresa'),
        ('Bermúdez', 'Bolívar'),
        ('Bermúdez', 'Marigüitar'),

        -- Bolívar
        ('Bolívar', 'Maracapán'),

        -- Cajigal
        ('Cajigal', 'Yaguaraparo'),
        ('Cajigal', 'El Paujil'),
        ('Cajigal', 'Libertad'),

        -- Cruz Salmerón Acosta
        ('Cruz Salmerón Acosta', 'Araya'),
        ('Cruz Salmerón Acosta', 'Chacopata'),
        ('Cruz Salmerón Acosta', 'Manicuare'),

        -- Libertador
        ('Libertador', 'Tunapuy'),
        ('Libertador', 'Campo Elías'),

        -- Mariño
        ('Mariño', 'Irapa'),
        ('Mariño', 'Campo Claro'),
        ('Mariño', 'Marabal'),
        ('Mariño', 'San Antonio de Irapa'),
        ('Mariño', 'Soro'),

        -- Mejía
        ('Mejía', 'San Antonio del Golfo'),

        -- Montes
        ('Montes', 'Cumanacoa'),
        ('Montes', 'Arenas'),
        ('Montes', 'Aricagua'),
        ('Montes', 'Cocollar'),
        ('Montes', 'San Fernando'),
        ('Montes', 'San Lorenzo'),

        -- Ribero
        ('Ribero', 'Cariaco'),
        ('Ribero', 'Catuaro'),
        ('Ribero', 'Rendón'),
        ('Ribero', 'Santa Cruz'),
        ('Ribero', 'Santa María'),

        -- Sucre
        ('Sucre', 'Altagracia'),
        ('Sucre', 'Ayacucho'),
        ('Sucre', 'Santa Inés'),
        ('Sucre', 'Valentín Valiente'),
        ('Sucre', 'San Juan'),
        ('Sucre', 'Raúl Leoni'),
        ('Sucre', 'Gran Mariscal'),

        -- Valdez
        ('Valdez', 'Güiria'),
        ('Valdez', 'Bideau'),
        ('Valdez', 'Cristóbal Colón'),
        ('Valdez', 'Punta de Piedras')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_sucre d
JOIN estados e ON e.nombre ILIKE 'SUCRE'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Cruz Salmerón Acosta' AND m.nombre ILIKE '%Salmerón Acosta%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: MÉRIDA (23 municipios / 86 parroquias)
-- ============================================================================
BEGIN;

WITH datos_merida (municipio, parroquia) AS (
    VALUES
        -- Alberto Adriani
        ('Alberto Adriani', 'Presidente Betancourt'),
        ('Alberto Adriani', 'Presidente Páez'),
        ('Alberto Adriani', 'Presidente Rómulo Gallegos'),
        ('Alberto Adriani', 'Gabriel Picón González'),
        ('Alberto Adriani', 'Héctor Amable Mora'),
        ('Alberto Adriani', 'José Nucete Sardi'),
        ('Alberto Adriani', 'Pulido Méndez'),

        -- Andrés Bello
        ('Andrés Bello', 'La Azulita'),

        -- Antonio Pinto Salinas
        ('Antonio Pinto Salinas', 'Santa Cruz de Mora'),
        ('Antonio Pinto Salinas', 'Mesa Bolívar'),
        ('Antonio Pinto Salinas', 'Mesa de Las Palmas'),

        -- Aricagua
        ('Aricagua', 'Aricagua'),
        ('Aricagua', 'San Antonio'),

        -- Arzobispo Chacón
        ('Arzobispo Chacón', 'Canaguá'),
        ('Arzobispo Chacón', 'Capurí'),
        ('Arzobispo Chacón', 'Chacantá'),
        ('Arzobispo Chacón', 'El Molino'),
        ('Arzobispo Chacón', 'Guaimaral'),
        ('Arzobispo Chacón', 'Mucutuy'),
        ('Arzobispo Chacón', 'Mucuchachí'),

        -- Campo Elías
        ('Campo Elías', 'Fernández Peña'),
        ('Campo Elías', 'Matriz'),
        ('Campo Elías', 'Montalbán'),
        ('Campo Elías', 'Acequias'),
        ('Campo Elías', 'Jají'),
        ('Campo Elías', 'La Mesa'),
        ('Campo Elías', 'San José del Sur'),

        -- Caracciolo Parra y Olmedo
        ('Caracciolo Parra y Olmedo', 'Tucaní'),
        ('Caracciolo Parra y Olmedo', 'Florencio Ramírez'),

        -- Cardenal Quintero
        ('Cardenal Quintero', 'Santo Domingo'),
        ('Cardenal Quintero', 'Las Piedras'),

        -- Guaraque
        ('Guaraque', 'Guaraque'),
        ('Guaraque', 'Mesa de Quintero'),
        ('Guaraque', 'Río Negro'),

        -- Julio César Salas
        ('Julio César Salas', 'Arapuey'),
        ('Julio César Salas', 'Palmira'),

        -- Justo Briceño
        ('Justo Briceño', 'Torondoy'),
        ('Justo Briceño', 'San Cristóbal de Torondoy'),

        -- Libertador
        ('Libertador', 'Antonio Spinetti Dini'),
        ('Libertador', 'Arias'),
        ('Libertador', 'Caracciolo Parra Pérez'),
        ('Libertador', 'Domingo Salazar'),
        ('Libertador', 'El Llano'),
        ('Libertador', 'Gonzalo Picón Febres'),
        ('Libertador', 'Jacinto Plaza'),
        ('Libertador', 'Juan Rodríguez Suárez'),
        ('Libertador', 'Lasso de la Vega'),
        ('Libertador', 'Mariano Picón Salas'),
        ('Libertador', 'Milla'),
        ('Libertador', 'Osuna Rodríguez'),
        ('Libertador', 'Sagrario'),
        ('Libertador', 'El Morro'),
        ('Libertador', 'Los Nevados'),

        -- Miranda
        ('Miranda', 'Timotes'),
        ('Miranda', 'Andrés Eloy Blanco'),
        ('Miranda', 'La Venta'),
        ('Miranda', 'Piñango'),

        -- Obispo Ramos de Lora
        ('Obispo Ramos de Lora', 'Santa Elena de Arenales'),
        ('Obispo Ramos de Lora', 'Eloy Paredes'),
        ('Obispo Ramos de Lora', 'San Rafael de Alcázar'),

        -- Padre Noguera
        ('Padre Noguera', 'Santa María de Caparo'),

        -- Pueblo Llano
        ('Pueblo Llano', 'Pueblo Llano'),

        -- Rangel
        ('Rangel', 'Mucuchíes'),
        ('Rangel', 'Cacute'),
        ('Rangel', 'La Toma'),
        ('Rangel', 'Mucurubá'),
        ('Rangel', 'San Rafael'),

        -- Rivas Dávila
        ('Rivas Dávila', 'Bailadores'),
        ('Rivas Dávila', 'Gerónimo Maldonado'),

        -- Santos Marquina
        ('Santos Marquina', 'Tabay'),

        -- Sucre
        ('Sucre', 'Lagunillas'),
        ('Sucre', 'Chiguará'),
        ('Sucre', 'Estánques'),
        ('Sucre', 'La Trampa'),
        ('Sucre', 'Pueblo Nuevo del Sur'),
        ('Sucre', 'San Juan'),

        -- Tulio Febres Cordero
        ('Tulio Febres Cordero', 'Nueva Bolivia'),
        ('Tulio Febres Cordero', 'Independencia'),
        ('Tulio Febres Cordero', 'María de la Concepción Palacios Blanco'),
        ('Tulio Febres Cordero', 'Santa Apolonia'),

        -- Zea
        ('Zea', 'Zea'),
        ('Zea', 'Caño El Tigre')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_merida d
JOIN estados e ON e.nombre ILIKE 'MÉRIDA' OR e.nombre ILIKE 'MERIDA'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Caracciolo Parra y Olmedo' AND m.nombre ILIKE '%Parra y Olmedo%')
       OR (d.municipio = 'Obispo Ramos de Lora' AND m.nombre ILIKE '%Ramos de Lora%')
       OR (d.municipio = 'Tulio Febres Cordero' AND m.nombre ILIKE '%Febres Cordero%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: ANZOÁTEGUI (21 municipios / 57 parroquias)
-- ============================================================================
BEGIN;

WITH datos_anzoategui (municipio, parroquia) AS (
    VALUES
        -- Anaco
        ('Anaco', 'Anaco'),
        ('Anaco', 'San Joaquín'),

        -- Aragua
        ('Aragua', 'Aragua de Barcelona'),
        ('Aragua', 'Cachipo'),

        -- Diego Bautista Urbaneja
        ('Diego Bautista Urbaneja', 'Lechería'),
        ('Diego Bautista Urbaneja', 'El Morro'),

        -- Fernando de Peñalver
        ('Fernando de Peñalver', 'Puerto Píritu'),
        ('Fernando de Peñalver', 'San Miguel'),
        ('Fernando de Peñalver', 'Sucre'),

        -- Francisco del Carmen Carvajal
        ('Francisco del Carmen Carvajal', 'Valle de Guanape'),
        ('Francisco del Carmen Carvajal', 'Santa Bárbara'),

        -- Francisco de Miranda
        ('Francisco de Miranda', 'Pariaguán'),
        ('Francisco de Miranda', 'Atapirire'),
        ('Francisco de Miranda', 'Boca del Pao'),
        ('Francisco de Miranda', 'El Pao'),

        -- Guanta
        ('Guanta', 'Guanta'),
        ('Guanta', 'Chorrerón'),

        -- Independencia
        ('Independencia', 'Soledad'),
        ('Independencia', 'Mamo'),

        -- José Gregorio Monagas
        ('José Gregorio Monagas', 'Mapire'),
        ('José Gregorio Monagas', 'Piar'),
        ('José Gregorio Monagas', 'San Diego de Cabrutica'),
        ('José Gregorio Monagas', 'Santa Clara'),
        ('José Gregorio Monagas', 'Uverito'),
        ('José Gregorio Monagas', 'Zuata'),

        -- Juan Antonio Sotillo
        ('Juan Antonio Sotillo', 'Puerto La Cruz'),
        ('Juan Antonio Sotillo', 'Pozuelos'),

        -- Juan Manuel Cajigal
        ('Juan Manuel Cajigal', 'Onoto'),
        ('Juan Manuel Cajigal', 'San Pablo'),

        -- Libertad
        ('Libertad', 'San Mateo'),
        ('Libertad', 'El Carito'),
        ('Libertad', 'Santa Inés'),
        ('Libertad', 'La Romereña'),

        -- Manuel Ezequiel Bruzual
        ('Manuel Ezequiel Bruzual', 'Clarines'),
        ('Manuel Ezequiel Bruzual', 'Guanape'),
        ('Manuel Ezequiel Bruzual', 'Sabana de Uchire'),

        -- Pedro María Freites
        ('Pedro María Freites', 'Cantaura'),
        ('Pedro María Freites', 'Libertador'),
        ('Pedro María Freites', 'Santa Rosa'),
        ('Pedro María Freites', 'Urica'),

        -- Píritu
        ('Píritu', 'Píritu'),
        ('Píritu', 'San Francisco'),

        -- San José de Guanipa
        ('San José de Guanipa', 'San José de Guanipa'),

        -- San Juan de Capistrano
        ('San Juan de Capistrano', 'Boca de Uchire'),
        ('San Juan de Capistrano', 'Boca de Chávez'),

        -- Santa Ana
        ('Santa Ana', 'Santa Ana'),
        ('Santa Ana', 'Pueblo Nuevo'),

        -- Simón Bolívar
        ('Simón Bolívar', 'El Carmen'),
        ('Simón Bolívar', 'San Cristóbal'),
        ('Simón Bolívar', 'Bergantín'),
        ('Simón Bolívar', 'Caigua'),
        ('Simón Bolívar', 'El Pilar'),
        ('Simón Bolívar', 'Naricual'),

        -- Simón Rodríguez
        ('Simón Rodríguez', 'Edmundo Barrios'),
        ('Simón Rodríguez', 'Miguel Otero Silva'),

        -- Sir Arthur McGregor
        ('Sir Arthur McGregor', 'El Chaparro'),
        ('Sir Arthur McGregor', 'Tomás Alfaro Calatrava')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_anzoategui d
JOIN estados e ON e.nombre ILIKE 'ANZOÁTEGUI' OR e.nombre ILIKE 'ANZOATEGUI'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Simón Bolívar' AND m.nombre ILIKE '%Bolívar%')
       OR (d.municipio = 'Diego Bautista Urbaneja' AND m.nombre ILIKE '%Urbaneja%')
       OR (d.municipio = 'Francisco del Carmen Carvajal' AND m.nombre ILIKE '%Carvajal%')
       OR (d.municipio = 'Sir Arthur McGregor' AND m.nombre ILIKE '%McGregor%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: MONAGAS (13 municipios / 44 parroquias)
-- ============================================================================
BEGIN;

WITH datos_monagas (municipio, parroquia) AS (
    VALUES
        -- Acosta
        ('Acosta', 'San Antonio de Capayacuar'),
        ('Acosta', 'San Francisco'),

        -- Aguasay
        ('Aguasay', 'Aguasay'),

        -- Bolívar
        ('Bolívar', 'Caripito'),

        -- Caripe
        ('Caripe', 'Caripe'),
        ('Caripe', 'El Guácharo'),
        ('Caripe', 'La Guanota'),
        ('Caripe', 'Sabana de Piedra'),
        ('Caripe', 'San Agustín'),
        ('Caripe', 'Teresén'),

        -- Cedeño
        ('Cedeño', 'Caicara'),
        ('Cedeño', 'Areo'),
        ('Cedeño', 'San Félix'),
        ('Cedeño', 'Viento Fresco'),

        -- Ezequiel Zamora
        ('Ezequiel Zamora', 'Punta de Mata'),
        ('Ezequiel Zamora', 'El Tejero'),

        -- Libertador
        ('Libertador', 'Temblador'),
        ('Libertador', 'Chaguaramas'),
        ('Libertador', 'Las Alhuacas'),
        ('Libertador', 'Tabasca'),

        -- Maturín
        ('Maturín', 'Alto de los Godos'),
        ('Maturín', 'Boquerón'),
        ('Maturín', 'Las Cocuizas'),
        ('Maturín', 'La Cruz'),
        ('Maturín', 'San Simón'),
        ('Maturín', 'El Corozo'),
        ('Maturín', 'El Furrial'),
        ('Maturín', 'Jusepín'),
        ('Maturín', 'La Pica'),
        ('Maturín', 'San Vicente'),
        ('Maturín', 'Santa Cruz'),

        -- Piar
        ('Piar', 'Aragua de Maturín'),
        ('Piar', 'Aparicio'),
        ('Piar', 'Chaguaramal'),
        ('Piar', 'El Pinto'),
        ('Piar', 'Guanaguana'),
        ('Piar', 'La Toscana'),
        ('Piar', 'Taguaya'),

        -- Punceres
        ('Punceres', 'Quiriquire'),
        ('Punceres', 'Cachipo'),

        -- Santa Bárbara
        ('Santa Bárbara', 'Santa Bárbara'),

        -- Sotillo
        ('Sotillo', 'Barrancas'),
        ('Sotillo', 'Los Barrancos de Fajardo'),

        -- Uracoa
        ('Uracoa', 'Uracoa')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_monagas d
JOIN estados e ON e.nombre ILIKE 'MONAGAS'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Ezequiel Zamora' AND m.nombre ILIKE '%Zamora%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;

-- ============================================================================
-- Carga de Parroquias — Estado: FALCÓN (25 municipios)
-- ============================================================================
BEGIN;

WITH datos_falcon (municipio, parroquia) AS (
    VALUES
        -- Acosta
        ('Acosta', 'Capadare'),
        ('Acosta', 'La Pastora'),
        ('Acosta', 'Libertador'),
        ('Acosta', 'San Juan de los Cayos'),

        -- Bolívar
        ('Bolívar', 'Aracua'),
        ('Bolívar', 'La Peña'),
        ('Bolívar', 'San Luis'),

        -- Buchivacoa
        ('Buchivacoa', 'Bariro'),
        ('Buchivacoa', 'Borojó'),
        ('Buchivacoa', 'Capatárida'),
        ('Buchivacoa', 'Guajiro'),
        ('Buchivacoa', 'Seque'),
        ('Buchivacoa', 'Valle de Eroa'),
        ('Buchivacoa', 'Zazárida'),

        -- Cacique Manaure
        ('Cacique Manaure', 'Cacique Manaure'),

        -- Carirubana
        ('Carirubana', 'Carirubana'),
        ('Carirubana', 'Norte'),
        ('Carirubana', 'Santa Ana'),
        ('Carirubana', 'Punta Cardón'),

        -- Colina
        ('Colina', 'La Vela de Coro'),
        ('Colina', 'Acurigua'),
        ('Colina', 'Guaibacoa'),
        ('Colina', 'Las Calderas'),
        ('Colina', 'Macoruca'),

        -- Dabajuro
        ('Dabajuro', 'Dabajuro'),

        -- Democracia
        ('Democracia', 'Agua Clara'),
        ('Democracia', 'Avaria'),
        ('Democracia', 'Pedregal'),
        ('Democracia', 'Piedra Grande'),
        ('Democracia', 'Purureche'),

        -- Falcón
        ('Falcón', 'Pueblo Nuevo'),
        ('Falcón', 'Adaure'),
        ('Falcón', 'Adícora'),
        ('Falcón', 'Baraived'),
        ('Falcón', 'Buena Vista'),
        ('Falcón', 'Jadacaquiva'),
        ('Falcón', 'El Vínculo'),
        ('Falcón', 'El Hato'),
        ('Falcón', 'Moruy'),

        -- Federación
        ('Federación', 'Churuguara'),
        ('Federación', 'Agua Larga'),
        ('Federación', 'El Paují'),
        ('Federación', 'Independencia'),
        ('Federación', 'Mapararí'),

        -- Jacura
        ('Jacura', 'Jacura'),
        ('Jacura', 'Agua Linda'),
        ('Jacura', 'Araurima'),

        -- José Laurencio Silva
        ('José Laurencio Silva', 'Tucacas'),
        ('José Laurencio Silva', 'Boca de Aroa'),

        -- Los Taques
        ('Los Taques', 'Los Taques'),
        ('Los Taques', 'Judibana'),

        -- Mauroa
        ('Mauroa', 'Mene de Mauroa'),
        ('Mauroa', 'San Félix'),
        ('Mauroa', 'Casigua'),

        -- Miranda
        ('Miranda', 'San Antonio'),
        ('Miranda', 'San Gabriel'),
        ('Miranda', 'Santa Ana'),
        ('Miranda', 'Guzmán Guillermo'),
        ('Miranda', 'Mitare'),
        ('Miranda', 'Río Seco'),
        ('Miranda', 'Sabaneta'),

        -- Monseñor Iturriza
        ('Monseñor Iturriza', 'Chichiriviche'),
        ('Monseñor Iturriza', 'Boca del Tocuyo'),
        ('Monseñor Iturriza', 'Tocuyo de la Costa'),

        -- Palmasola
        ('Palmasola', 'Palmasola'),

        -- Petit
        ('Petit', 'Cabure'),
        ('Petit', 'Colina'),
        ('Petit', 'Curimagua'),

        -- Píritu
        ('Píritu', 'Píritu'),
        ('Píritu', 'San José de la Costa'),

        -- San Francisco
        ('San Francisco', 'Mirimire'),

        -- Sucre
        ('Sucre', 'La Cruz de Taratara'),
        ('Sucre', 'Sucre'),
        ('Sucre', 'Pecaya'),

        -- Tocópero
        ('Tocópero', 'Tocópero'),

        -- Unión
        ('Unión', 'Santa Cruz de Bucaral'),
        ('Unión', 'El Charal'),
        ('Unión', 'Las Vegas del Tuy'),

        -- Urumaco
        ('Urumaco', 'Urumaco'),
        ('Urumaco', 'Bruzual'),

        -- Zamora
        ('Zamora', 'Puerto Cumarebo'),
        ('Zamora', 'La Ciénaga'),
        ('Zamora', 'La Soledad'),
        ('Zamora', 'Pueblo Cumarebo'),
        ('Zamora', 'Zazárida')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_falcon d
JOIN estados e ON e.nombre ILIKE 'FALCÓN' OR e.nombre ILIKE 'FALCON'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'José Laurencio Silva' AND m.nombre ILIKE '%Silva%')
       OR (d.municipio = 'Palmasola' AND (m.nombre ILIKE 'Palmasola' OR m.nombre ILIKE 'Palma Sola'))
       OR (d.municipio = 'Monseñor Iturriza' AND m.nombre ILIKE '%Iturriza%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;

-- ============================================================================
-- Carga de Parroquias — Estado: GUÁRICO (15 municipios / 39 parroquias)
-- ============================================================================
BEGIN;

WITH datos_guarico (municipio, parroquia) AS (
    VALUES
        -- Camaguán
        ('Camaguán', 'Camaguán'),
        ('Camaguán', 'Puerto Miranda'),
        ('Camaguán', 'Uverito'),

        -- Chaguaramas
        ('Chaguaramas', 'Chaguaramas'),

        -- El Socorro
        ('El Socorro', 'El Socorro'),

        -- Francisco de Miranda
        ('Francisco de Miranda', 'Calabozo'),
        ('Francisco de Miranda', 'El Calvario'),
        ('Francisco de Miranda', 'El Rastro'),
        ('Francisco de Miranda', 'Guardatinajas'),

        -- José Félix Ribas
        ('José Félix Ribas', 'Tucupido'),
        ('José Félix Ribas', 'San Rafael de Laya'),

        -- José Tadeo Monagas
        ('José Tadeo Monagas', 'Altagracia de Orituco'),
        ('José Tadeo Monagas', 'San Rafael de Orituco'),
        ('José Tadeo Monagas', 'San Francisco Javier de Lezama'),
        ('José Tadeo Monagas', 'Paso Real de Macaira'),
        ('José Tadeo Monagas', 'Carlos Soublette'),
        ('José Tadeo Monagas', 'San Francisco de Macaira'),
        ('José Tadeo Monagas', 'Libertad de Orituco'),

        -- Juan Germán Roscio
        ('Juan Germán Roscio', 'San Juan de los Morros'),
        ('Juan Germán Roscio', 'Cantagallo'),
        ('Juan Germán Roscio', 'Parapara'),

        -- Juan José Rondón
        ('Juan José Rondón', 'Las Mercedes'),
        ('Juan José Rondón', 'Cabruta'),
        ('Juan José Rondón', 'Santa Rita de Manapire'),

        -- Julián Mellado
        ('Julián Mellado', 'El Sombrero'),
        ('Julián Mellado', 'Sosa'),

        -- Leonardo Infante
        ('Leonardo Infante', 'Valle de la Pascua'),
        ('Leonardo Infante', 'Espino'),

        -- Ortiz
        ('Ortiz', 'Ortiz'),
        ('Ortiz', 'San José de Tiznados'),
        ('Ortiz', 'San Francisco de Tiznados'),
        ('Ortiz', 'San Lorenzo de Tiznados'),

        -- Pedro Zaraza
        ('Pedro Zaraza', 'Zaraza'),
        ('Pedro Zaraza', 'San José de Unare'),

        -- San Jerónimo de Guayabal
        ('San Jerónimo de Guayabal', 'Guayabal'),
        ('San Jerónimo de Guayabal', 'Cazorla'),

        -- San José de Guaribe
        ('San José de Guaribe', 'San José de Guaribe'),

        -- Santa María de Ipire
        ('Santa María de Ipire', 'Santa María de Ipire'),
        ('Santa María de Ipire', 'Altamira')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_guarico d
JOIN estados e ON e.nombre ILIKE 'GUÁRICO' OR e.nombre ILIKE 'GUARICO'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Francisco de Miranda' AND m.nombre ILIKE '%Miranda%')
       OR (d.municipio = 'Juan José Rondón' AND (m.nombre ILIKE '%Rondón%' OR m.nombre ILIKE '%Rondon%' OR m.nombre ILIKE '%Mercedes%'))
       OR (d.municipio = 'San Jerónimo de Guayabal' AND (m.nombre ILIKE '%Guayabal%' OR m.nombre ILIKE '%Jerónimo%' OR m.nombre ILIKE '%Geronimo%'))
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: BARINAS (12 municipios)
-- ============================================================================
BEGIN;

WITH datos_barinas (municipio, parroquia) AS (
    VALUES
        -- Alberto Arvelo Torrealba
        ('Alberto Arvelo Torrealba', 'Sabaneta'),
        ('Alberto Arvelo Torrealba', 'Juan Antonio Rodríguez Domínguez'),

        -- Andrés Eloy Blanco
        ('Andrés Eloy Blanco', 'El Cantón'),
        ('Andrés Eloy Blanco', 'Santa Cruz de Guacas'),
        ('Andrés Eloy Blanco', 'Puerto Vivas'),

        -- Antonio José de Sucre
        ('Antonio José de Sucre', 'Ticoporo'),
        ('Antonio José de Sucre', 'Nicolás Pulido'),
        ('Antonio José de Sucre', 'Andrés Bello'),

        -- Arismendi
        ('Arismendi', 'Arismendi'),
        ('Arismendi', 'Guadarrama'),
        ('Arismendi', 'La Unión'),
        ('Arismendi', 'San Antonio'),

        -- Barinas
        ('Barinas', 'Barinas'),
        ('Barinas', 'Alfredo Arvelo Larriva'),
        ('Barinas', 'San Silvestre'),
        ('Barinas', 'Santa Inés'),
        ('Barinas', 'Santa Lucía'),
        ('Barinas', 'Torunos'),
        ('Barinas', 'El Carmen'),
        ('Barinas', 'Rómulo Betancourt'),
        ('Barinas', 'Corazón de Jesús'),
        ('Barinas', 'Ramón Ignacio Méndez'),
        ('Barinas', 'Alto Barinas'),
        ('Barinas', 'Manuel Palacio Fajardo'),
        ('Barinas', 'Juan Antonio Rodríguez Domínguez'),
        ('Barinas', 'Dominga Ortiz de Páez'),

        -- Bolívar
        ('Bolívar', 'Barinitas'),
        ('Bolívar', 'Altamira de Cáceres'),
        ('Bolívar', 'Calderas'),

        -- Cruz Paredes
        ('Cruz Paredes', 'Barrancas'),
        ('Cruz Paredes', 'El Socorro'),
        ('Cruz Paredes', 'Masparrito'),

        -- Ezequiel Zamora
        ('Ezequiel Zamora', 'Santa Bárbara'),
        ('Ezequiel Zamora', 'Pedro Briceño Méndez'),
        ('Ezequiel Zamora', 'Ramón Ignacio Méndez'),
        ('Ezequiel Zamora', 'José Ignacio del Pumar'),

        -- Obispos
        ('Obispos', 'Obispos'),
        ('Obispos', 'Los Guasimitos'),
        ('Obispos', 'El Real'),
        ('Obispos', 'La Luz'),

        -- Pedraza
        ('Pedraza', 'Ciudad Bolivia'),
        ('Pedraza', 'José Ignacio Briceño'),
        ('Pedraza', 'José Félix Ribas'),
        ('Pedraza', 'Páez'),

        -- Rojas
        ('Rojas', 'Libertad'),
        ('Rojas', 'Dolores'),
        ('Rojas', 'Santa Rosa'),
        ('Rojas', 'Palacio Fajardo'),
        ('Rojas', 'Simón Rodríguez'),

        -- Sosa
        ('Sosa', 'Ciudad de Nutrias'),
        ('Sosa', 'El Regalo'),
        ('Sosa', 'Puerto Nutrias'),
        ('Sosa', 'Santa Catalina'),
        ('Sosa', 'Simón Bolívar')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_barinas d
JOIN estados e ON e.nombre ILIKE 'BARINAS'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Alberto Arvelo Torrealba' AND m.nombre ILIKE '%Torrealba%')
       OR (d.municipio = 'Antonio José de Sucre' AND m.nombre ILIKE '%Sucre%')
       OR (d.municipio = 'Cruz Paredes' AND m.nombre ILIKE '%Paredes%')
       OR (d.municipio = 'Ezequiel Zamora' AND m.nombre ILIKE '%Zamora%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: APURE (7 municipios / 26 parroquias)
-- ============================================================================
BEGIN;

WITH datos_apure (municipio, parroquia) AS (
    VALUES
        -- Achaguas
        ('Achaguas', 'Achaguas'),
        ('Achaguas', 'Apurito'),
        ('Achaguas', 'El Yagual'),
        ('Achaguas', 'Guachara'),
        ('Achaguas', 'Mucuritas'),
        ('Achaguas', 'Queseras del Medio'),

        -- Biruaca
        ('Biruaca', 'Biruaca'),

        -- Muñoz
        ('Muñoz', 'Bruzual'),
        ('Muñoz', 'Mantecal'),
        ('Muñoz', 'Quintero'),
        ('Muñoz', 'Rincón Hondo'),
        ('Muñoz', 'San Vicente'),

        -- Páez
        ('Páez', 'Guasdualito'),
        ('Páez', 'Aramendi'),
        ('Páez', 'El Amparo'),
        ('Páez', 'San Camilo'),
        ('Páez', 'Urdaneta'),

        -- Pedro Camejo
        ('Pedro Camejo', 'San Juan de Payara'),
        ('Pedro Camejo', 'Codazzi'),
        ('Pedro Camejo', 'Cunaviche'),

        -- Rómulo Gallegos
        ('Rómulo Gallegos', 'Elorza'),
        ('Rómulo Gallegos', 'La Trinidad'),

        -- San Fernando
        ('San Fernando', 'San Fernando'),
        ('San Fernando', 'El Recreo'),
        ('San Fernando', 'Peñalver'),
        ('San Fernando', 'San Rafael de Atamaica')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_apure d
JOIN estados e ON e.nombre ILIKE 'APURE'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Muñoz' AND (m.nombre ILIKE '%Muñoz%' OR m.nombre ILIKE '%Munoz%'))
       OR (d.municipio = 'Páez' AND (m.nombre ILIKE '%Páez%' OR m.nombre ILIKE '%Paez%'))
       OR (d.municipio = 'Pedro Camejo' AND m.nombre ILIKE '%Camejo%')
       OR (d.municipio = 'Rómulo Gallegos' AND (m.nombre ILIKE '%Rómulo Gallegos%' OR m.nombre ILIKE '%Romulo Gallegos%'))
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: PORTUGUESA (14 municipios / 41 parroquias)
-- ============================================================================
BEGIN;

WITH datos_portuguesa (municipio, parroquia) AS (
    VALUES
        -- Agua Blanca
        ('Agua Blanca', 'Agua Blanca'),

        -- Araure
        ('Araure', 'Araure'),
        ('Araure', 'Río Acarigua'),

        -- Esteller
        ('Esteller', 'Píritu'),
        ('Esteller', 'Uveral'),

        -- Guanare
        ('Guanare', 'Guanare'),
        ('Guanare', 'Córdova'),
        ('Guanare', 'San José de la Montaña'),
        ('Guanare', 'San Juan de Guanaguanare'),
        ('Guanare', 'Virgen de Coromoto'),

        -- Guanarito
        ('Guanarito', 'Guanarito'),
        ('Guanarito', 'Trinidad de la Capilla'),
        ('Guanarito', 'Divina Pastora'),

        -- Monseñor José Vicente de Unda
        ('Monseñor José Vicente de Unda', 'Chabasquén'),
        ('Monseñor José Vicente de Unda', 'Peña Blanca'),

        -- Ospino
        ('Ospino', 'Ospino'),
        ('Ospino', 'Aparición'),
        ('Ospino', 'La Estación'),

        -- Páez
        ('Páez', 'Acarigua'),
        ('Páez', 'Payara'),
        ('Páez', 'Pimpinela'),
        ('Páez', 'Ramón Peraza'),

        -- Papelón
        ('Papelón', 'Papelón'),
        ('Papelón', 'Caño Delgadito'),

        -- San Genaro de Boconoíto
        ('San Genaro de Boconoíto', 'Boconoíto'),
        ('San Genaro de Boconoíto', 'Antolín Tovar Aquino'),

        -- San Rafael de Onoto
        ('San Rafael de Onoto', 'San Rafael de Onoto'),
        ('San Rafael de Onoto', 'Santa Fé'),
        ('San Rafael de Onoto', 'Thelmo Morles'),

        -- Santa Rosalía
        ('Santa Rosalía', 'Florida'),
        ('Santa Rosalía', 'El Playón'),

        -- Sucre
        ('Sucre', 'Biscucuy'),
        ('Sucre', 'Concepción'),
        ('Sucre', 'San Rafael de Palo Alzado'),
        ('Sucre', 'San José de Saguaz'),
        ('Sucre', 'Uvencio Antonio Velásquez'),
        ('Sucre', 'Villa Rosa'),

        -- Turén
        ('Turén', 'Villa Bruzual'),
        ('Turén', 'Canelones'),
        ('Turén', 'Santa Cruz'),
        ('Turén', 'San Isidro Labrador la colonia')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_portuguesa d
JOIN estados e ON e.nombre ILIKE 'PORTUGUESA'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Monseñor José Vicente de Unda' AND m.nombre ILIKE '%Unda%')
       OR (d.municipio = 'San Genaro de Boconoíto' AND (m.nombre ILIKE '%Boconoíto%' OR m.nombre ILIKE '%Boconoito%'))
       OR (d.municipio = 'San Rafael de Onoto' AND m.nombre ILIKE '%Onoto%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: COJEDES (9 municipios / 15 parroquias)
-- ============================================================================
BEGIN;

WITH datos_cojedes (municipio, parroquia) AS (
    VALUES
        -- Anzoátegui
        ('Anzoátegui', 'Cojedes'),
        ('Anzoátegui', 'Juan de Mata Suárez'),

        -- Girardot
        ('Girardot', 'El Baúl'),
        ('Girardot', 'Sucre'),

        -- Lima Blanco
        ('Lima Blanco', 'Macapo'),
        ('Lima Blanco', 'La Aguadita'),

        -- Pao de San Juan Bautista
        ('Pao de San Juan Bautista', 'El Pao'),

        -- Ricaurte
        ('Ricaurte', 'Libertad de Cojedes'),
        ('Ricaurte', 'El Amparo'),

        -- Rómulo Gallegos
        ('Rómulo Gallegos', 'Rómulo Gallegos'),

        -- San Carlos
        ('San Carlos', 'San Carlos de Austria'),
        ('San Carlos', 'Juan Ángel Bravo'),
        ('San Carlos', 'Manuel Manrique'),

        -- Tinaco
        ('Tinaco', 'General en Jefe José Laurencio Silva'),

        -- Tinaquillo
        ('Tinaquillo', 'Tinaquillo')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_cojedes d
JOIN estados e ON e.nombre ILIKE 'COJEDES'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Anzoátegui' AND (m.nombre ILIKE '%Anzoátegui%' OR m.nombre ILIKE '%Anzoategui%'))
       OR (d.municipio = 'Pao de San Juan Bautista' AND (m.nombre ILIKE '%Pao%' OR m.nombre ILIKE '%Bautista%'))
       OR (d.municipio = 'Rómulo Gallegos' AND (m.nombre ILIKE '%Rómulo Gallegos%' OR m.nombre ILIKE '%Romulo Gallegos%'))
       OR (d.municipio = 'San Carlos' AND (m.nombre ILIKE '%San Carlos%' OR m.nombre ILIKE '%Ezequiel Zamora%'))
       OR (d.municipio = 'Tinaquillo' AND (m.nombre ILIKE '%Tinaquillo%' OR m.nombre ILIKE '%Falcón%' OR m.nombre ILIKE '%Falcon%'))
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: TRUJILLO (20 municipios / 93 parroquias)
-- ============================================================================
BEGIN;

WITH datos_trujillo (municipio, parroquia) AS (
    VALUES
        -- Andrés Bello
        ('Andrés Bello', 'Santa Isabel'),
        ('Andrés Bello', 'Araguaney'),
        ('Andrés Bello', 'El Jaguito'),
        ('Andrés Bello', 'La Esperanza'),

        -- Boconó
        ('Boconó', 'Boconó'),
        ('Boconó', 'El Carmen'),
        ('Boconó', 'Mosquey'),
        ('Boconó', 'Ayacucho'),
        ('Boconó', 'Burbusay'),
        ('Boconó', 'General Ribas'),
        ('Boconó', 'Guaramacal'),
        ('Boconó', 'Vega de Guaramacal'),
        ('Boconó', 'Monseñor Jáuregui'),
        ('Boconó', 'Rafael Rangel'),
        ('Boconó', 'San Miguel'),
        ('Boconó', 'San José'),

        -- Bolívar
        ('Bolívar', 'Sabana Grande'),
        ('Bolívar', 'Cheregüé'),
        ('Bolívar', 'Granados'),

        -- Candelaria
        ('Candelaria', 'Chejendé'),
        ('Candelaria', 'Arnoldo Gabaldón'),
        ('Candelaria', 'Bolivia'),
        ('Candelaria', 'Carrillo'),
        ('Candelaria', 'Cegarra'),
        ('Candelaria', 'Manuel Salvador Ulloa'),
        ('Candelaria', 'San José'),

        -- Carache
        ('Carache', 'Carache'),
        ('Carache', 'Cuicas'),
        ('Carache', 'La Concepción'),
        ('Carache', 'Panamericana'),
        ('Carache', 'Santa Cruz'),

        -- Escuque
        ('Escuque', 'Escuque'),
        ('Escuque', 'La Unión'),
        ('Escuque', 'Sabana Libre'),
        ('Escuque', 'Santa Rita'),

        -- José Felipe Márquez Cañizales
        ('José Felipe Márquez Cañizales', 'El Socorro'),
        ('José Felipe Márquez Cañizales', 'Antonio José de Sucre'),
        ('José Felipe Márquez Cañizales', 'Los Caprichos'),

        -- Juan Vicente Campo Elías
        ('Juan Vicente Campo Elías', 'Campo Elías'),
        ('Juan Vicente Campo Elías', 'Arnoldo Gabaldón'),

        -- La Ceiba
        ('La Ceiba', 'Santa Apolonia'),
        ('La Ceiba', 'El Progreso'),
        ('La Ceiba', 'La Ceiba'),
        ('La Ceiba', 'Tres de Febrero'),

        -- Miranda
        ('Miranda', 'El Dividive'),
        ('Miranda', 'Agua Caliente'),
        ('Miranda', 'Agua Santa'),
        ('Miranda', 'El Cenizo'),
        ('Miranda', 'Valerita'),

        -- Monte Carmelo
        ('Monte Carmelo', 'Monte Carmelo'),
        ('Monte Carmelo', 'Buena Vista'),
        ('Monte Carmelo', 'Santa María del Horcón'),

        -- Motatán
        ('Motatán', 'Motatán'),
        ('Motatán', 'El Baño'),
        ('Motatán', 'Jalisco'),

        -- Pampán
        ('Pampán', 'Pampán'),
        ('Pampán', 'Flor de Patria'),
        ('Pampán', 'La Paz'),
        ('Pampán', 'Santa Ana'),

        -- Pampanito
        ('Pampanito', 'Pampanito'),
        ('Pampanito', 'La Concepción'),
        ('Pampanito', 'Pampanito II'),

        -- Rafael Rangel
        ('Rafael Rangel', 'Betijoque'),
        ('Rafael Rangel', 'José Gregorio Hernández'),
        ('Rafael Rangel', 'La Pueblita'),
        ('Rafael Rangel', 'Los Cedros'),

        -- San Rafael de Carvajal
        ('San Rafael de Carvajal', 'Carvajal'),
        ('San Rafael de Carvajal', 'Antonio Nicolás Briceño'),
        ('San Rafael de Carvajal', 'Campo Alegre'),
        ('San Rafael de Carvajal', 'José Leonardo Suárez'),

        -- Sucre
        ('Sucre', 'Sabana de Mendoza'),
        ('Sucre', 'El Paraíso'),
        ('Sucre', 'Junín'),
        ('Sucre', 'Valmore Rodríguez'),

        -- Trujillo
        ('Trujillo', 'Matriz'),
        ('Trujillo', 'Andrés Linares'),
        ('Trujillo', 'Chiquinquirá'),
        ('Trujillo', 'Cristóbal Mendoza'),
        ('Trujillo', 'Cruz Carrillo'),
        ('Trujillo', 'Monseñor Carrillo'),
        ('Trujillo', 'Tres Esquinas'),

        -- Urdaneta
        ('Urdaneta', 'La Quebrada'),
        ('Urdaneta', 'Cabimbú'),
        ('Urdaneta', 'Jajó'),
        ('Urdaneta', 'La Mesa'),
        ('Urdaneta', 'Santiago'),
        ('Urdaneta', 'Tuñame'),

        -- Valera
        ('Valera', 'Mercedes Díaz'),
        ('Valera', 'Juan Ignacio Montilla'),
        ('Valera', 'La Beatriz'),
        ('Valera', 'La Puerta'),
        ('Valera', 'Mendoza del Valle de Momboy'),
        ('Valera', 'San Luis')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_trujillo d
JOIN estados e ON e.nombre ILIKE 'TRUJILLO'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'José Felipe Márquez Cañizales' AND (m.nombre ILIKE '%Márquez Cañizales%' OR m.nombre ILIKE '%Marquez Canizales%'))
       OR (d.municipio = 'Juan Vicente Campo Elías' AND (m.nombre ILIKE '%Campo Elías%' OR m.nombre ILIKE '%Campo Elias%'))
       OR (d.municipio = 'San Rafael de Carvajal' AND m.nombre ILIKE '%Carvajal%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: YARACUY (14 municipios / 21 parroquias)
-- ============================================================================
BEGIN;

WITH datos_yaracuy (municipio, parroquia) AS (
    VALUES
        -- Aristides Bastidas
        ('Aristides Bastidas', 'San Pablo'),
        ('Aristides Bastidas', 'Farriar'),

        -- Bolívar
        ('Bolívar', 'Bolívar'),

        -- Bruzual
        ('Bruzual', 'Chivacoa'),
        ('Bruzual', 'Campo Elías'),

        -- Cocorote
        ('Cocorote', 'Cocorote'),

        -- Independencia
        ('Independencia', 'Independencia'),

        -- José Antonio Páez
        ('José Antonio Páez', 'José Antonio Páez'),

        -- La Trinidad
        ('La Trinidad', 'La Trinidad'),

        -- Manuel Monge
        ('Manuel Monge', 'Manuel Monge'),

        -- Nirgua
        ('Nirgua', 'Nirgua'),
        ('Nirgua', 'Salom'),
        ('Nirgua', 'Temerla'),

        -- Peña
        ('Peña', 'Yaritagua'),
        ('Peña', 'San Andrés'),

        -- San Felipe
        ('San Felipe', 'San Felipe'),
        ('San Felipe', 'Albarico'),
        ('San Felipe', 'Coronel Manuel Escalante'),

        -- Sucre
        ('Sucre', 'Sucre'),

        -- Urachiche
        ('Urachiche', 'Urachiche'),

        -- Veroes
        ('Veroes', 'Farriar'),
        ('Veroes', 'El Guayabo')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_yaracuy d
JOIN estados e ON e.nombre ILIKE 'YARACUY'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Aristides Bastidas' AND (m.nombre ILIKE '%Bastidas%' OR m.nombre ILIKE 'Arístides Bastidas'))
       OR (d.municipio = 'José Antonio Páez' AND (m.nombre ILIKE '%Páez%' OR m.nombre ILIKE '%Paez%'))
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: NUEVA ESPARTA (11 municipios / 23 parroquias)
-- ============================================================================
BEGIN;

WITH datos_nueva_esparta (municipio, parroquia) AS (
    VALUES
        -- Antolín del Campo
        ('Antolín del Campo', 'Antolín del Campo'),

        -- Arismendi
        ('Arismendi', 'Arismendi'),

        -- Díaz
        ('Díaz', 'San Juan Bautista'),
        ('Díaz', 'Zabala'),

        -- García
        ('García', 'García'),
        ('García', 'Francisco Fajardo'),

        -- Gómez
        ('Gómez', 'Santa Ana'),
        ('Gómez', 'Bolívar'),
        ('Gómez', 'Guevara'),
        ('Gómez', 'Matasiete'),
        ('Gómez', 'Sucre'),

        -- Maneiro
        ('Maneiro', 'Pampatar'),
        ('Maneiro', 'Aguirre'),

        -- Marcano
        ('Marcano', 'Juan Griego'),
        ('Marcano', 'Adrián'),

        -- Mariño
        ('Mariño', 'Mariño'),

        -- Península de Macanao
        ('Península de Macanao', 'San Francisco de Macanao'),
        ('Península de Macanao', 'Boca de Río'),

        -- Tubores
        ('Tubores', 'Punta de Piedras'),
        ('Tubores', 'Los Barales'),

        -- Villalba
        ('Villalba', 'San Pedro de Coche'),
        ('Villalba', 'Vicente Fuentes')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_nueva_esparta d
JOIN estados e ON e.nombre ILIKE 'NUEVA ESPARTA'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Antolín del Campo' AND (m.nombre ILIKE '%Antolín del Campo%' OR m.nombre ILIKE '%Antolin del Campo%'))
       OR (d.municipio = 'Díaz' AND (m.nombre ILIKE 'Díaz' OR m.nombre ILIKE 'Diaz'))
       OR (d.municipio = 'García' AND (m.nombre ILIKE 'García' OR m.nombre ILIKE 'Garcia'))
       OR (d.municipio = 'Gómez' AND (m.nombre ILIKE 'Gómez' OR m.nombre ILIKE 'Gomez'))
       OR (d.municipio = 'Mariño' AND (m.nombre ILIKE 'Mariño' OR m.nombre ILIKE 'Marino'))
       OR (d.municipio = 'Península de Macanao' AND m.nombre ILIKE '%Macanao%')
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: DELTA AMACURO (4 municipios / 20 parroquias)
-- ============================================================================
BEGIN;

WITH datos_delta_amacuro (municipio, parroquia) AS (
    VALUES
        -- Antonio Díaz
        ('Antonio Díaz', 'Curiapo'),
        ('Antonio Díaz', 'Almirante Luis Brión'),
        ('Antonio Díaz', 'Francisco Aniceto Lugo'),
        ('Antonio Díaz', 'Manuel Renaud'),
        ('Antonio Díaz', 'Padre Barral'),
        ('Antonio Díaz', 'Santos de Abelgas'),

        -- Casacoima
        ('Casacoima', 'Imataca'),
        ('Casacoima', 'Juan Bautista Arismendi'),
        ('Casacoima', 'Manuel Piar'),
        ('Casacoima', 'Rómulo Gallegos'),

        -- Pedernales
        ('Pedernales', 'Pedernales'),
        ('Pedernales', 'Luis Beltrán Prieto Figueroa'),

        -- Tucupita
        ('Tucupita', 'San José'),
        ('Tucupita', 'José Vidal Marcano'),
        ('Tucupita', 'Leonardo Ruiz Pineda'),
        ('Tucupita', 'Mariscal Antonio José de Sucre'),
        ('Tucupita', 'Monseñor Argimiro García'),
        ('Tucupita', 'Virgen del Valle'),
        ('Tucupita', 'San Rafael'),
        ('Tucupita', 'Juan Millán')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_delta_amacuro d
JOIN estados e ON e.nombre ILIKE 'DELTA AMACURO'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Antonio Díaz' AND (m.nombre ILIKE '%Antonio Díaz%' OR m.nombre ILIKE '%Antonio Diaz%'))
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: AMAZONAS (7 municipios / 25 parroquias)
-- ============================================================================
BEGIN;

WITH datos_amazonas (municipio, parroquia) AS (
    VALUES
        -- Alto Orinoco
        ('Alto Orinoco', 'La Esmeralda'),
        ('Alto Orinoco', 'Huachamacare'),
        ('Alto Orinoco', 'Marawaka'),
        ('Alto Orinoco', 'Mavaka'),
        ('Alto Orinoco', 'Sierra Parima'),

        -- Atabapo
        ('Atabapo', 'Atabapo'),
        ('Atabapo', 'Ucata'),
        ('Atabapo', 'Yapacana'),
        ('Atabapo', 'Caname'),

        -- Atures
        ('Atures', 'Fernando Girón Tovar'),
        ('Atures', 'Luis Alberto Gómez'),
        ('Atures', 'Parhueña'),
        ('Atures', 'Platanillal'),

        -- Autana
        ('Autana', 'Samariapo'),
        ('Autana', 'Sipapo'),
        ('Autana', 'Munduapo'),
        ('Autana', 'Guayapo'),
        ('Autana', 'Isla Ratón'),

        -- Manapiare
        ('Manapiare', 'Alto Ventuari'),
        ('Manapiare', 'Medio Ventuari'),
        ('Manapiare', 'Bajo Ventuari'),
        ('Manapiare', 'Manapiare'),

        -- Maroa
        ('Maroa', 'Maroa'),
        ('Maroa', 'Victorino'),
        ('Maroa', 'Comunidad'),

        -- Río Negro
        ('Río Negro', 'Casiquiare'),
        ('Río Negro', 'Cocuy'),
        ('Río Negro', 'San Carlos de Río Negro'),
        ('Río Negro', 'Solano')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_amazonas d
JOIN estados e ON e.nombre ILIKE 'AMAZONAS'
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR (d.municipio = 'Río Negro' AND (m.nombre ILIKE '%Río Negro%' OR m.nombre ILIKE '%Rio Negro%'))
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Entidad: DISTRITO CAPITAL (1 municipio / 22 parroquias)
-- ============================================================================
BEGIN;

WITH datos_distrito_capital (municipio, parroquia) AS (
    VALUES
        -- Libertador
        ('Libertador', '23 de Enero'),
        ('Libertador', 'Altagracia'),
        ('Libertador', 'Antímano'),
        ('Libertador', 'Caricuao'),
        ('Libertador', 'Catedral'),
        ('Libertador', 'Coche'),
        ('Libertador', 'El Junquito'),
        ('Libertador', 'El Paraíso'),
        ('Libertador', 'El Recreo'),
        ('Libertador', 'El Valle'),
        ('Libertador', 'La Candelaria'),
        ('Libertador', 'La Pastora'),
        ('Libertador', 'La Vega'),
        ('Libertador', 'Macarao'),
        ('Libertador', 'San Agustín'),
        ('Libertador', 'San Bernardino'),
        ('Libertador', 'San José'),
        ('Libertador', 'San Juan'),
        ('Libertador', 'San Pedro'),
        ('Libertador', 'Santa Rosalía'),
        ('Libertador', 'Santa Teresa'),
        ('Libertador', 'Sucre')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_distrito_capital d
JOIN estados e ON (e.nombre ILIKE 'DISTRITO CAPITAL' OR e.nombre ILIKE 'CARACAS')
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR m.nombre ILIKE '%Libertador%'
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;


-- ============================================================================
-- Carga de Parroquias — Estado: LA GUAIRA (1 municipio / 11 parroquias)
-- ============================================================================
BEGIN;

WITH datos_la_guaira (municipio, parroquia) AS (
    VALUES
        -- Vargas
        ('Vargas', 'Caraballeda'),
        ('Vargas', 'Carayaca'),
        ('Vargas', 'Carlos Soublette'),
        ('Vargas', 'Caruao'),
        ('Vargas', 'Catia La Mar'),
        ('Vargas', 'El Junko'),
        ('Vargas', 'La Guaira'),
        ('Vargas', 'Macuto'),
        ('Vargas', 'Maiquetía'),
        ('Vargas', 'Naiguatá'),
        ('Vargas', 'Urimare')
)
INSERT INTO parroquias (municipio_id, nombre)
SELECT m.id, d.parroquia
FROM datos_la_guaira d
JOIN estados e ON (e.nombre ILIKE 'LA GUAIRA' OR e.nombre ILIKE 'LA GUAIRA (VARGAS)' OR e.nombre ILIKE 'VARGAS')
JOIN municipios m ON m.estado_id = e.id
   AND (
       m.nombre ILIKE d.municipio
       OR m.nombre ILIKE '%Vargas%'
   )
ON CONFLICT (municipio_id, nombre) DO NOTHING;

COMMIT;