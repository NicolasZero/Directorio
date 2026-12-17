# Directorio INAMUJER

Aplicación web para consultar directorios de centros de atención, explorar sedes georreferenciadas y administrar contenidos institucionales. El repositorio es un monorepo PNPM con una API Fastify, una aplicación web React y scripts de base de datos PostgreSQL.

## Requisitos

- Node.js 22.12 o posterior.
- pnpm 10.
- PostgreSQL.

## Instalación y ejecución local

1. Instala las dependencias desde la raíz del repositorio:

   ```bash
   pnpm install
   ```

2. Crea una base de datos PostgreSQL vacía. Para una instalación nueva, ejecuta `db/bd_portal.sql` y luego `db/migracion_data.sql`, en ese orden. Son scripts SQL planos: ejecútalos desde el Query Tool de pgAdmin o con `psql`, no con `pg_restore`. El primer archivo crea el esquema, tablas, índices y vistas; el segundo carga los datos base, el catálogo territorial, las 133 defensoras y sus centros con sus ubicaciones y tipos de organismo.

   `migracion_data.sql` es una carga inicial transaccional, no una actualización de una base existente: valida que las tablas de datos estén vacías y revierte toda la carga si detecta datos incompletos o inconsistentes. Las ubicaciones de algunos municipios son referenciales y deben confirmarse antes de usarlas para navegación presencial. El script no carga datos de prueba.

   La carga incluye un usuario administrador inicial; cambia su contraseña antes de publicar el sistema y nunca reutilices credenciales de desarrollo en producción.

   Si ya tienes una base en uso, no ejecutes estos archivos sobre ella. Realiza primero un respaldo y prepara una migración específica a partir de una copia verificada de esa base; los datos que no estén versionados en este repositorio (por ejemplo, noticias, cursos o usuarios creados después) deben respaldarse y migrarse por separado.

   Los registros se conservan diferenciados en `tipo_registro` (`DIRECTORIO` o `MAPA`) y con su origen en `fuente`/`fuente_id`. No se fusionan automáticamente coincidencias entre ambos conjuntos: los esquemas no comparten una clave confiable para identificar una misma sede, y una unión aproximada podría borrar datos de contacto o ubicación. Los registros sospechosos de duplicidad deben compararse y consolidarse explícitamente antes de eliminar cualquiera.

3. Configura las variables de entorno de la API en `apps/api/.env`: `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD` y `DB_NAME` para PostgreSQL; `JWT_SECRET`, `ACCESS_TOKEN_EXPIRATION`, `REFRESH_TOKEN_EXPIRATION`, `ACCESS_COOKIE_NAME` y `REFRESH_COOKIE_NAME` para autenticación. `PORT` y `CORS_URL` permiten configurar el puerto y el origen de la web. `MEDIA_STORAGE_DIR` permite indicar una carpeta persistente para las imágenes subidas; si se omite, se usa `apps/api/uploads`. En producción, configura un disco persistente para esta carpeta o las imágenes no sobrevivirán a un redeploy. No guardes credenciales reales en el repositorio.

   La API escucha por defecto en el puerto `3001`; Vite publica la web en `http://localhost:3000` y redirige las solicitudes `/api` a la API.

4. Inicia los dos servicios desde la raíz:

   ```bash
   pnpm dev
   ```

   También puedes iniciarlos por separado:

   ```bash
   pnpm dev:web
   pnpm dev:api
   ```

   La ruta raíz de la API (`http://localhost:3001/`) devuelve un mensaje de estado; la interfaz web se abre en `http://localhost:3000`.

## Directorio público

La sección pública evita mostrar todos los registros en una sola vista y permite navegar por etapas:

1. **Exploración por estado:** cada tarjeta presenta el contorno SVG del estado desde `apps/web/src/modules/map/assets/venezuela-estados.geojson`, su nombre y el total de directorios. Las siluetas usan la paleta violeta del mapa y se realzan al pasar el cursor. La búsqueda local acepta nombres con o sin acentos. Las siluetas provienen del GeoJSON local; no se incorporó una dependencia de banderas estatales.
2. **Centros del estado:** al seleccionar una tarjeta, la URL conserva el estado mediante los parámetros `estado` y `nombre`. El estado queda visible como dato fijo y el selector de municipio ofrece únicamente municipios de ese estado.
3. **Listado de centros:** los resultados se cargan en páginas de nueve registros con carga progresiva. Cada tarjeta completa abre los detalles del centro; el enlace telefónico sigue permitiendo iniciar una llamada.
4. **Regreso desde el detalle:** al entrar al centro, se conservan los parámetros del estado en la URL. El botón «VOLVER» utiliza ese contexto para regresar a la lista de centros del estado seleccionado. Si el detalle se abrió directamente, vuelve al directorio general.

Las tarjetas de estado y centro aparecen con una transición escalonada. El selector anima la apertura, el cierre y la entrada de sus municipios; las animaciones de tarjetas y del selector respetan la preferencia del sistema para reducir movimiento. Al cambiar de estado o abrir un centro, la página se desplaza suavemente hacia arriba cuando el usuario no ha solicitado movimiento reducido.

## Mapa interactivo

