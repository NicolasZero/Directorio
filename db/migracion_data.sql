-- Carga completa de datos iniciales del portal INAMUJER.
-- Requiere una base vacia con el esquema creado mediante bd_portal.sql.
-- Ejecutar una sola vez. Todo se ejecuta en una transaccion: ante cualquier
-- validacion fallida, PostgreSQL revierte la carga completa.
-- Este archivo incluye los datos seed versionados en el repositorio; no extrae
-- datos de una base de produccion existente ni debe usarse como migracion in-place.

BEGIN;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM auth.roles)
       OR EXISTS (SELECT 1 FROM auth.status)
       OR EXISTS (SELECT 1 FROM auth.users)
       OR EXISTS (SELECT 1 FROM estados)
       OR EXISTS (SELECT 1 FROM municipios)
       OR EXISTS (SELECT 1 FROM parroquias)
       OR EXISTS (SELECT 1 FROM centros)
       OR EXISTS (SELECT 1 FROM defensoras)
       OR EXISTS (SELECT 1 FROM institucion)
       OR EXISTS (SELECT 1 FROM institucion_valores)
       OR EXISTS (SELECT 1 FROM institucion_logros)
       OR EXISTS (SELECT 1 FROM institucion_aliados)
       OR EXISTS (SELECT 1 FROM institucion_contacto)
       OR EXISTS (SELECT 1 FROM institucion_redes) THEN
        RAISE EXCEPTION 'migracion_data.sql requiere tablas sin datos. Use una base vacia o prepare una migracion especifica.';
    END IF;
END;
$$;

-- 1. Datos base: roles, estados, municipios y contenido institucional.
-- ============================================================================
-- Datos base de autenticacion, division territorial e informacion institucional.
-- Inserción de datos necesarios para que el sistema funcione:
--  - Roles y estados de autenticación
--  - Usuario administrador inicial
--  - División territorial nacional: Estados, Municipios y Parroquias
--  - Información institucional base (About: valores, logros, aliados, contacto, redes)
-- ============================================================================

INSERT INTO auth.roles (nombre, descripcion) VALUES
('Administrador', 'Administrador del sistema'),
('Noticia', 'Gestiona noticias y archivos'),
('Directorio', 'Gestiona centros del directorio');

INSERT INTO auth.status (id, nombre, descripcion) VALUES
(1, 'Activo', 'Usuario activo'),
(2, 'Inactivo', 'Usuario inactivo'),
(3, 'Eliminado', 'Usuario eliminado');

INSERT INTO auth.users (cedula, nombre, apellido, username, email, telefono, password, rol_id) SELECT
'12345678', 'Administrador', 'Administrador', 'admin', 'admin@admin.com', '04120000000', '$2b$10$GUT8F20qqtJZkJo4m/ugpeMAvlQPwDJD.tipGSDPjXSNzB2p8FgSK', roles.id
FROM auth.roles WHERE roles.nombre = 'Administrador';

INSERT INTO estados (id, nombre) VALUES (0, 'SIN ESPECIFICAR');
INSERT INTO municipios (id, nombre, estado_id) VALUES (0, 'SIN ESPECIFICAR', 0);

INSERT INTO estados (nombre) VALUES
('CARACAS'),
('ANZOATEGUI'),
('APURE'),
('ARAGUA'),
('BARINAS'),
('BOLIVAR'),
('CARABOBO'),
('COJEDES'),
('FALCON'),
('GUARICO'),
('LARA'),
('MERIDA'),
('MIRANDA'),
('MONAGAS'),
('NUEVA ESPARTA'),
('PORTUGUESA'),
('SUCRE'),
('TACHIRA'),
('TRUJILLO'),
('YARACUY'),
('ZULIA'),
('AMAZONAS'),
('DELTA AMACURO'),
('LA GUAIRA (VARGAS)'),
('GUYANA ESEQUIBA');

INSERT INTO municipios (nombre, estado_id) VALUES
('LIBERTADOR',1),
('ANACO',2),
('ARAGUA',2),
('SIMON BOLIVAR',2),
('BRUZUAL',2),
('CAJIGAL',2),
('FREITES',2),
('INDEPENDENCIA',2),
('LIBERTAD',2),
('MIRANDA',2),
('MONAGAS',2),
('PEÑALVER',2),
('SIMON RODRIGUEZ',2),
('SOTILLO',2),
('GUANIPA',2),
('GUANTA',2),
('PIRITU',2),
('M.L/DIEGO BAUTISTA U',2),
('CARVAJAL',2),
('SANTA ANA',2),
('MC GREGOR',2),
('S JUAN CAPISTRANO',2),
('ACHAGUAS',3),
('MUÑOZ',3),
('PAEZ',3),
('PEDRO CAMEJO',3),
('ROMULO GALLEGOS',3),
('SAN FERNANDO',3),
('BIRUACA',3),
('GIRARDOT (MARACAY)',4),
('SANTIAGO MARIÑO',4),
('JOSE FELIX RIVAS',4),
('SAN CASIMIRO',4),
('SAN SEBASTIAN',4),
('SUCRE',4),
('URDANETA',4),
('ZAMORA',4),
('LIBERTADOR',4),
('JOSE ANGEL LAMAS',4),
('BOLIVAR',4),
('SANTOS MICHELENA',4),
('MARIO B IRAGORRY',4),
('TOVAR',4),
('CAMATAGUA',4),
('JOSE R REVENGA',4),
('FRANCISCO LINARES A.',4),
('M.OCUMARE D LA COSTA',4),
('ARISMENDI',5),
('BARINAS',5),
('BOLIVAR',5),
('EZEQUIEL ZAMORA',5),
('OBISPOS',5),
('PEDRAZA',5),
('ROJAS',5),
('SOSA',5),
('ALBERTO ARVELO T',5),
('A JOSE DE SUCRE',5),
('CRUZ PAREDES',5),
('ANDRES E. BLANCO',5),
('CARONI',6),
('CEDEÑO',6),
('ANGOSTURA DEL ORINOCO (HERES)',6),
('PIAR',6),
('ROSCIO',6),
('SUCRE',6),
('SIFONTES',6),
('RAUL LEONI',6),
('GRAN SABANA',6),
('EL CALLAO',6),
('PADRE PEDRO CHIEN',6),
('BEJUMA',7),
('CARLOS ARVELO',7),
('DIEGO IBARRA',7),
('GUACARA',7),
('MONTALBAN',7),
('JUAN JOSE MORA',7),
('PUERTO CABELLO',7),
('SAN JOAQUIN',7),
('VALENCIA',7),
('MIRANDA',7),
('LOS GUAYOS',7),
('NAGUANAGUA',7),
('SAN DIEGO',7),
('LIBERTADOR',7),
('ANZOATEGUI',8),
('FALCON',8),
('GIRARDOT',8),
('MP PAO SN J BAUTISTA',8),
('RICAURTE',8),
('SAN CARLOS',8),
('TINACO',8),
('LIMA BLANCO',8),
('ROMULO GALLEGOS',8),
('ACOSTA',9),
('BOLIVAR',9),
('BUCHIVACOA',9),
('CARIRUBANA',9),
('COLINA',9),
('DEMOCRACIA',9),
('FALCON',9),
('FEDERACION',9),
('MAUROA',9),
('MIRANDA',9),
('PETIT',9),
('SILVA',9),
('ZAMORA',9),
('DABAJURO',9),
('MONS. ITURRIZA',9),
('LOS TAQUES',9),
('PIRITU',9),
('UNION',9),
('SAN FRANCISCO',9),
('JACURA',9),
('CACIQUE MANAURE',9),
('PALMA SOLA',9),
('SUCRE',9),
('URUMACO',9),
('TOCOPERO',9),
('INFANTE',10),
('MELLADO',10),
('MIRANDA',10),
('MONAGAS',10),
('RIBAS',10),
('JUAN GERMAN ROSCIO',10),
('ZARAZA',10),
('CAMAGUAN',10),
('S JOSE DE GUARIBE',10),
('LAS MERCEDES',10),
('EL SOCORRO',10),
('ORTIZ',10),
('S MARIA DE IPIRE',10),
('CHAGUARAMAS',10),
('SAN GERONIMO DE G',10),
('CRESPO',11),
('IRIBARREN',11),
('JIMENEZ',11),
('MORAN',11),
('PALAVECINO',11),
('TORRES',11),
('URDANETA',11),
('ANDRES E BLANCO',11),
('SIMON PLANAS',11),
('ALBERTO ADRIANI',12),
('ANDRES BELLO',12),
('ARZOBISPO CHACON',12),
('CAMPO ELIAS',12),
('GUARAQUE',12),
('JULIO CESAR SALAS',12),
('JUSTO BRICEÑO',12),
('LIBERTADOR',12),
('SANTOS MARQUINA',12),
('MIRANDA',12),
('ANTONIO PINTO S.',12),
('OB. RAMOS DE LORA',12),
('CARACCIOLO PARRA',12),
('CARDENAL QUINTERO',12),
('PUEBLO LLANO',12),
('RANGEL',12),
('RIVAS DAVILA',12),
('SUCRE',12),
('TOVAR',12),
('TULIO F CORDERO',12),
('PADRE NOGUERA',12),
('ARICAGUA',12),
('ZEA',12),
('ACEVEDO',13),
('BRION',13),
('GUAICAIPURO',13),
('INDEPENDENCIA',13),
('TOMAS LANDER',13),
('PAEZ',13),
('PAZ CASTILLO',13),
('PLAZA',13),
('SUCRE',13),
('URDANETA',13),
('ZAMORA',13),
('CRISTOBAL ROJAS',13),
('LOS SALIAS',13),
('ANDRES BELLO',13),
('SIMON BOLIVAR',13),
('BARUTA',13),
('CARRIZAL',13),
('CHACAO',13),
('EL HATILLO',13),
('BUROZ',13),
('PEDRO GUAL',13),
('ACOSTA',14),
('BOLIVAR',14),
('CARIPE',14),
('CEDEÑO',14),
('EZEQUIEL ZAMORA',14),
('LIBERTADOR',14),
('MATURIN',14),
('PIAR',14),
('PUNCERES',14),
('SOTILLO',14),
('AGUASAY',14),
('SANTA BARBARA',14),
('URACOA',14),
('ARISMENDI',15),
('DIAZ',15),
('GOMEZ',15),
('MANEIRO',15),
('MARCANO',15),
('MARIÑO',15),
('PENIN. DE MACANAO',15),
('VILLALBA(I.COCHE)',15),
('TUBORES',15),
('ANTOLIN DEL CAMPO',15),
('GARCIA',15),
('ARAURE',16),
('ESTELLER',16),
('GUANARE',16),
('GUANARITO',16),
('OSPINO',16),
('PAEZ',16),
('SUCRE',16),
('TUREN',16),
('M.JOSE V DE UNDA',16),
('AGUA BLANCA',16),
('PAPELON',16),
('GENARO BOCONOITO',16),
('S RAFAEL DE ONOTO',16),
('SANTA ROSALIA',16),
('ARISMENDI',17),
('BENITEZ',17),
('BERMUDEZ',17),
('CAJIGAL',17),
('MARIÑO',17),
('MEJIA',17),
('MONTES',17),
('RIBERO',17),
('SUCRE',17),
('VALDEZ',17),
('ANDRES E BLANCO',17),
('LIBERTADOR',17),
('ANDRES MATA',17),
('BOLIVAR',17),
('CRUZ S ACOSTA',17),
('AYACUCHO',18),
('BOLIVAR',18),
('INDEPENDENCIA',18),
('CARDENAS',18),
('JAUREGUI',18),
('JUNIN',18),
('LOBATERA',18),
('SAN CRISTOBAL',18),
('URIBANTE',18),
('CORDOBA',18),
('GARCIA DE HEVIA',18),
('GUASIMOS',18),
('MICHELENA',18),
('LIBERTADOR',18),
('PANAMERICANO',18),
('PEDRO MARIA UREÑA',18),
('SUCRE',18),
('ANDRES BELLO',18),
('FERNANDEZ FEO',18),
('LIBERTAD',18),
('SAMUEL MALDONADO',18),
('SEBORUCO',18),
('ANTONIO ROMULO C',18),
('FCO DE MIRANDA',18),
('JOSE MARIA VARGA',18),
('RAFAEL URDANETA',18),
('SIMON RODRIGUEZ',18),
('TORBES',18),
('SAN JUDAS TADEO',18),
('RAFAEL RANGEL',19),
('BOCONO',19),
('CARACHE',19),
('ESCUQUE',19),
('TRUJILLO',19),
('URDANETA',19),
('VALERA',19),
('CANDELARIA',19),
('MIRANDA',19),
('MONTE CARMELO',19),
('MOTATAN',19),
('PAMPAN',19),
('S RAFAEL CARVAJAL',19),
('SUCRE',19),
('ANDRES BELLO',19),
('BOLIVAR',19),
('JOSE F M CAÑIZAL',19),
('JUAN V CAMPO ELI',19),
('LA CEIBA',19),
('PAMPANITO',19),
('BOLIVAR',20),
('BRUZUAL',20),
('NIRGUA',20),
('SAN FELIPE',20),
('SUCRE',20),
('URACHICHE',20),
('PEÑA',20),
('JOSE ANTONIO PAEZ',20),
('LA TRINIDAD',20),
('COCOROTE',20),
('INDEPENDENCIA',20),
('ARISTIDES BASTID',20),
('MANUEL MONGE',20),
('VEROES',20),
('BARALT',21),
('SANTA RITA',21),
('COLON',21),
('MARA',21),
('MARACAIBO',21),
('MIRANDA',21),
('PAEZ',21),
('MACHIQUES DE P',21),
('SUCRE',21),
('LA CAÑADA DE U.',21),
('LAGUNILLAS',21),
('CATATUMBO',21),
('M/ROSARIO DE PERIJA',21),
('CABIMAS',21),
('VALMORE RODRIGUEZ',21),
('JESUS E LOSSADA',21),
('ALMIRANTE P',21),
('SAN FRANCISCO',21),
('JESUS M SEMPRUN',21),
('FRANCISCO J PULG',21),
('SIMON BOLIVAR',21),
('ATURES',22),
('ATABAPO',22),
('MAROA',22),
('RIO NEGRO',22),
('AUTANA',22),
('MANAPIARE',22),
('ALTO ORINOCO',22),
('TUCUPITA',23),
('PEDERNALES',23),
('ANTONIO DIAZ',23),
('CASACOIMA',23),
('VARGAS',24);

