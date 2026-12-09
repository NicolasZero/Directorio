import { authenticate } from '../middlewares/authMiddleware.js'
import { authorizeRoles } from '../middlewares/roleMiddleware.js'
import { getCenterImage, uploadCenterImage } from '../controllers/mediaController.js'
import {
  getDirectories,
  getDirectoryById,
  createDirectory,
  updateDirectory,
  deleteDirectory,
  getCountDirectory,
  getDirectoryStateCounts,
  getDirectoryMunicipalities,
  getAllDirectories,
  getAdminCenters,
  getAdminFilters,
  getAdminCenterById,
  createAdminCenter,
  updateAdminCenter,
  deleteAdminCenter,
  updateAdminCenterPublication,
  checkCenterDuplicate,
} from '../controllers/directoryController.js'

const authorizeDirectoryRead = authorizeRoles('Administrador', 'Directorio')
const authorizeDirectoryWrite = authorizeRoles('Directorio')
const authorizeDirectoryDelete = authorizeRoles('Administrador', 'Directorio')

export default async function (fastify) {
  // GET routes are public
  fastify.get('/', getDirectories)
  fastify.get('/all', getAllDirectories)
  fastify.get('/count', getCountDirectory)
  fastify.get('/state-counts', getDirectoryStateCounts)
  fastify.get('/municipalities', getDirectoryMunicipalities)
  fastify.get('/:id', getDirectoryById)
  fastify.get('/images/:filename', getCenterImage)

  // Protected routes: require authentication
  fastify.post('/', { preHandler: [authenticate, authorizeDirectoryWrite] }, createDirectory)
  fastify.put('/:id', { preHandler: [authenticate, authorizeDirectoryWrite] }, updateDirectory)
  fastify.delete('/:id', { preHandler: [authenticate, authorizeDirectoryDelete] }, deleteDirectory)

  // ---- Admin panel (agrupado por organismo + defensoras) ----
  // NOTA: se registran ANTES de /:id para evitar que "admin" se
  // capture como un id. Fastify evalúa rutas estáticas primero,
  // así que el orden no es estrictamente necesario, pero se
  // documenta por claridad.
  fastify.get('/admin/centers', { preHandler: [authenticate, authorizeDirectoryRead] }, getAdminCenters)
  fastify.get('/admin/filters', { preHandler: [authenticate, authorizeDirectoryRead] }, getAdminFilters)
  fastify.get('/admin/centers/:id', { preHandler: [authenticate, authorizeDirectoryRead] }, getAdminCenterById)
  fastify.post('/admin/check-duplicate', { preHandler: [authenticate, authorizeDirectoryWrite] }, checkCenterDuplicate)
  fastify.post('/admin/images', {
    preHandler: [authenticate, authorizeDirectoryWrite],
    bodyLimit: 7 * 1024 * 1024,
  }, uploadCenterImage)
  fastify.post('/admin/centers', { preHandler: [authenticate, authorizeDirectoryWrite] }, createAdminCenter)
  fastify.put('/admin/centers/:id', { preHandler: [authenticate, authorizeDirectoryWrite] }, updateAdminCenter)
  fastify.patch('/admin/centers/:id/publication', {
    preHandler: [authenticate, authorizeDirectoryRead],
  }, updateAdminCenterPublication)
  fastify.delete('/admin/centers/:id', {
    preHandler: [authenticate, authorizeDirectoryDelete],
  }, deleteAdminCenter)
}