El mapa es una sección independiente del directorio por estado. Muestra únicamente las regiones venezolanas dentro de un marco horizontal adaptable (proporción 14:11), ajustado al contorno para reducir el espacio vacío superior e inferior, sin dibujar ni etiquetar los países vecinos. Permite acercar y alejar el mapa, seleccionar una región para ver sus sedes y abrir el panel de detalles de una sede. Las sedes se identifican con iconos de casa, conservando el tamaño de los símbolos anteriores y los colores correspondientes: rosa para INAMUJER, violeta para el Ministerio y dorado para otras sedes. En teléfonos y tabletas, el panel se organiza debajo del mapa; en pantallas amplias puede mostrarse a su lado. La flecha del panel de detalle devuelve a las sedes de la región seleccionada sin cerrar esa región. Las transiciones del panel, las tarjetas y las fotografías están definidas en `apps/web/src/modules/map/assets/style.css`.

Los layouts públicos y administrativos permiten que el contenido crezca más allá de la altura de la pantalla. La navegación de escritorio usa el ancho disponible y en móvil conserva el menú desplegable, para evitar que la barra fuerce un desbordamiento horizontal.

## Botón de regreso compartido

Las pantallas que requieren navegación de regreso reutilizan `apps/web/src/components/backArrowButton.tsx`. El componente presenta una flecha con la paleta rojo-rosa del encabezado institucional, sombra y animaciones sutiles de interacción. Puede navegar a una ruta o ejecutar una acción local, y recibe una etiqueta accesible mediante `ariaLabel`.

## API del directorio

Las rutas públicas del directorio usan el prefijo `/api/directory`:

| Método y ruta | Uso |
| --- | --- |
| `GET /api/directory/state-counts` | Total de directorios por estado para construir las tarjetas. |
| `GET /api/directory/municipalities?estado=...` | Municipios del estado que tienen al menos un registro de directorio. |
| `GET /api/directory/count` | Totales generales de centros, estados y municipios. |
| `GET /api/directory?estado=...&municipio=...&page=...&limit=...` | Consulta paginada, filtrable por estado y municipio. |
| `GET /api/directory/:id` | Detalle de un centro, incluyendo servicios, responsables, redes y requisitos. |
| `GET /api/directory/all` | Consulta de todos los directorios, utilizada por vistas que requieren el conjunto completo. |

Las operaciones `POST`, `PUT` y `DELETE` sobre `/api/directory` requieren autenticación. Los endpoints se implementan en `apps/api/src/routes/directory.js` y `apps/api/src/controllers/directoryController.js`. Los formularios de alta y edición permiten guardar latitud y longitud opcionales; deben ingresarse ambas y estar dentro de los rangos geográficos válidos. El mapa incluye los centros de mapa existentes y agrupa los registros de directorio georreferenciados que comparten municipio, dirección y coordenadas, por lo que un nuevo registro con ubicación aparece automáticamente. Si el mapa ya está abierto, al volver a su pestaña se actualiza; también se puede solicitar la actualización manualmente.

El formulario de centros permite conservar una URL externa o cargar una imagen JPG, PNG o WebP desde el equipo. Las imágenes locales se optimizan a WebP, se guardan en la API (máximo 15 MB de origen y 5 MB después de optimizar) y el campo URL se completa con `/api/directory/images/:filename`. La carga requiere autenticación; la lectura es pública para que el mapa y el directorio puedan mostrar las imágenes.

## Panel administrativo y accesos por rol

Después de iniciar sesión, todas las cuentas regresan al **Inicio público** (`/`), donde pueden continuar usando el portal. El botón **Administrar** permite entrar a los módulos administrativos correspondientes al rol.

El botón **Administrar** ya no despliega un menú. Para Administrador y Noticia abre la página **Selecciona un módulo** (`/admin/accesos`), que presenta los accesos del rol como tarjetas. Al abrir un módulo, la flecha compartida permite volver a esa selección. El rol Directorio tiene un único módulo administrativo, por lo que el botón lo lleva directamente a `/admin/directorio` y no muestra esa flecha. La ruta `/admin/` redirige al Panel de Inicio administrativo.

La navegación visible no sustituye la autorización: `privateRouter.tsx` sigue protegiendo las rutas en el cliente y la API valida los permisos en cada endpoint administrativo.

## Compilación y lint

Compila el monorepo:

```bash
pnpm build
```

Para compilar únicamente la aplicación web:

```bash
pnpm --filter web build
```

Para ejecutar ESLint en la aplicación web:

```bash
pnpm --filter web lint
```

Las noticias nuevas se guardan como `Borrador`; solo el rol `Administrador`
puede consultar esos borradores. La API pública muestra únicamente noticias
`Publicadas`. Un Administrador puede cambiar el estado al editar una noticia.
El estado está definido en `db/bd_portal.sql` para instalaciones nuevas. No
vuelvas a ejecutar el esquema como sustituto de una migración de una base
existente.

El editor permite aplicar formato, color y tamaño de texto, insertar enlaces y
elegir imágenes de la biblioteca o subir archivos JPG, PNG, WEBP o GIF de hasta
5 MB. Las imágenes se guardan en `apps/api/uploads/news/` y se sirven desde
`/api/news/images/:filename`; la carga y biblioteca requieren una sesión
autorizada para gestionar noticias. Este directorio se excluye de Git: en
producción hay que montarlo como almacenamiento persistente y respaldarlo
junto con la base de datos.