-- Inserciones para la tabla institucion y relacionadas (datos de example en about.tsx)
INSERT INTO institucion (
	id,
	nombre,
	nombre_corto,
	fecha_creacion,
	ley_creacion,
	descripcion,
	vision,
	mision
)
VALUES (
    1,
	'Instituto Nacional de la Mujer',
	'Inamujer',
	'25 de octubre de 1999',
	'Ley de Igualdad de Oportunidades para la Mujer',
	'El Instituto Nacional de la Mujer (Inamujer) fue creado para la defensa y materialización de los derechos de la población femenina y el incremento de su participación en las misiones, planes y programas sociales del Estado, como parte de un nuevo estado de derecho para este sector.',
	'Ser garante de la igualdad jurídica y real de las mujeres como instancia rectora de las políticas públicas con perspectiva de género.',
	'Ejercer, como ente rector, de las políticas públicas con perspectiva de género, emanadas del Ministerio Del Poder Popular Para La Mujer Y La Igualdad De Género, garantizando la igualdad de oportunidades de las mujeres y promoviendo su participación protagónica en los ámbitos político, económico, social, territorial e internacional en garantía de sus derechos.'
);

-- Valores
INSERT INTO institucion_valores (institucion_id, titulo, descripcion, icono, orden)
VALUES
	(1, 'Igualdad', 'Promovemos la igualdad de oportunidades entre hombres y mujeres', 'Heart', 1),
	(1, 'Protección', 'Defendemos los derechos de las mujeres contra toda forma de violencia', 'Shield', 2),
	(1, 'Empoderamiento', 'Fomentamos la autonomía y desarrollo integral de las mujeres', 'Users', 3),
	(1, 'Justicia', 'Garantizamos el acceso a la justicia y servicios legales', 'Scale', 4);

-- Logros
INSERT INTO institucion_logros (institucion_id, numero, titulo, descripcion, orden)
VALUES
	(1, '150+', 'Centros de Atención', 'Centros operativos a nivel nacional', 1),
	(1, '500K+', 'Mujeres Atendidas', 'Atenciones directas realizadas', 2),
	(1, '24', 'Estados Cubiertos', 'Presencia en todo el territorio nacional', 3),
	(1, '98%', 'Satisfacción', 'Tasa de satisfacción de usuarias', 4);

-- Aliados
INSERT INTO institucion_aliados (institucion_id, nombre, tipo)
VALUES
	(1, 'Ministerio del Poder Popular para la Mujer', 'Gubernamental'),
	(1, 'Centros de Atención y Formación Integral de la Mujer', 'Organismo Nacional'),
	(1, 'Banco de Desarrollo de la Mujer', 'Organismo Nacional'),
	(1, 'Escuela Feminista del Sur "Argelia Laya"', 'Organismo Nacional');

-- Contacto
INSERT INTO institucion_contacto (institucion_id, direccion, telefono, correo, horario)
VALUES
	(1, 'Av. Universidad, Edificio Inamujer, Caracas, Venezuela', '+58 212 555-1234', 'contacto@inamujer.gob.ve', 'Lunes a Viernes: 8:00 AM - 5:00 PM');

-- Redes sociales
INSERT INTO institucion_redes (institucion_id, nombre, url)
VALUES
	(1, 'Instagram', '#'),
	(1, 'Facebook', '#'),
	(1, 'Twitter', '#'),
	(1, 'YouTube', '#');

-- 2. Catalogo nacional de parroquias.
-- Carga idempotente de parroquias por estado y municipio de Venezuela.
-- Se inserta después de cargar los estados y municipios en este archivo.
-- Desarrollador: Ing. Marco Quintana | Fecha: 2026-12-01

-- ============================================================================
-- Ejemplo de carga organizada por Estado y Municipio (Distrito Capital)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: MIRANDA (21 municipios)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: ZULIA (21 municipios)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: CARABOBO (14 municipios)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: LARA (9 municipios)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: ARAGUA (18 municipios)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: TÁCHIRA (29 municipios / 66 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: BOLÍVAR (11 municipios)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: SUCRE (15 municipios)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: MÉRIDA (23 municipios / 86 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: ANZOÁTEGUI (21 municipios / 57 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: MONAGAS (13 municipios / 44 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: FALCÓN (25 municipios)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: GUÁRICO (15 municipios / 39 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: BARINAS (12 municipios)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: APURE (7 municipios / 26 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: PORTUGUESA (14 municipios / 41 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: COJEDES (9 municipios / 15 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: TRUJILLO (20 municipios / 93 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: YARACUY (14 municipios / 21 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: NUEVA ESPARTA (11 municipios / 23 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: DELTA AMACURO (4 municipios / 20 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: AMAZONAS (7 municipios / 25 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Entidad: DISTRITO CAPITAL (1 municipio / 22 parroquias)
-- ============================================================================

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

-- ============================================================================
-- Carga de Parroquias — Estado: LA GUAIRA (1 municipio / 11 parroquias)
-- ============================================================================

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

-- 3. Registros fuente de las 133 defensoras y sus centros.
-- ============================================================================
-- Script de importación de datos del directorio a la tabla unificada `centros`
-- Archivo generado desde: data.directorio.csv (133 registros)
-- Destino: PostgreSQL. Requiere ejecutar primero bd_portal.sql e migracion_data.sql.
-- Los IDs del archivo se guardan como fuente_id para permitir reimportaciones idempotentes.
-- ============================================================================

INSERT INTO centros (
    tipo_registro, fuente, fuente_id, nombre, descripcion, direccion, telefono,
    correo, foto, estado_id, municipio_id, horario, created_at
)
SELECT
    'DIRECTORIO', 'DIRECTORIO', source_data.id, source_data.nombre,
    source_data.descripcion, source_data.direccion, source_data.telefono,
    source_data.correo, source_data.foto, source_data.estado_id,
    source_data.municipio_id, source_data.horario, source_data.created_at::timestamp
FROM (VALUES
    (1, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'AMAZONAS', '0416-2738244', 'Chiquinquiraguinare.@gmail.com', NULL, 22, 324, NULL, '2026-06-19 19:01:01.273239'),
    (2, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'ALCALDIA DE SAN CARLOS DE RIO NEGRO', 'AMAZONAS', '416-4064257', 'Henquezdeybys339@gmail.com', NULL, 22, 327, NULL, '2026-06-19 19:01:01.273239'),
    (3, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'ALCALDIA DE MANAPIARE', 'AMAZONAS', '0426-4605708', 'Marbikeina25@gmail.com', NULL, 22, 329, NULL, '2026-06-19 19:01:01.273239'),
    (4, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE INAMUJER-', 'ANZOATEGUI', '0426-2864838', 'olgadelosangelesf@hotmail.com', NULL, 2, 4, NULL, '2026-06-19 19:01:01.273239'),
    (5, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIRCUITO JUDICIAL PENAL / EL TIGRE', 'ANZOATEGUI', '0424-8110786', 'yabrudymarjorie@', NULL, 2, 13, NULL, '2026-06-19 19:01:01.273239'),
    (6, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'ANZOATEGUI', '0426-3805978', 'islenias2005@gmail.com', NULL, 2, 14, NULL, '2026-06-19 19:01:01.273239'),
    (7, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIRCUITO JUDICIAL PENAL/ EL TIGRE', 'ANZOATEGUI', '0412-4983776', 'eglisabog@gmail.com', NULL, 2, 15, NULL, '2026-06-19 19:01:01.273239'),
    (8, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'ANZOATEGUI', '4163198521', 'francimar20.fo@gmail.com', NULL, 2, 20, NULL, '2026-06-19 19:01:01.273239'),
    (9, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'APURE', '0424-8929851', 'defensoriadelamujerapure@gmail.com', NULL, 3, 29, NULL, '2026-06-19 19:01:01.273239'),
    (10, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO MUNICIPAL DE LA MUJER / ACHAGUAS', 'APURE', '4120496111', 'josbelysleon@gmail,com', NULL, 3, 23, NULL, '2026-06-19 19:01:01.273239'),
    (11, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO MUNICIPAL DE LA MUJER / MUNICIPIO PAEZ', 'APURE', '4264755606', 'Yajairamilano774@gimail.com', NULL, 3, 25, NULL, '2026-06-19 19:01:01.273239'),
    (12, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO MUNICIPAL DE LA MUJER / MUNICIPIO SAN FERNANDO', 'APURE', '4144606588', 'angelicalopez3425025@gmail.com', NULL, 3, 28, NULL, '2026-06-19 19:01:01.273239'),
    (13, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO MUNICIPAL DE LA MUJER / MUNICIPIO ROMULO GALLEGOS', 'APURE', '4167337958', 'Cacedega21@gmail.com', NULL, 3, 27, NULL, '2026-06-19 19:01:01.273239'),
    (14, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM Y UAIM', 'ARAGUA', '0412-8671618', 'aurajerusel@gmail.com', NULL, 4, 30, NULL, '2026-06-19 19:01:01.273239'),
    (15, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CENTRO DE ASUNTO PARA LA MUJER', 'ARAGUA', '0426-9695175', 'zulmagalvisnieto@gmail.com', NULL, 4, 30, NULL, '2026-06-19 19:01:01.273239'),
    (16, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CENTRO DE ASUNTO PARA LA MUJER', 'ARAGUA', '0414-1443497', 'abnabel12935@gmail.com', NULL, 4, 35, NULL, '2026-06-19 19:01:01.273239'),
    (17, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CENTRO DE ASUNTO PARA LA MUJER', 'ARAGUA', '0412-1300165', 'anyelaacosta14@gmail.com', NULL, 4, 46, NULL, '2026-06-19 19:01:01.273239'),
    (18, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CENTRO DE ASUNTO PARA LA MUJER', 'ARAGUA', '4141446496', 'anabel12935@.com', NULL, 4, 42, NULL, '2026-06-19 19:01:01.273239'),
    (19, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM  HOSPITAL CENTRAL DE MARACAY', 'ARAGUA', '04129114806 / 04128979343', 'anarosahernandez188@gmail.com', NULL, 4, 30, NULL, '2026-06-19 19:01:01.273239'),
    (20, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'BARINAS', '0424-5252221', 'rosaramirezmia@gmail.com', NULL, 5, 49, NULL, '2026-06-19 19:01:01.273239'),
    (21, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'BARINAS', '0424-5237698', 'abg.alislopez@gmail.com', NULL, 5, 49, NULL, '2026-06-19 19:01:01.273239'),
    (22, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO MUNICIPAL DE LA MUJER, SANTA BARBARA', 'BARINAS', '0424-7452704', 'yedsylisdey@gmail.com', NULL, 5, 51, NULL, '2026-06-19 19:01:01.273239'),
    (23, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CASA DE ABRIGO MUNICIPAL', 'BARINAS', '0424-5405956', 'angeladiaz1121@gmail.com', NULL, 5, 53, NULL, '2026-06-19 19:01:01.273239'),
    (24, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'BARINA', '4245970755', 'nohemig172000@gmail.com', NULL, 5, 49, NULL, '2026-06-19 19:01:01.273239'),
    (25, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'BARINAS', '0426-8114772', 'defensoramarilis@gmail.com', NULL, 5, 49, NULL, '2026-06-19 19:01:01.273239'),
    (26, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SANTA ELENA DE GUAIREN SEDE DE LA GOBERNACION', 'BOLIVAR', '0416-986236', 'vimavi2009@gmail.com', NULL, 6, 68, NULL, '2026-06-19 19:01:01.273239'),
    (27, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'BOLIVAR', '0412-6957103', 'mimassuper25@gmail.com', NULL, 6, 60, NULL, '2026-06-19 19:01:01.273239'),
    (28, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAMARA MUNICIPAL', 'BOLIVAR', '0414-8522398', 'nelshyrzamora2021@gmail.com', NULL, 6, 62, NULL, '2026-06-19 19:01:01.273239'),
    (29, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'BOLIVAR', '0412-0860525', 'miriamtibi1966@gmail.com', NULL, 6, 60, NULL, '2026-06-19 19:01:01.273239'),
    (30, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'BOLIVAR', '0424-9151595', 'edeljr@gmail.com', NULL, 6, 60, NULL, '2026-06-19 19:01:01.273239'),
    (31, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'BOLIVAR', '0414-8592644', 'luisanyischacon@gmail.com', NULL, 6, 60, NULL, '2026-06-19 19:01:01.273239'),
    (32, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'ALCADIA DEL MUNICIPIO', 'BOLIVAR', '0416-6925008', 'ysmarlysdueto@gmail.com', NULL, 6, 65, NULL, '2026-06-19 19:01:01.273239'),
    (33, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'BOLIVAR', '4249508965', 'maquilarte30@gmail.com', NULL, 6, 62, NULL, '2026-06-19 19:01:01.273239'),
    (34, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'BOLIVAR', '4241298538', 'nailethmmh-16@hotmail.com', NULL, 6, 60, NULL, '2026-06-19 19:01:01.273239'),
    (35, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'BOLIVAR', '4120860525', 'miriamtibi1966@gmail.com', NULL, 6, 60, NULL, '2026-06-19 19:01:01.273239'),
    (36, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAMARA MUNICIPAL', 'BOLIVAR', '4148512367', 'marbecasellas05@gmail.com', NULL, 6, 62, NULL, '2026-06-19 19:01:01.273239'),
    (37, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIRCUITO JUDICIAL /PARROQUIA LA CANDELARIA', 'CARABOBO', '0412-9880874/ 0412-8555389', 'desidg03@gmail.com', NULL, 7, 79, NULL, '2026-06-19 19:01:01.273239'),
    (38, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIRCUITO JUDICIAL /PARROQUIA LA CANDELARIA', 'CARABOBO', '0412-9525596', 'erikacastroa27@gmail.com', NULL, 7, 79, NULL, '2026-06-19 19:01:01.273239'),
    (39, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIRCUITO JUDICIAL /PARROQUIA LA CANDELARIA', 'CARABOBO', '0412-5152798', 'castanedadiana2015@gmail.com', NULL, 7, 79, NULL, '2026-06-19 19:01:01.273239'),
    (40, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO MUNICIPAL PARA LA MUJER, MUNICIPIO PUERTO CABELLO', 'CARABOBO', '0412-6903487', 'yelitzaochoainpc@gmail.com', NULL, 7, 77, NULL, '2026-06-19 19:01:01.273239'),
    (41, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM,/CIRCUITO JUDICIAL /SEDE MINISTERIAL', 'COJEDES', '0416-2386451', 'ANNAMARGARITATRESTINIMORILLO@GMAIL.COM', NULL, 8, 90, NULL, '2026-06-19 19:01:01.273239'),
    (42, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM,/CIRCUITO JUDICIAL /SEDE MINISTERIAL', 'COJEDES', '0424-4343501', 'myohanna117@gmail.com', NULL, 8, 90, NULL, '2026-06-19 19:01:01.273239'),
    (43, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM,/CIRCUITO JUDICIAL /SEDE MINISTERIAL', 'COJEDES', '4124822750', 'enirale1318@gmail.com', NULL, 8, 90, NULL, '2026-06-19 19:01:01.273239'),
    (44, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO RGIONAL DE LA MUJER', 'DELTA AMACURO', '4160902397', 'evadonner@hotmail.com', NULL, 23, 331, NULL, '2026-06-19 19:01:01.273239'),
    (45, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO REGIONAL DE LA MUJER', 'DELTA AMACURO', '4120463089', 'cabreraluigimar@gmail.com', NULL, 23, 331, NULL, '2026-06-19 19:01:01.273239'),
    (46, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO REGIONAL DE LA MUJER', 'DELTA AMACURO', '4124193903', 'alcalarosangel@gmail.com', NULL, 23, 331, NULL, '2026-06-19 19:01:01.273239'),
    (47, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CASA  DE LA MUJER', 'DELTA AMACURO', '4141126095', 'myriamcastellanos1983@gmail.com', NULL, 23, 332, NULL, '2026-06-19 19:01:01.273239'),
    (48, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'FALCON', '0412-0722467', 'dagne125@hotmail.com  guadalupesegovia757@gmail.com', NULL, 9, 103, NULL, '2026-06-19 19:01:01.273239'),
    (49, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'FALCON', '0424-6823301', 'babaobatalada@gmail.com', NULL, 9, 103, NULL, '2026-06-19 19:01:01.273239'),
    (50, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MUNICIPAL DE LA MUJER', 'FALCON', '4246696538', 'ryuleydanavas@gmail.com', NULL, 9, 102, NULL, '2026-06-19 19:01:01.273239'),
    (51, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE DEL BANCO DE LA MUJER', 'FALCON', '4246636356', 'asesorlogiticagerencial@gmail.com', NULL, 9, 97, NULL, '2026-06-19 19:01:01.273239'),
    (52, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'GUARICO', '0412-0494483', 'raquelchavez2021@gmail.com', NULL, 10, 124, NULL, '2026-06-19 19:01:01.273239'),
    (53, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'GUARICO', '4242133109', 'yomarmalave2002@gmail.com', NULL, 10, 124, NULL, '2026-06-19 19:01:01.273239'),
    (54, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO MUNICIPAL DE LA MUJER', 'GUARICO', '4140526545', 'malvile4.57@gmail.com', NULL, 10, 119, NULL, '2026-06-19 19:01:01.273239'),
    (55, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE DE GUAICAIPURO PISO 2 EDIFICIO PDVAL', 'LA GUAIRA', '0424-2737326', 'ritam5016@gmail.com', NULL, 24, 335, NULL, '2026-06-19 19:01:01.273239'),
    (56, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE DE GUAICAIPURO PISO 2 EDIFICIO PDVAL', 'LA GUAIRA', '0424-2293684', 'nietomildred528@gmail.com', NULL, 24, 335, NULL, '2026-06-19 19:01:01.273239'),
    (57, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE DE GUAICAIPURO PISO 2 EDIFICIO PDVAL', 'LA GUAIRA', '0414-3307256', 'mariaparraperaza@gmail.com', NULL, 24, 335, NULL, '2026-06-19 19:01:01.273239'),
    (58, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE DE GUAICAIPURO PISO 2 EDIFICIO PDVAL', 'LA GUAIRA', '0424-2640534', 'Vicmaraar@gmail.com', NULL, 24, 335, NULL, '2026-06-19 19:01:01.273239'),
    (59, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'LARA', '0416-1575839', 'terquedaddemujer@gmail.com', NULL, 11, 135, NULL, '2026-06-19 19:01:01.273239'),
    (60, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'LARA', '0426-7027971', 'abogadadeinamujercoromoto@gmail.com', NULL, 11, 135, NULL, '2026-06-19 19:01:01.273239'),
    (61, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIRCUITO JUDICIAL PENAL/ PARROQUIA CATEDRAL', 'LARA', '0416-1926373', 'lilibethpalmar73@yahoo.com', NULL, 11, 135, NULL, '2026-06-19 19:01:01.273239'),
    (62, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIRCUITO JUDICIAL PENAL/ PARROQUIA CATEDRAL', 'LARA', '0426-2513493', 'saraduak@gmail.com', NULL, 11, 135, NULL, '2026-06-19 19:01:01.273239'),
    (63, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'LARA', '0426-6109694', 'yesenia427@hotmail.com', NULL, 11, 142, NULL, '2026-06-19 19:01:01.273239'),
    (64, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM HOSPITAL DEL SIQUI SIQUI', 'LARA', '0412-0135448', 'araguaneiley2012@gmail.com', NULL, 11, 140, NULL, '2026-06-19 19:01:01.273239'),
    (65, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM HOSPITAL DEL SIQUI SIQUI', 'LARA', '0416-9294475', 'escoryaneliz@gmail.com', NULL, 11, 140, NULL, '2026-06-19 19:01:01.273239'),
    (66, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'MERIDA', '0416-3781809', 'misexa60@gmail.com', NULL, 12, 150, NULL, '2026-06-19 19:01:01.273239'),
    (67, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'MERIDA', '0412-6481685', 'zulayplaza6@gmail.com', NULL, 12, 150, NULL, '2026-06-19 19:01:01.273239'),
    (68, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'MERIDA', '0412-7862759', 'mary.antonia02@gmail.com', NULL, 12, 150, NULL, '2026-06-19 19:01:01.273239'),
    (69, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'MERIDA', '0412-0135448', 'mariacordero180878@gmail.com', NULL, 12, 150, NULL, '2026-06-19 19:01:01.273239'),
    (70, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'MERIDA', '0414-1904716', 'yesicasaour@gmail.com', NULL, 12, 150, NULL, '2026-06-19 19:01:01.273239'),
    (71, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'MERIDA', '4264282017', 'edigdia40@gmail.com', NULL, 12, 150, NULL, '2026-06-19 19:01:01.273239'),
    (72, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM ARGELIA LAYA', 'MIRANDA', '0424-8004912', 'hortenciamoya4@gmail.com', NULL, 13, 167, NULL, '2026-06-19 19:01:01.273239'),
    (73, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM CHACAO Y CASA DE JUSTICIA Y PAZ, EJE METROPOLITANO', 'MIRANDA', '0412-0135448', 'alejandragocha@gmail.com', NULL, 13, 183, NULL, '2026-06-19 19:01:01.273239'),
    (74, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM ARGELIA LAYA', 'MIRANDA', '0424-8418587', 'morinnilda5@gmail.com', NULL, 13, 167, NULL, '2026-06-19 19:01:01.273239'),
    (75, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO MUNICIPAL DE LA MUJER', 'MIRANDA', '0412-9762235', 'P2505@gmail.com', NULL, 13, 166, NULL, '2026-06-19 19:01:01.273239'),
    (76, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM CACICA URQUIA ANEXO HOSPITAL VICTORINO SANTAELLA', 'MIRANDA', '0424-2241951', 'lysdejesus9@gmail.com', NULL, 13, 168, NULL, '2026-06-19 19:01:01.273239'),
    (77, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM HERMANAS MIRABAL', 'MIRANDA', '0412-5442161', 'anayaryvillapola@gmail.com', NULL, 13, 172, NULL, '2026-06-19 19:01:01.273239'),
    (78, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM ELISA JIMENEZ', 'MIRANDA', '0426-4783594', 'adn_1309@hotmail.com', NULL, 13, 173, NULL, '2026-06-19 19:01:01.273239'),
    (79, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM PLAZA ZAMORA', 'MIRANDA', '0416-7018978', 'josefinamartinezdefensoria@gmail.com', NULL, 13, 173, NULL, '2026-06-19 19:01:01.273239'),
    (80, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM CACICA APACUANA', 'MIRANDA', '0424-1004771', 'iraidaquilarquez78@gmail.com', NULL, 13, 175, NULL, '2026-06-19 19:01:01.273239'),
    (81, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIAC APACUANA,', 'MIRANDA', '4141098897', 'nardyminmujer2026@gmail.com', NULL, 13, 170, NULL, '2026-06-19 19:01:01.273239'),
    (82, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIAC APACUANA,', 'MIRANDA', '4222708365', 'elyburoz@gmail.com', NULL, 13, 170, NULL, '2026-06-19 19:01:01.273239'),
    (83, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM MATERNIDAD DE CARRIZAL', 'MIRANDA', '4166145427', 'mariaherrera@19652014', NULL, 13, 182, NULL, '2026-06-19 19:01:01.273239'),
    (84, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM CACICA APACUANA', 'MIRANDA', '4122930568', 'vanessaperez708@gmail.com', NULL, 13, 175, NULL, '2026-06-19 19:01:01.273239'),
    (85, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIAC APACUANA,', 'MIRANDA', '4123010925', 'yurisleyvargas@921gmail.com', NULL, 13, 170, NULL, '2026-06-19 19:01:01.273239'),
    (86, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MINISTERIAL', 'MONAGAS', '0426-3973285', 'abog.avila@gmail.com', NULL, 14, 193, NULL, '2026-06-19 19:01:01.273239'),
    (87, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'PALACIO DE JUSTICIA PARROQUIA BOQUERON', 'MONAGAS', '0424-9305422', 'jakelinalondra@gmail.com', NULL, 14, 193, NULL, '2026-06-19 19:01:01.273239'),
    (88, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MINISTERIAL', 'MONAGAS', '4120333434', 'naibethcenteno2@gmail.com', NULL, 14, 193, NULL, '2026-06-19 19:01:01.273239'),
    (89, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'PALACIO DE JUSTICIA PARROQUIA BOQUERON', 'MONAGAS', '0412-0888073', 'draifernendez@gmail.com', NULL, 14, 193, NULL, '2026-06-19 19:01:01.273239'),
    (90, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MINISTERIAL', 'NUEVA ESPARTA', '0424-8053128', 'merkelizck49jc@gmail.com', NULL, 15, 200, NULL, '2026-06-19 19:01:01.273239'),
    (91, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MINISTERIAL', 'NUEVA ESPARTA', '4120928233', 'teniasmn@gmail.com', NULL, 15, 201, NULL, '2026-06-19 19:01:01.273239'),
    (92, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'PORTUGUESA', '0424-5498196', 'sandramorelia011065@gmail.com', NULL, 16, 213, NULL, '2026-06-19 19:01:01.273239'),
    (93, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'PORTUGUESA', '0412-7748210', 'francyssm64@gmail.com', NULL, 16, 213, NULL, '2026-06-19 19:01:01.273239'),
    (94, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'PORTUGUESA', '0426-2515246', 'yugenisgilsanchez@gmail.com', NULL, 16, 213, NULL, '2026-06-19 19:01:01.273239'),
    (95, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SALA DE AUTOGOBIERNO / PARROQUIA  ANTIMANO', 'DISTRITO CAPITAL', '0412-1789719', 'triunfemoscomosucre@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (96, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE CENTRAL/ MATERNO HUGO CHAVEZ / PARROQUIA EL VALLE', 'DISTRITO CAPITAL', '0412-0220907', 'arelismorales366@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (97, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'MATERNO INFANTIL PASTOR OROPEZA/ PARROQUIA CARICUAO', 'DISTRITO CAPITAL', '0412-5126878', 'ortizerisan@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (98, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIRCUITO JUDICIAL / PARROQUIA CATEDRAL', 'DISTRITO CAPITAL', '0412-5408413', 'ORTIZERISAN@GMAIL.COM', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (99, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE CENTRAL/ PARROQUIA MACARAO', 'DISTRITO CAPITAL', '0426-9150361', 'garciakisquella1@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (100, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE CENTRAL', 'DISTRITO CAPITAL', 'ACTIVA POR INGRESAR EN NOMINA', 'salazarvalenti70@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (101, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE CENTRAL / PARROQUIA SAN PEDRO', 'DISTRITO CAPITAL', '0414-2416883', 'yraimahuc@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (102, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE CENTRAL', 'DISTRITO CAPITAL', '0414-7648102', 'michelliortega12@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (103, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE CENTRAL', 'DISTRITO CAPITAL', '0426-464-92-73', 'greciamelero43@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (104, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIRCUITO JUDICIAL / PARROQUIA CATEDRAL', 'DISTRITO CAPITAL', '0412-8394191', 'ustarizeneida8@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (105, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'PARROQUIA CANDELARIA/ SEDE CENTRAL', 'DISTRITO CAPITAL', '4142716835', 'velozmaarisela91@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (106, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'UAIM MATERNIDAD CONCEPCION PALACIOSPARROQUIA SAN JUAN', 'DISTRITO CAPITAL', '0426-6170648', 'nank4545@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (107, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'PARROQUIA CATEDRAL/ SALA DE AUTO GOBIERNO', 'DISTRITO CAPITAL', '4125881017', 'ysmaryrojas123@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (108, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SALA DE AUTOGOBIERNO NUEVOB CATUCHE PARROQUIA LA PASTORA', 'DISTRITO CAPITAL', '4121572248', 'Niurca.garcia2924@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (109, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CENTRO DE ATENCION INTEGRAL PARA LA MUJER CASA OBRERO, PARROQUIA SUCRE,', 'DISTRITO CAPITAL', '0426-5365427', 'sonibarbi36@gmail.com', NULL, 1, 1, NULL, '2026-06-19 19:01:01.273239'),
    (110, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MINISTERIAL', 'SUCRE', '0414-7772225', 'luciacastillo2607@gmail.com', NULL, 17, 233, NULL, '2026-06-19 19:01:01.273239'),
    (111, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE FUNDA BERMUDEZ', 'SUCRE', '0426-4861547', 'marulamartinez06@gmail.com', NULL, 17, 227, NULL, '2026-06-19 19:01:01.273239'),
    (112, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MINISTERIAL', 'SUCRE', '0424-8814139', 'niurkcarrera.2021@gmail.com', NULL, 17, 233, NULL, '2026-06-19 19:01:01.273239'),
    (113, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MINISTERIAL', 'SUCRE', '0412-8415205', NULL, NULL, 17, 233, NULL, '2026-06-19 19:01:01.273239'),
    (114, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MINISTERIAL', 'SUCRE', '0424-8112740', 'cilenedejesusm@gmail.com', NULL, 17, 233, NULL, '2026-06-19 19:01:01.273239'),
    (115, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO DE LA MUJER', 'SUCRE', '4248230309', 'cruzmalave13@gmail.com', NULL, 17, 231, NULL, '2026-06-19 19:01:01.273239'),
    (116, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'TACHIRA', '0424-7210741', 'deissycegarra.acosta@gmail.com', NULL, 18, 251, NULL, '2026-06-19 19:01:01.273239'),
    (117, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'TACHIRA', '4247761195', 'rosalissulbaran027@gmail.com', NULL, 18, 247, NULL, '2026-06-19 19:01:01.273239'),
    (118, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CAFIM', 'TACHIRA', '4247684603', 'mjrg17@gmail.com', NULL, 18, 247, NULL, '2026-06-19 19:01:01.273239'),
    (119, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MINISTERIAL', 'TRUJILLO', '0412-1739198', 'vicfrey.01@gmail.com', NULL, 19, 288, NULL, '2026-06-19 19:01:01.273239'),
    (120, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'OFICINA INSTITUTO MUNICIPAL DE LA MUJER, BOCONO', 'TRUJILLO', '0424-2185811', 'kisayab@gmail.com', NULL, 19, 275, NULL, '2026-06-19 19:01:01.273239'),
    (121, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MINISTERIAL', 'TRUJILLO', '0424-7024111', 'shangocita22octubre@gmailcom', NULL, 19, 270, NULL, '2026-06-19 19:01:01.273239'),
    (122, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'CIRCUITO JUDICIALO PENAL SEDE CENTRAL', 'YARACUY', '0426-1205061', 'monroeli030@gmail.com', NULL, 20, 292, NULL, '2026-06-19 19:01:01.273239'),
    (123, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MINISTERIAL', 'YARACUY', '42434334566', 'Moriempramirez@gmail.com', NULL, 20, 292, NULL, '2026-06-19 19:01:01.273239'),
    (124, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE MINISTERIAL', 'YARACUY', '04226201617/04120474356', 'milagroscastro0921@gmail.com', NULL, 20, 292, NULL, '2026-06-19 19:01:01.273239'),
    (125, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE INAMUJER', 'ZULIA', '0424-6056850', 'fatimamarula62@gmail.com', NULL, 21, 307, NULL, '2026-06-19 19:01:01.273239'),
    (126, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE INAMUJER', 'ZULIA', '0424-7196789', 'mireyad58@gmail.com', NULL, 21, 307, NULL, '2026-06-19 19:01:01.273239'),
    (127, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE INAMUJER', 'ZULIA', '0412-6425516', 'yusmeiramuchacho@gmail.com', NULL, 21, 320, NULL, '2026-06-19 19:01:01.273239'),
    (128, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE INAMUJER', 'ZULIA', '0412-1782195', 'judithrodriguezpe@gmail.com', NULL, 21, 307, NULL, '2026-06-19 19:01:01.273239'),
    (129, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE INAMUJER', 'ZULIA', '0416-6746702', 'mgdalenacardona27@gmail.com', NULL, 21, 307, NULL, '2026-06-19 19:01:01.273239'),
    (130, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE INAMUJER', 'ZULIA', '0424-6611368', 'mariaazapata98@gmail.com', NULL, 21, 318, NULL, '2026-06-19 19:01:01.273239'),
    (131, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE INAMUJER', 'ZULIA', '04165683032/04269006665', 'nailaatencio2@gmail.com', NULL, 21, 310, NULL, '2026-06-19 19:01:01.273239'),
    (132, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'SEDE ALCALDIA DE MACHIQUES', 'ZULIA', '04121715933/04126816674', 'coronapilar@gmail.com', NULL, 21, 310, NULL, '2026-06-19 19:01:01.273239'),
    (133, 'GERENCIA DE LA DEFENSORA NACIONAL DE LOS DERECHOS DE LA MUJER', 'INSTITUTO MUNICIPAL DE LA MUJER,', 'ZULIA', '4127855631', 'eneidagonzalez309@gmail.com', NULL, 21, 306, NULL, '2026-06-19 19:01:01.273239')
) AS source_data(id, nombre, descripcion, direccion, telefono, correo, foto, estado_id, municipio_id, horario, created_at)
ON CONFLICT (fuente, fuente_id) DO UPDATE SET
    tipo_registro = EXCLUDED.tipo_registro,
    nombre = EXCLUDED.nombre,
    descripcion = CASE
        WHEN centros.latitud IS NOT NULL AND centros.longitud IS NOT NULL THEN centros.descripcion
        ELSE EXCLUDED.descripcion
    END,
    direccion = CASE
        WHEN centros.latitud IS NOT NULL AND centros.longitud IS NOT NULL THEN centros.direccion
        ELSE EXCLUDED.direccion
    END,
    telefono = EXCLUDED.telefono,
    correo = EXCLUDED.correo,
    foto = EXCLUDED.foto,
    estado_id = EXCLUDED.estado_id,
    municipio_id = EXCLUDED.municipio_id,
    horario = EXCLUDED.horario,
    created_at = EXCLUDED.created_at;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM centros d
        JOIN municipios m ON m.id = d.municipio_id
        WHERE d.fuente = 'DIRECTORIO'
          AND d.fuente_id BETWEEN 1 AND 133
          AND d.estado_id <> m.estado_id
    ) THEN
        RAISE EXCEPTION
            'La carga de directorios contiene municipios asociados a un estado distinto.';
    END IF;
END;
$$;

-- Asegura que las siguientes inserciones automáticas continúen después del ID máximo.
SELECT setval(
    pg_get_serial_sequence('centros', 'id'),
    COALESCE((SELECT MAX(id) FROM centros), 1),
    EXISTS (SELECT 1 FROM centros)
);

-- 4. Direcciones, coordenadas y clasificacion de las sedes (86 sedes agrupables).
-- Enriquece los 133 registros del directorio con ubicaciones de sus sedes
-- fisicas y elimina los 19 centros de prueba cargados originalmente para el mapa.
-- Requiere bd_portal.sql, migracion_data.sql, parroquias.sql e migracion_data.sql.
-- Las coordenadas indicadas como referencias de ciudad se cargan como aproximadas;
-- confirmar las ubicaciones exactas antes de usarlas para navegacion presencial.
-- Hacer un respaldo de la base de datos antes de ejecutar.

CREATE TEMP TABLE centros_suministrados (
    fuente_ids integer[] NOT NULL,
    estado_id integer NOT NULL,
    municipio_id integer NOT NULL,
    organismo varchar NOT NULL,
    descripcion text NOT NULL,
    direccion varchar NOT NULL,
    latitud numeric(9, 6) NOT NULL,
    longitud numeric(9, 6) NOT NULL,
    tipo_organismo varchar NOT NULL
) ON COMMIT DROP;

INSERT INTO centros_suministrados VALUES
    (ARRAY[1], 22, 324, 'CAFIM Puerto Ayacucho', 'Centro multidisciplinario de atencion juridica, contencion psicologica, orientacion social y prevencion de la violencia de genero.', 'Av. Orinoco, Sede CAFIM Puerto Ayacucho, Municipio Atures, Puerto Ayacucho 7101, Estado Amazonas.', 5.663100, -67.623400, 'INSTITUTO_MUJER'),
    (ARRAY[2], 22, 327, 'Alcaldia de San Carlos de Rio Negro', 'Oficina municipal de enlace para la recepcion de casos, canalizacion de denuncias y apoyo institucional en la zona fronteriza.', 'Sede de la Alcaldia del Municipio Rio Negro, Calle Principal, San Carlos de Rio Negro, Estado Amazonas.', 1.916700, -67.050000, 'INSTITUTO_MUJER'),
    (ARRAY[3], 22, 329, 'Alcaldia de Manapiare', 'Instancia municipal de atencion y enlace comunitario para la proteccion de los derechos de las mujeres en comunidades indigenas y rurales del Alto Ventuari.', 'Sede de la Alcaldia del Municipio Manapiare, San Juan de Manapiare, Estado Amazonas.', 5.333300, -66.083300, 'INSTITUTO_MUJER'),
    (ARRAY[4], 2, 4, 'Sede INAMUJER Barcelona', 'Oficina regional para la recepcion de denuncias por violencia de genero, orientacion legal y articulacion con los cuerpos de seguridad del area metropolitana.', 'Casco Central de Barcelona, Sede Regional INAMUJER, Municipio Simon Bolivar, Barcelona 6001, Estado Anzoategui.', 10.138800, -64.695700, 'INAMUJER'),
    (ARRAY[5], 2, 13, 'Circuito Judicial Penal El Tigre', 'Enlace de defensoria adscrito a los tribunales penales para la proteccion de derechos y acompanamiento procesal en casos de violencia de genero.', 'Av. Francisco de Miranda, Circuito Judicial Penal, El Tigre 6030, Estado Anzoategui.', 8.885800, -64.258600, 'INSTITUTO_MUJER'),
    (ARRAY[6], 2, 14, 'CAFIM Puerto La Cruz', 'Centro de atencion integral con asesoria juridica gratuita, contencion psicologica y formacion socioproductiva para mujeres en situacion de vulnerabilidad.', 'Av. Municipal, Sede CAFIM Puerto La Cruz, Municipio Sotillo, Puerto La Cruz 6023, Estado Anzoategui.', 10.211700, -64.632200, 'INSTITUTO_MUJER'),
    (ARRAY[7], 2, 15, 'Circuito Judicial Penal Guanipa', 'Unidad de apoyo judicial y defensoria para canalizar medidas de proteccion, dar seguimiento a expedientes y ofrecer atencion juridica en el eje Guanipa-El Tigre.', 'Sector San Jose de Guanipa, Extension del Circuito Judicial Penal, Municipio Guanipa, El Tigre 6032, Estado Anzoategui.', 8.871200, -64.155400, 'INSTITUTO_MUJER'),
    (ARRAY[8], 2, 20, 'CAFIM Santa Ana', 'Punto municipal de atencion integral para prevenir la violencia de genero, orientar a familias y promover los derechos de las mujeres.', 'Casco Central de Santa Ana, Sede CAFIM Municipal, Municipio Santa Ana, Estado Anzoategui.', 9.761400, -64.338100, 'INSTITUTO_MUJER'),
    (ARRAY[9], 3, 29, 'CAFIM Biruaca', 'Centro multidisciplinario de atencion juridica, contencion psicologica, orientacion social y prevencion de la violencia de genero.', 'Casco Central de Biruaca, Sede CAFIM, Municipio Biruaca, Biruaca 5102, Estado Apure.', 7.834500, -67.548100, 'INSTITUTO_MUJER'),
    (ARRAY[10], 3, 23, 'Instituto Municipal de la Mujer Achaguas', 'Instancia municipal para la defensa de los derechos de las mujeres, recepcion de casos de violencia de genero y asesoria legal.', 'Sede de la Alcaldia / Instituto Municipal de la Mujer, Achaguas 5111, Estado Apure.', 7.747900, -68.217800, 'INSTITUTO_MUJER'),
    (ARRAY[11], 3, 25, 'Instituto Municipal de la Mujer Paez', 'Oficina de proteccion y apoyo integral a la mujer en la zona fronteriza del Alto Apure, orientada a la atencion de victimas y promocion de derechos humanos.', 'Casco Central de Guasdualito, Sede Municipal, Municipio Paez, Guasdualito 5011, Estado Apure.', 7.241800, -70.781600, 'INSTITUTO_MUJER'),
    (ARRAY[12], 3, 28, 'Instituto Municipal de la Mujer San Fernando', 'Instancia municipal para la atencion integral, recepcion de denuncias, orientacion legal y acompanamiento psicosocial en la capital del estado.', 'Av. Carabobo, Sede del Instituto Municipal de la Mujer, Municipio San Fernando, San Fernando de Apure 3001, Estado Apure.', 7.887800, -67.471700, 'INSTITUTO_MUJER'),
    (ARRAY[13], 3, 27, 'Instituto Municipal de la Mujer Romulo Gallegos', 'Oficina municipal de atencion, prevencion y resguardo de los derechos de las mujeres en la region sur-occidental.', 'Casco Central de Elorza, Sede Municipal, Municipio Romulo Gallegos, Elorza 5013, Estado Apure.', 7.418200, -69.492700, 'INSTITUTO_MUJER'),
    (ARRAY[14], 4, 30, 'CAFIM y UAIM Maracay', 'Centro integral y unidad de atencion hospitalaria que brindan asesoria juridica, defensa de derechos, contencion psicologica y atencion especializada ante la violencia de genero.', 'Sede Central CAFIM y UAIM, Maracay 2101, Estado Aragua.', 10.246900, -67.595800, 'INSTITUTO_MUJER'),
    (ARRAY[15], 4, 30, 'Centro de Asunto para la Mujer Maracay', 'Oficina de orientacion, recepcion de casos y seguimiento a denuncias de mujeres en situacion de vulnerabilidad.', 'Casco Central de Maracay, Municipio Girardot, Maracay 2101, Estado Aragua.', 10.250100, -67.599100, 'INSTITUTO_MUJER'),
    (ARRAY[16], 4, 35, 'Centro de Asunto para la Mujer Cagua', 'Instancia municipal para la defensa de los derechos de la mujer, asesoria legal gratuita y atencion psicosocial.', 'Casco Central de Cagua, Sede Municipal, Municipio Sucre, Cagua 2122, Estado Aragua.', 10.183400, -67.462300, 'INSTITUTO_MUJER'),
    (ARRAY[17], 4, 46, 'Centro de Asunto para la Mujer Santa Rita', 'Instancia comunitaria y municipal de asesoria legal, apoyo psicologico y articulacion defensiva para las mujeres de la localidad.', 'Casco Central de Santa Rita, Sede Municipal, Municipio Francisco Linares Alcantara, Santa Rita 2105, Estado Aragua.', 10.228900, -67.534200, 'INSTITUTO_MUJER'),
    (ARRAY[18], 4, 42, 'Centro de Asunto para la Mujer El Limon', 'Oficina de atencion y proteccion a la mujer, orientada a prevenir la violencia de genero y canalizar denuncias en el eje norte del estado.', 'Av. Principal de El Limon, Sede Municipal, Municipio Mario Briceno Iragorry, El Limon 2103, Estado Aragua.', 10.297100, -67.618400, 'INSTITUTO_MUJER'),
    (ARRAY[19], 4, 30, 'UAIM Hospital Central de Maracay', 'Unidad de atencion integral ubicada en el principal centro de salud del estado, con atencion medica, apoyo ginecologico, orientacion legal y resguardo ante agresiones.', 'Av. Jose Casanova Godoy, Hospital Central de Maracay, Maracay 2101, Estado Aragua.', 10.256140, -67.575220, 'INSTITUTO_MUJER'),
    (ARRAY[20, 21, 24, 25], 5, 49, 'CAFIM Barinas', 'Centro de atencion y defensoria integral para la recepcion de casos, orientacion juridica, apoyo psicosocial, seguimiento de medidas de proteccion y promocion de derechos.', 'Casco Central de Barinas, Sede CAFIM, Municipio Barinas, Barinas 5201, Estado Barinas.', 8.622600, -70.207500, 'INSTITUTO_MUJER'),
    (ARRAY[22], 5, 51, 'Instituto Municipal de la Mujer Santa Barbara', 'Instancia municipal para brindar orientacion legal, apoyo psicosocial y canalizacion de denuncias en el sur-oeste de Barinas.', 'Casco Central de Santa Barbara, Sede del Instituto Municipal de la Mujer, Municipio Ezequiel Zamora, Santa Barbara 5216, Estado Barinas.', 7.813600, -71.174400, 'INSTITUTO_MUJER'),
    (ARRAY[23], 5, 53, 'Casa de Abrigo Municipal Pedraza', 'Espacio de resguardo, acogida temporal y proteccion integral para mujeres y sus hijos en situacion de riesgo o violencia extrema.', 'Casco Central de Ciudad Bolivia, Sede de la Casa de Abrigo Municipal, Municipio Pedraza, Ciudad Bolivia 5212, Estado Barinas.', 8.342200, -70.669400, 'INSTITUTO_MUJER'),
    (ARRAY[27, 29, 30, 31, 34, 35], 6, 60, 'CAFIM Caroni Ciudad Guayana', 'Centro multidisciplinario de atencion juridica gratuita, apoyo psicosocial, orientacion y formacion socioproductiva para mujeres en Ciudad Guayana.', 'Sector Alta Vista / Puerto Ordaz o San Felix, Sede CAFIM Caroni, Ciudad Guayana 8050, Estado Bolivar.', 8.299400, -62.735600, 'INSTITUTO_MUJER'),
    (ARRAY[33], 6, 62, 'CAFIM Angostura del Orinoco', 'Espacio de atencion y formacion integral para la mujer, orientado a la defensa legal, el apoyo psicologico y la prevencion de la violencia de genero.', 'Casco Historico / Av. Germania, Sede CAFIM Ciudad Bolivar, Ciudad Bolivar 8001, Estado Bolivar.', 8.129200, -63.540900, 'INSTITUTO_MUJER'),
    (ARRAY[28, 36], 6, 62, 'Camara Municipal Angostura del Orinoco', 'Enlace institucional legislativo y municipal para impulsar la igualdad de genero, recibir casos y articular la defensa de los derechos de las mujeres.', 'Sede del Concejo Municipal / Camara Municipal, Plaza Bolivar, Ciudad Bolivar 8001, Estado Bolivar.', 8.144400, -63.547200, 'INSTITUTO_MUJER'),
    (ARRAY[32], 6, 65, 'Alcaldia del Municipio Sucre Maripa', 'Oficina municipal para canalizar la atencion, orientacion y proteccion de los derechos de la mujer en la cuenca del Caura.', 'Sede de la Alcaldia del Municipio Sucre, Calle Principal, Maripa, Estado Bolivar.', 7.434200, -65.146900, 'INSTITUTO_MUJER'),
    (ARRAY[26], 6, 68, 'Enlace regional Gran Sabana', 'Punto de enlace institucional para la atencion, orientacion legal y resguardo de los derechos de las mujeres en Santa Elena de Uairen y comunidades de la Gran Sabana.', 'Sede de la Gobernacion / Enlace Regional, Santa Elena de Uairen 8014, Estado Bolivar.', 4.602200, -61.107500, 'INSTITUTO_MUJER'),
    (ARRAY[37, 38, 39], 7, 79, 'Circuito Judicial Penal Carabobo', 'Enlace de defensoria adscrito a tribunales especializados para el acompanamiento juridico procesal, asesoria legal y seguimiento de medidas de proteccion.', 'Av. Fernando Figueredo, Circuito Judicial Penal del Estado Carabobo (Palacio de Justicia de Valencia), Parroquia La Candelaria, Valencia 2001, Estado Carabobo.', 10.175500, -67.997800, 'INSTITUTO_MUJER'),
    (ARRAY[40], 7, 77, 'Instituto Municipal para la Mujer Puerto Cabello', 'Instancia municipal de atencion integral, recepcion de casos, orientacion legal, apoyo psicosocial y prevencion de la violencia contra la mujer.', 'Casco Central / Av. Bolivar, Sede del Instituto Municipal para la Mujer, Municipio Puerto Cabello, Puerto Cabello 2050, Estado Carabobo.', 10.473100, -68.012500, 'INSTITUTO_MUJER'),
    (ARRAY[41, 42, 43], 8, 90, 'UAIM y Circuito Judicial Penal Cojedes', 'Articulacion de atencion integral a la mujer, enlace judicial y coordinacion ministerial para orientacion juridica, acompanamiento procesal, apoyo psicosocial y canalizacion de casos.', 'Casco Central / Av. Ricaurte o Sede del Circuito Judicial Penal / Sede Ministerial, San Carlos 2201, Estado Cojedes.', 9.661200, -68.582700, 'INSTITUTO_MUJER'),
    (ARRAY[44, 45, 46], 23, 331, 'Instituto Regional de la Mujer Tucupita', 'Instancia regional que coordina politicas de igualdad y proteccion, ofrece orientacion juridica, apoyo psicosocial, recibe casos y articula instituciones.', 'Casco Central de Tucupita, Sede del Instituto Regional de la Mujer, Municipio Tucupita, Tucupita 6401, Estado Delta Amacuro.', 9.062200, -62.051100, 'INSTITUTO_MUJER'),
    (ARRAY[47], 23, 332, 'Casa de la Mujer Pedernales', 'Espacio de atencion, orientacion social, apoyo legal y prevencion de la violencia de genero para las mujeres del municipio y comunidades del Bajo Delta.', 'Casco Central de Pedernales, Sede de la Casa de la Mujer, Municipio Pedernales, Pedernales 6404, Estado Delta Amacuro.', 9.974200, -62.248100, 'INSTITUTO_MUJER'),
    (ARRAY[48, 49], 9, 103, 'CAFIM Coro', 'Centro multidisciplinario de atencion integral con orientacion juridica gratuita, contencion psicologica, apoyo social y prevencion de la violencia de genero.', 'Casco Central / Av. Manaure o Sector Centro, Sede CAFIM Coro, Santa Ana de Coro 4101, Estado Falcon.', 11.404500, -69.673400, 'INSTITUTO_MUJER'),
    (ARRAY[50], 9, 102, 'Sede Municipal de la Mujer Mauroa', 'Oficina municipal para la recepcion de casos, acompanamiento legal y social y promocion de la igualdad de genero en el occidente falconiano.', 'Casco Central de Mene de Mauroa, Sede Municipal de la Mujer, Municipio Mauroa, Mene de Mauroa 4152, Estado Falcon.', 10.674200, -71.028900, 'INSTITUTO_MUJER'),
    (ARRAY[51], 9, 97, 'Banco de la Mujer Punto Fijo', 'Punto de enlace para el empoderamiento socioeconomico, financiamiento socioproductivo y acompanamiento a mujeres emprendedoras y usuarias del sistema de proteccion.', 'Sector Centro / Av. Jacinto Lara o Casco Central de Punto Fijo, Sede / Enlace Banco de Desarrollo de la Mujer (BanMujer), Municipio Carirubana, Punto Fijo 4102, Estado Falcon.', 11.693900, -70.194700, 'INSTITUTO_MUJER'),
    (ARRAY[52, 53], 10, 124, 'CAFIM San Juan de los Morros', 'Centro multidisciplinario de atencion integral con orientacion juridica gratuita, contencion psicologica, apoyo social y prevencion de la violencia basada en genero.', 'Casco Central / Av. Bolivar o Sector Centro, Sede CAFIM San Juan de los Morros, Municipio Juan German Roscio, San Juan de los Morros 2301, Estado Guarico.', 9.911500, -67.353800, 'INSTITUTO_MUJER'),
    (ARRAY[54], 10, 119, 'Instituto Municipal de la Mujer Valle de la Pascua', 'Instancia municipal para la recepcion de casos, acompanamiento legal, orientacion social y promocion de la igualdad de genero en el oriente guariqueno.', 'Casco Central de Valle de la Pascua, Sede del Instituto Municipal de la Mujer, Municipio Leonardo Infante, Valle de la Pascua 2350, Estado Guarico.', 9.215600, -66.007200, 'INSTITUTO_MUJER'),
    (ARRAY[55, 56, 57, 58], 24, 335, 'Sede de Guaicaipuro La Guaira', 'Oficina de atencion adscrita a la Defensora Nacional de los Derechos de la Mujer para recepcion de casos, orientacion juridica, apoyo psicosocial y seguimiento de medidas de proteccion.', 'Sede de Guaicaipuro, Piso 2, Edificio PDVAL, Municipio Vargas, Estado La Guaira.', 10.599000, -66.934600, 'INSTITUTO_MUJER'),
    (ARRAY[59, 60], 11, 135, 'CAFIM Barquisimeto', 'Centro multidisciplinario de atencion integral con orientacion juridica gratuita, contencion psicologica, apoyo social y prevencion de la violencia basada en genero.', 'Casco Central / Av. Venezuela o Sector Coromoto, Sede CAFIM Iribarren, Barquisimeto 3001, Estado Lara.', 10.067800, -69.347400, 'INSTITUTO_MUJER'),
    (ARRAY[61, 62], 11, 135, 'Circuito Judicial Penal Lara', 'Enlace de defensoria para acompanamiento juridico procesal, asesoria legal gratuita y seguimiento de medidas de proteccion en Barquisimeto.', 'Carrera 15 con Calle 25, Circuito Judicial Penal del Estado Lara, Parroquia Catedral, Barquisimeto 3001, Estado Lara.', 10.064200, -69.322800, 'INSTITUTO_MUJER'),
    (ARRAY[64, 65], 11, 140, 'UAIM Hospital de Siquisique', 'Unidad de atencion integral ubicada en el centro hospitalario, con orientacion medica, apoyo psicosocial, defensa de derechos y canalizacion de casos de violencia de genero.', 'Hospital de Siquisique, Municipio Urdaneta, Siquisique 3051, Estado Lara.', 10.578900, -69.723600, 'INSTITUTO_MUJER'),
    (ARRAY[63], 11, 142, 'CAFIM Sarare', 'Centro de atencion y formacion integral para la mujer orientado a la atencion de victimas, asesoria juridica, apoyo psicologico y prevencion de la violencia de genero.', 'Casco Central de Sarare, Sede CAFIM, Municipio Simon Planas, Sarare 3022, Estado Lara.', 9.796100, -69.183900, 'INSTITUTO_MUJER'),
    (ARRAY[66, 67, 68, 69, 70, 71], 12, 150, 'CAFIM Merida', 'Centro multidisciplinario de atencion integral con orientacion juridica gratuita, contencion psicologica, apoyo social, seguimiento de medidas de proteccion y prevencion de la violencia de genero.', 'Casco Central / Av. 2 Lora o Sector Centro, Sede CAFIM Merida, Municipio Libertador, Merida 5101, Estado Merida.', 8.589600, -71.156100, 'INSTITUTO_MUJER'),
    (ARRAY[75], 13, 166, 'Instituto Municipal de la Mujer Caucagua', 'Instancia municipal para recepcion de casos, orientacion juridica, apoyo psicosocial y prevencion de la violencia de genero en Barlovento.', 'Casco Central de Caucagua, Sede del Instituto Municipal de la Mujer, Municipio Acevedo, Caucagua 1246, Estado Miranda.', 10.281900, -66.374200, 'INSTITUTO_MUJER'),
    (ARRAY[72, 74], 13, 167, 'CAFIM Argelia Laya Higuerote', 'Centro multidisciplinario de atencion y formacion integral para brindar asesoria juridica gratuita, contencion psicologica, apoyo social y formacion socioproductiva.', 'Casco Central / Av. Bolivar o Sector Centro de Higuerote, Sede CAFIM Argelia Laya, Municipio Brion, Higuerote 1224, Estado Miranda.', 10.487800, -66.101400, 'INSTITUTO_MUJER'),
    (ARRAY[76], 13, 168, 'UAIM Cacica Urquia Los Teques', 'Unidad de atencion integral en el principal centro hospitalario de los Altos Mirandinos, con atencion medica, orientacion legal, apoyo psicosocial y resguardo.', 'Av. Bicentenario, Hospital General Dr. Victorino Santaella Ruiz, Los Teques 1201, Estado Miranda.', 10.343530, -67.037860, 'INSTITUTO_MUJER'),
    (ARRAY[81, 82, 85], 13, 170, 'CIAC Apacuana Ocumare del Tuy', 'Centro integral de atencion y acompanamiento para la defensa de derechos, orientacion juridica, apoyo psicologico y canalizacion de denuncias.', 'Casco Central de Ocumare del Tuy, Sede CIAC Apacuana, Municipio Tomas Lander, Ocumare del Tuy 1209, Estado Miranda.', 10.118900, -66.770300, 'INSTITUTO_MUJER'),
    (ARRAY[77], 13, 172, 'UAIM Hermanas Mirabal Santa Lucia', 'Unidad de atencion integral dedicada a la orientacion juridica, contencion psicosocial, defensa de derechos y prevencion de violencia contra la mujer.', 'Casco Central de Santa Lucia del Tuy, Sede UAIM Hermanas Mirabal, Municipio Paz Castillo, Santa Lucia 1230, Estado Miranda.', 10.214700, -66.662500, 'INSTITUTO_MUJER'),
    (ARRAY[78], 13, 173, 'UAIM Elisa Jimenez Guarenas', 'Unidad de atencion integral con asesoria legal, orientacion psicologica, apoyo social y articulacion con redes de justicia y salud.', 'Casco Central / Av. Intercomunal Guarenas-Guatire, Sede UAIM Elisa Jimenez, Municipio Plaza, Guarenas 1220, Estado Miranda.', 10.469200, -66.607800, 'INSTITUTO_MUJER'),
    (ARRAY[79], 13, 173, 'UAIM Plaza Zamora Guarenas', 'Unidad de atencion y defensoria para recepcion de casos, acompanamiento juridico y promocion de la igualdad de genero.', 'Zona Plaza Zamora / Centro de Guarenas, Municipio Plaza, Guarenas 1220, Estado Miranda.', 10.468500, -66.609100, 'INSTITUTO_MUJER'),
    (ARRAY[80, 84], 13, 175, 'UAIM Cacica Apacuana Cua', 'Unidad de atencion integral para orientacion juridica gratuita, contencion psicosocial, defensa de derechos y prevencion de violencia de genero.', 'Casco Central de Cua, Sede UAIM Cacica Apacuana, Municipio Urdaneta, Cua 1211, Estado Miranda.', 10.161400, -66.886100, 'INSTITUTO_MUJER'),
    (ARRAY[83], 13, 182, 'UAIM Maternidad de Carrizal', 'Unidad de atencion integral en el ambito materno-asistencial para la proteccion, orientacion legal y acompanamiento de mujeres gestantes y usuarias vulnerables.', 'Sector Montana Alta / Av. Principal, Maternidad de Carrizal, Municipio Carrizal, Carrizal 1203, Estado Miranda.', 10.348900, -66.985300, 'INSTITUTO_MUJER'),
    (ARRAY[73], 13, 183, 'CAFIM Chacao y Casa de Justicia y Paz', 'Centro de atencion y formacion integral articulado con la Casa de Justicia y Paz, con orientacion juridica, resolucion pacifica de conflictos, apoyo psicologico y defensa de derechos.', 'Municipio Chacao, Eje Metropolitano de Caracas, Estado Miranda.', 10.496800, -66.853600, 'INSTITUTO_MUJER'),
    (ARRAY[86, 88], 14, 193, 'Sede Ministerial Maturin', 'Oficina ministerial regional para coordinar politicas de igualdad y proteccion, orientar juridicamente, recibir denuncias y articular instituciones.', 'Casco Central / Av. Bicentenario o Sector Centro, Sede Ministerial de Atencion a la Mujer, Municipio Maturin, Maturin 6201, Estado Monagas.', 9.745690, -63.183230, 'MINISTERIO'),
    (ARRAY[87, 89], 14, 193, 'Palacio de Justicia Maturin', 'Enlace de defensoria para acompanamiento juridico procesal, asesoria legal y seguimiento de medidas de proteccion en causas de violencia contra la mujer.', 'Av. Raul Leoni, Palacio de Justicia del Estado Monagas, Parroquia Boqueron, Municipio Maturin, Maturin 6201, Estado Monagas.', 9.736800, -63.164200, 'INSTITUTO_MUJER'),
    (ARRAY[90], 15, 200, 'Sede Ministerial La Asuncion', 'Oficina regional para coordinar politicas de igualdad y proteccion, brindar orientacion juridica, recibir denuncias y articular instituciones.', 'Casco Historico de La Asuncion, Sede Ministerial de Atencion a la Mujer, Municipio Arismendi, La Asuncion 6311, Estado Nueva Esparta.', 11.033300, -63.862800, 'MINISTERIO'),
    (ARRAY[91], 15, 201, 'Sede Ministerial San Juan Bautista', 'Punto de atencion y coordinacion para la defensa de derechos, asesoria legal, apoyo psicologico y canalizacion de casos de violencia de genero.', 'Casco Central de San Juan Bautista, Sede Ministerial de Atencion a la Mujer, Municipio Diaz, San Juan Bautista 6315, Estado Nueva Esparta.', 11.008900, -63.937800, 'MINISTERIO'),
    (ARRAY[92, 93, 94], 16, 213, 'CAFIM Guanare', 'Centro multidisciplinario de atencion integral con orientacion juridica gratuita, contencion psicologica, apoyo social, seguimiento de medidas de proteccion y prevencion de la violencia de genero.', 'Casco Central / Av. Unda o Sector Centro de Guanare, Sede CAFIM Guanare, Municipio Guanare, Guanare 3350, Estado Portuguesa.', 9.041800, -69.742100, 'INSTITUTO_MUJER'),
    (ARRAY[100, 102, 103], 1, 1, 'Sede Central de la Defensoria Nacional', 'Sede central de coordinacion nacional y metropolitana para recepcion de casos, orientacion juridica, apoyo psicosocial, defensa de derechos y articulacion institucional.', 'Sede Central Ministerial / Defensora Nacional de los Derechos de la Mujer, Caracas 1010, Distrito Capital.', 10.506100, -66.914600, 'INSTITUTO_MUJER'),
    (ARRAY[105], 1, 1, 'Sede Central Parroquia Candelaria', 'Punto de atencion y enlace operativo para orientacion legal, acompanamiento a usuarias, seguimiento de denuncias y defensa de derechos.', 'Parroquia Candelaria / Sede Central, Caracas 1010, Distrito Capital.', 10.503800, -66.906900, 'INSTITUTO_MUJER'),
    (ARRAY[101], 1, 1, 'Sede Central Parroquia San Pedro', 'Enlace y oficina de atencion integral enfocada en orientacion juridica, apoyo psicologico y resguardo de los derechos de la mujer.', 'Parroquia San Pedro / Sede Central, Caracas 1050, Distrito Capital.', 10.489200, -66.898600, 'INSTITUTO_MUJER'),
    (ARRAY[99], 1, 1, 'Sede Central Parroquia Macarao', 'Punto de atencion y defensoria para brindar orientacion legal, contencion social y canalizacion de casos de violencia de genero.', 'Parroquia Macarao / Sede Central, Caracas 1102, Distrito Capital.', 10.436900, -67.039400, 'INSTITUTO_MUJER'),
    (ARRAY[96], 1, 1, 'Sede Central Materno Hugo Chavez', 'Unidad de enlace articulada con el centro materno-infantil para acompanamiento asistencial, orientacion legal y proteccion de mujeres gestantes y madres vulnerables.', 'Hospital Materno Infantil Hugo Chavez Frias, Parroquia El Valle, Caracas 1090, Distrito Capital.', 10.461400, -66.906100, 'INSTITUTO_MUJER'),
    (ARRAY[97], 1, 1, 'Materno Infantil Pastor Oropeza', 'Punto de atencion y proteccion en el ambito materno-infantil para atencion integral, orientacion juridica y contencion.', 'Hospital Materno Infantil Pastor Oropeza, Parroquia Caricuao, Caracas 1100, Distrito Capital.', 10.433900, -66.976400, 'INSTITUTO_MUJER'),
    (ARRAY[106], 1, 1, 'UAIM Maternidad Concepcion Palacios', 'Unidad de atencion integral con atencion gineco-obstetrica, orientacion legal gratuita, apoyo psicosocial y resguardo a mujeres en situacion de violencia o riesgo.', 'Av. San Martin, Maternidad Concepcion Palacios, Parroquia San Juan, Caracas 1010, Distrito Capital.', 10.494400, -66.929700, 'INSTITUTO_MUJER'),
    (ARRAY[98, 104], 1, 1, 'Circuito Judicial Penal Caracas', 'Enlace de defensoria adscrito a tribunales especializados para acompanamiento juridico procesal, asesoria legal y seguimiento de medidas de proteccion.', 'Esquina de Pajaritos / Av. Universidad, Circuito Judicial Penal del Area Metropolitana de Caracas, Parroquia Catedral, Caracas 1010, Distrito Capital.', 10.504200, -66.915800, 'INSTITUTO_MUJER'),
    (ARRAY[107], 1, 1, 'Sala de Autogobierno Parroquia Catedral', 'Espacio de articulacion comunal y territorial para la prevencion de la violencia basada en genero, orientacion comunitaria y canalizacion de casos.', 'Parroquia Catedral / Sala de Autogobierno, Casco Central de Caracas 1010, Distrito Capital.', 10.504700, -66.914200, 'INSTITUTO_MUJER'),
    (ARRAY[95], 1, 1, 'Sala de Autogobierno Antimano', 'Instancia territorial para la defensa de los derechos de las mujeres, recepcion de casos y coordinacion comunitaria.', 'Parroquia Antimano / Sala de Autogobierno, Caracas 1101, Distrito Capital.', 10.464200, -66.985800, 'INSTITUTO_MUJER'),
    (ARRAY[108], 1, 1, 'Sala de Autogobierno Nuevo Catuche', 'Punto de enlace comunitario y proteccion a la mujer enfocado en orientacion, apoyo social y prevencion de violencias en el ambito familiar y comunal.', 'Sector Nuevo Catuche, Parroquia La Pastora, Caracas 1010, Distrito Capital.', 10.517200, -66.912800, 'INSTITUTO_MUJER'),
    (ARRAY[109], 1, 1, 'Centro de Atencion Integral Casa Obrero', 'Centro integral de atencion y formacion para ofrecer asesoria juridica gratuita, contencion psicologica, orientacion social y prevencion de violencia contra la mujer.', 'Parroquia Sucre (Catia), Centro de Atencion Integral para la Mujer Casa Obrero, Caracas 1030, Distrito Capital.', 10.513600, -66.942500, 'INSTITUTO_MUJER'),
    (ARRAY[110, 112, 113, 114], 17, 233, 'Sede Ministerial Cumana', 'Oficina regional para coordinar politicas de igualdad y proteccion, brindar orientacion juridica, recibir denuncias y articular instituciones.', 'Casco Central / Av. Bermudez o Sector Centro, Sede Ministerial de Atencion a la Mujer, Municipio Sucre, Cumana 6101, Estado Sucre.', 10.453900, -64.182500, 'MINISTERIO'),
    (ARRAY[111], 17, 227, 'Sede Funda Bermudez Carupano', 'Punto de enlace y atencion para la defensa de los derechos de la mujer, orientacion social, apoyo legal y prevencion de la violencia de genero en el eje de Paria.', 'Casco Central de Carupano, Sede Funda Bermudez, Municipio Bermudez, Carupano 6150, Estado Sucre.', 10.667800, -63.248100, 'INSTITUTO_MUJER'),
    (ARRAY[115], 17, 231, 'Instituto de la Mujer Cariaco', 'Instancia municipal para atencion integral, recepcion de casos, orientacion juridica, acompanamiento psicosocial y promocion de derechos.', 'Casco Central de Cariaco, Sede del Instituto de la Mujer, Municipio Ribero, Cariaco 6152, Estado Sucre.', 10.493600, -63.550800, 'INSTITUTO_MUJER'),
    (ARRAY[117, 118], 18, 247, 'CAFIM San Cristobal', 'Centro multidisciplinario de atencion integral con orientacion juridica gratuita, contencion psicologica, apoyo social y prevencion de la violencia basada en genero.', 'Casco Central / Av. 19 de Abril o Sector Barrio Obrero, Sede CAFIM San Cristobal, Municipio San Cristobal, San Cristobal 5001, Estado Tachira.', 7.766900, -72.225800, 'INSTITUTO_MUJER'),
    (ARRAY[116], 18, 251, 'CAFIM Municipio 251 Tachira', 'Centro de atencion y formacion integral para la recepcion de casos, asesoria legal, apoyo psicosocial y defensa de derechos en su jurisdiccion municipal.', 'Sede CAFIM, Municipio ID 251, Estado Tachira. Coordenadas referenciales de San Cristobal; confirmar municipio y ubicacion exacta.', 7.766900, -72.225800, 'INSTITUTO_MUJER'),
    (ARRAY[120], 19, 275, 'Instituto Municipal de la Mujer Bocono', 'Instancia municipal para recepcion de casos, orientacion juridica, apoyo psicosocial y prevencion de la violencia de genero.', 'Casco Central de Bocono, Oficina del Instituto Municipal de la Mujer, Municipio Bocono, Bocono 3102, Estado Trujillo.', 9.248900, -70.254700, 'INSTITUTO_MUJER'),
    (ARRAY[121], 19, 270, 'Sede Ministerial Municipio 270 Trujillo', 'Enlace ministerial para orientacion juridica, contencion psicosocial, recepcion de denuncias y canalizacion de casos en su jurisdiccion.', 'Sede Ministerial de Atencion a la Mujer, Municipio ID 270, Estado Trujillo. Coordenadas referenciales de Trujillo capital; confirmar municipio y ubicacion exacta.', 10.158100, -70.436700, 'MINISTERIO'),
    (ARRAY[119], 19, 288, 'Sede Ministerial Municipio 288 Trujillo', 'Enlace ministerial para defensa de derechos, acompanamiento legal, apoyo social y articulacion con redes de proteccion en su jurisdiccion.', 'Sede Ministerial de Atencion a la Mujer, Municipio ID 288, Estado Trujillo. Coordenadas referenciales de Trujillo capital; confirmar municipio y ubicacion exacta.', 10.158100, -70.436700, 'MINISTERIO'),
    (ARRAY[122], 20, 292, 'Circuito Judicial Penal Yaracuy', 'Enlace de defensoria para acompanamiento juridico procesal, asesoria legal gratuita y seguimiento de medidas de proteccion.', 'Av. Cartagena / Sector Centro, Circuito Judicial Penal del Estado Yaracuy (Sede Central), Municipio San Felipe, San Felipe 3201, Estado Yaracuy.', 10.339900, -68.742500, 'INSTITUTO_MUJER'),
    (ARRAY[123, 124], 20, 292, 'Sede Ministerial San Felipe', 'Oficina regional para coordinar politicas de igualdad y proteccion, brindar orientacion juridica y articular instituciones.', 'Casco Central / Av. Yaracuy o Sector Centro, Sede Ministerial de Atencion a la Mujer, Municipio San Felipe, San Felipe 3201, Estado Yaracuy.', 10.337600, -68.744100, 'MINISTERIO'),
    (ARRAY[125, 126, 128, 129], 21, 307, 'Sede INAMUJER Municipio 307 Zulia', 'Sede regional del Instituto Nacional de la Mujer para coordinacion de politicas de igualdad y proteccion, orientacion juridica, recepcion de casos y seguimiento de medidas.', 'Sede Regional INAMUJER, Municipio ID 307, Estado Zulia. Coordenadas referenciales del area metropolitana de Maracaibo; confirmar municipio y ubicacion exacta.', 10.642700, -71.612500, 'INAMUJER'),
    (ARRAY[131], 21, 310, 'Sede INAMUJER Machiques', 'Oficina de enlace para atencion integral, orientacion legal, apoyo psicosocial y defensa de los derechos de las mujeres en Machiques.', 'Casco Central de Machiques, Sede INAMUJER, Municipio Machiques de Perija, Machiques 4021, Estado Zulia.', 10.061700, -72.551400, 'INAMUJER'),
    (ARRAY[132], 21, 310, 'Alcaldia de Machiques', 'Punto de atencion y articulacion interinstitucional para recepcion de casos, acompanamiento legal y social y promocion de la igualdad de genero.', 'Sede de la Alcaldia del Municipio Machiques de Perija, Casco Central de Machiques 4021, Estado Zulia.', 10.062500, -72.552200, 'INSTITUTO_MUJER'),
    (ARRAY[130], 21, 318, 'Sede INAMUJER Municipio 318 Zulia', 'Enlace territorial del Instituto Nacional de la Mujer para orientacion juridica, apoyo psicosocial, defensa de derechos y canalizacion de casos.', 'Sede INAMUJER, Municipio ID 318, Estado Zulia. Coordenadas referenciales del area metropolitana de Maracaibo; confirmar municipio y ubicacion exacta.', 10.642700, -71.612500, 'INAMUJER'),
    (ARRAY[127], 21, 320, 'Sede INAMUJER Municipio 320 Zulia', 'Oficina de atencion y defensoria para recepcion de denuncias, asesoria legal gratuita, apoyo social y prevencion de violencia de genero.', 'Sede INAMUJER, Municipio ID 320, Estado Zulia. Coordenadas referenciales del area metropolitana de Maracaibo; confirmar municipio y ubicacion exacta.', 10.642700, -71.612500, 'INAMUJER'),
    (ARRAY[133], 21, 306, 'Instituto Municipal de la Mujer Municipio 306 Zulia', 'Instancia municipal para ejecutar politicas locales de proteccion, orientacion legal, apoyo psicosocial y promocion de los derechos de las mujeres.', 'Sede del Instituto Municipal de la Mujer, Municipio ID 306, Estado Zulia. Coordenadas referenciales del area metropolitana de Maracaibo; confirmar municipio y ubicacion exacta.', 10.642700, -71.612500, 'INSTITUTO_MUJER');

CREATE TEMP TABLE tipos_centros_suministrados (
    tipo_organismo varchar NOT NULL,
    fuente_ids integer[] NOT NULL
) ON COMMIT DROP;

INSERT INTO tipos_centros_suministrados (tipo_organismo, fuente_ids)
VALUES
    ('INAMUJER', ARRAY[4, 125, 126, 128, 129, 130, 131, 127]),
    ('MINISTERIO', ARRAY[86, 88, 90, 91, 110, 112, 113, 114, 119, 121, 123, 124]),
    ('CAFIM', ARRAY[1, 6, 8, 9, 20, 21, 24, 25, 27, 29, 30, 31, 33, 34, 35, 48, 49, 52, 53, 59, 60, 63, 66, 67, 68, 69, 70, 71, 72, 73, 74, 92, 93, 94, 116, 117, 118]),
    ('CAFIM_UAIM', ARRAY[14]),
    ('UAIM', ARRAY[19, 41, 42, 43, 64, 65, 76, 77, 78, 79, 80, 83, 84]),
    ('CIAC', ARRAY[81, 82, 85, 109]),
    ('INSTITUTO_MUJER', ARRAY[10, 11, 12, 13, 22, 40, 44, 45, 46, 54, 75, 115, 120, 133]),
    ('CENTRO_MUNICIPAL_MUJER', ARRAY[15, 16, 17, 18, 50]),
    ('JUSTICIA_DEFENSORIA', ARRAY[5, 7, 37, 38, 39, 55, 56, 57, 58, 61, 62, 87, 89, 98, 99, 100, 101, 102, 103, 104, 105, 122]),
    ('GOBIERNO_LOCAL', ARRAY[2, 3, 28, 32, 36, 132]),
    ('GOBIERNO_REGIONAL', ARRAY[26]),
    ('CASA_MUJER', ARRAY[23, 47]),
    ('SALUD_MATERNO', ARRAY[96, 97, 106]),
    ('BANMUJER', ARRAY[51]),
    ('AUTOGOBIERNO_COMUNAL', ARRAY[95, 107, 108]),
    ('FUNDACION_ENLACE', ARRAY[111]);

-- La categoria inicial de la carga se sustituye para todas las sedes con la
-- clasificacion validada por fuente_ids antes de actualizar centros.
UPDATE centros_suministrados s
SET tipo_organismo = tipos.tipo_organismo
FROM tipos_centros_suministrados tipos
WHERE s.fuente_ids && tipos.fuente_ids;

DO $$
DECLARE
    total_clasificados integer;
BEGIN
    SELECT count(*) INTO total_clasificados
    FROM centros_suministrados s
    WHERE EXISTS (
        SELECT 1
        FROM tipos_centros_suministrados tipos
        WHERE s.fuente_ids && tipos.fuente_ids
    );

    IF total_clasificados <> 86 OR EXISTS (
        SELECT 1
        FROM centros_suministrados s
        WHERE (
            SELECT count(*)
            FROM tipos_centros_suministrados tipos
            WHERE s.fuente_ids && tipos.fuente_ids
        ) <> 1
    ) THEN
        RAISE EXCEPTION 'Se clasificaron % de 86 sedes o hay fuente_ids ambiguos. Revise el mapa de tipos.', total_clasificados;
    END IF;
END;
$$;

CREATE TEMP TABLE directorios_suministrados AS
SELECT
    fuente_id,
    estado_id,
    municipio_id,
    organismo,
    descripcion,
    direccion,
    latitud,
    longitud,
    tipo_organismo
FROM centros_suministrados s
CROSS JOIN LATERAL unnest(s.fuente_ids) AS ids(fuente_id);

DO $$
DECLARE
    total_suministrados integer;
    total_directorios integer;
    total_actualizados integer;
    total_prueba integer;
BEGIN
    SELECT count(*) INTO total_suministrados FROM directorios_suministrados;
    IF total_suministrados <> 133
       OR (SELECT count(DISTINCT fuente_id) FROM directorios_suministrados) <> 133
       OR (SELECT min(fuente_id) FROM directorios_suministrados) <> 1
       OR (SELECT max(fuente_id) FROM directorios_suministrados) <> 133 THEN
        RAISE EXCEPTION 'La carga debe incluir una sola ubicacion para cada fuente_id del directorio entre 1 y 133.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM directorios_suministrados s
        LEFT JOIN municipios m ON m.id = s.municipio_id
        LEFT JOIN estados e ON e.id = s.estado_id
        WHERE m.id IS NULL OR e.id IS NULL OR m.estado_id <> s.estado_id
    ) THEN
        RAISE EXCEPTION 'Hay municipio_id o estado_id inexistentes o incompatibles en los datos suministrados.';
    END IF;

    SELECT count(*) INTO total_directorios
    FROM centros c
    JOIN directorios_suministrados s ON s.fuente_id = c.fuente_id
    WHERE c.fuente = 'DIRECTORIO'
      AND c.tipo_registro = 'DIRECTORIO';

    IF total_directorios <> 133 THEN
        RAISE EXCEPTION 'Se esperaban los 133 directorios fuente. Ejecute migracion_data.sql y verifique antes de continuar.';
    END IF;

    CREATE TEMP TABLE centros_prueba_esperados (
        fuente_id integer PRIMARY KEY,
        nombre varchar NOT NULL
    ) ON COMMIT DROP;

    INSERT INTO centros_prueba_esperados VALUES
        (1, 'Instituto Nacional de la Mujer'),
        (2, 'MinPPmujer'),
        (3, 'Instituto de la Mujer'),
        (4, 'Instituto de la Mujer Municipio Sucre'),
        (5, 'Centro de Atencion Integral Venezuela Mujer-Inamujer Zulia'),
        (6, 'INAMUJER'),
        (7, 'Centro de Atencion y Formacion Integral para la Mujer'),
        (8, 'IREMUJER'),
        (9, 'IMA (Instituto de la Mujer en Aragua)'),
        (10, 'Instituto Autonomo de la Mujer Mama Rosa'),
        (11, 'INTAMUJER'),
        (12, 'IREMUJER'),
        (13, 'Instituto Regional de la Mujer Barinas'),
        (14, 'Instituto Merideño de La Mujer y Familia'),
        (15, 'Instituto Municipal de la Mujer (Immujer) Paez'),
        (16, 'Instituto Estadal de la Mujer y Familia'),
        (17, 'Instituto Nacional de la Mujer'),
        (18, 'Instituto Municipal de la Mujer Guaaribe'),
        (19, 'MINMUJER');

    SELECT count(*) INTO total_prueba
    FROM centros c
    WHERE c.tipo_registro = 'MAPA'
      AND c.fuente = 'CENTRO_ATENCION'
      AND c.fuente_id BETWEEN 1 AND 19;

    IF total_prueba NOT IN (0, 19) THEN
        RAISE EXCEPTION 'Se encontraron % de los 19 centros de prueba. La limpieza se cancela para evitar borrar un conjunto parcial.', total_prueba;
    END IF;

    IF total_prueba = 19 AND EXISTS (
        SELECT 1
        FROM centros c
        JOIN centros_prueba_esperados p ON p.fuente_id = c.fuente_id
        WHERE c.tipo_registro = 'MAPA'
          AND c.fuente = 'CENTRO_ATENCION'
          AND c.nombre <> p.nombre
    ) THEN
        RAISE EXCEPTION 'Los registros MAPA 1-19 no coinciden con los nombres de prueba conocidos. Revise manualmente antes de limpiar.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM centros c
        JOIN servicios_centro x ON x.centro_id = c.id
        WHERE c.tipo_registro = 'MAPA' AND c.fuente = 'CENTRO_ATENCION' AND c.fuente_id BETWEEN 1 AND 19
        UNION ALL
        SELECT 1
        FROM centros c
        JOIN responsables_centro x ON x.centro_id = c.id
        WHERE c.tipo_registro = 'MAPA' AND c.fuente = 'CENTRO_ATENCION' AND c.fuente_id BETWEEN 1 AND 19
        UNION ALL
        SELECT 1
        FROM centros c
        JOIN redes_centro x ON x.centro_id = c.id
        WHERE c.tipo_registro = 'MAPA' AND c.fuente = 'CENTRO_ATENCION' AND c.fuente_id BETWEEN 1 AND 19
        UNION ALL
        SELECT 1
        FROM centros c
        JOIN requisitos_centro x ON x.centro_id = c.id
        WHERE c.tipo_registro = 'MAPA' AND c.fuente = 'CENTRO_ATENCION' AND c.fuente_id BETWEEN 1 AND 19
    ) THEN
        RAISE EXCEPTION 'Los centros de prueba tienen datos relacionados. Revise esos datos antes de eliminarlos.';
    END IF;

    UPDATE centros c
    SET organismo = s.organismo,
        tipo_organismo = s.tipo_organismo,
        descripcion = s.descripcion,
        direccion = s.direccion,
        estado_id = s.estado_id,
        municipio_id = s.municipio_id,
        latitud = s.latitud,
        longitud = s.longitud
    FROM directorios_suministrados s
    WHERE c.fuente = 'DIRECTORIO'
      AND c.tipo_registro = 'DIRECTORIO'
      AND c.fuente_id = s.fuente_id;

    GET DIAGNOSTICS total_actualizados = ROW_COUNT;
    IF total_actualizados <> 133 THEN
        RAISE EXCEPTION 'Se actualizaron % directorios; se esperaban 133. Se revierte la transaccion.', total_actualizados;
    END IF;

    DELETE FROM centros
    WHERE tipo_registro = 'MAPA'
      AND fuente = 'CENTRO_ATENCION'
      AND fuente_id BETWEEN 1 AND 19;

    IF EXISTS (
        SELECT 1
        FROM centros
        WHERE tipo_registro = 'MAPA'
          AND fuente = 'CENTRO_ATENCION'
          AND fuente_id BETWEEN 1 AND 19
    ) THEN
        RAISE EXCEPTION 'No se pudieron eliminar todos los centros de prueba.';
    END IF;
END;
$$;

-- Resumen posterior: cantidad de registros enriquecidos y sedes agrupables.
SELECT
    count(*) AS directorios_georreferenciados,
    (
        SELECT count(*)
        FROM (
            SELECT DISTINCT municipio_id, latitud, longitud, lower(btrim(direccion))
            FROM centros
            WHERE tipo_registro = 'DIRECTORIO'
              AND fuente = 'DIRECTORIO'
              AND latitud IS NOT NULL
              AND longitud IS NOT NULL
        ) sedes
    ) AS sedes_fisicas_aproximadas
FROM centros
WHERE tipo_registro = 'DIRECTORIO'
  AND fuente = 'DIRECTORIO'
  AND fuente_id BETWEEN 1 AND 133
  AND latitud IS NOT NULL
  AND longitud IS NOT NULL;

-- 5. Vincula cada registro fuente con su parroquia o con Por Confirmar.
-- Actualiza las parroquias de los centros del directorio.
-- Requiere bd_portal.sql, migracion_data.sql, parroquias.sql e migracion_data.sql.
-- Usa fuente_id (1-133), porque migracion_data.sql reemplaza las descripciones originales.
-- Si una parroquia sugerida no existe en el municipio, asigna "Por Confirmar".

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
            USING HINT = 'Ejecute migracion_data.sql y migracion_data.sql antes de esta migración.';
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
            USING HINT = 'Revise los estado_id y municipio_id de migracion_data.sql.';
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

-- 6. Preserva un contacto de defensora por cada registro fuente, incluidos los
-- que aun no tienen correo. Los datos se agrupan en sedes al consultarlos;
-- no se eliminan registros fuente ni se pierden sus contactos.
INSERT INTO defensoras (centro_id, correo, telefono, created_at)
SELECT c.id, c.correo, c.telefono, c.created_at
FROM centros c
WHERE c.tipo_registro = 'DIRECTORIO'
  AND c.fuente = 'DIRECTORIO'
  AND c.fuente_id BETWEEN 1 AND 133
ORDER BY c.fuente_id;

DO $$
DECLARE
    cantidad_centros integer;
    cantidad_defensoras integer;
BEGIN
    SELECT count(*) INTO cantidad_centros
    FROM centros
    WHERE tipo_registro = 'DIRECTORIO'
      AND fuente = 'DIRECTORIO'
      AND fuente_id BETWEEN 1 AND 133;

    SELECT count(*) INTO cantidad_defensoras
    FROM defensoras d
    JOIN centros c ON c.id = d.centro_id
    WHERE c.tipo_registro = 'DIRECTORIO'
      AND c.fuente = 'DIRECTORIO'
      AND c.fuente_id BETWEEN 1 AND 133;

    IF cantidad_centros <> 133 OR cantidad_defensoras <> 133 THEN
        RAISE EXCEPTION 'Carga incompleta: centros fuente %, defensoras %; se esperaban 133 de cada uno.',
            cantidad_centros, cantidad_defensoras;
    END IF;

    IF EXISTS (
        SELECT 1 FROM centros
        WHERE tipo_registro = 'DIRECTORIO'
          AND fuente = 'DIRECTORIO'
          AND fuente_id BETWEEN 1 AND 133
          AND (tipo_organismo IS NULL OR tipo_organismo = 'OTRA' OR parroquia_id IS NULL)
    ) THEN
        RAISE EXCEPTION 'Hay centros sin tipo de organismo valido o sin parroquia asignada.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM centros c
        JOIN municipios m ON m.id = c.municipio_id
        WHERE c.tipo_registro = 'DIRECTORIO'
          AND c.fuente = 'DIRECTORIO'
          AND c.fuente_id BETWEEN 1 AND 133
          AND (c.estado_id IS DISTINCT FROM m.estado_id)
    ) THEN
        RAISE EXCEPTION 'Hay centros con una relacion estado/municipio inconsistente.';
    END IF;
END;
$$;

SELECT
    (SELECT count(*) FROM estados) AS estados,
    (SELECT count(*) FROM municipios) AS municipios,
    (SELECT count(*) FROM parroquias) AS parroquias,
    (SELECT count(*) FROM centros WHERE fuente = 'DIRECTORIO' AND tipo_registro = 'DIRECTORIO') AS registros_directorio,
    (SELECT count(*) FROM defensoras d JOIN centros c ON c.id = d.centro_id WHERE c.fuente = 'DIRECTORIO' AND c.tipo_registro = 'DIRECTORIO') AS defensoras,
    (SELECT count(*) FROM (
        SELECT municipio_id, latitud, longitud, lower(btrim(direccion))
        FROM centros
        WHERE fuente = 'DIRECTORIO' AND tipo_registro = 'DIRECTORIO'
          AND latitud IS NOT NULL AND longitud IS NOT NULL
        GROUP BY municipio_id, latitud, longitud, lower(btrim(direccion))
    ) sedes) AS sedes_georreferenciadas;

COMMIT;
