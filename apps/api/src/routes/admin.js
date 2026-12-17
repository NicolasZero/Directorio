import { getAdminStats } from '../controllers/adminController.js'
import { authenticate } from '../middlewares/authMiddleware.js'
import { authorizeRoles } from '../middlewares/roleMiddleware.js'

export default async function (fastify) {
  fastify.get('/stats', {
    preHandler: [authenticate, authorizeRoles('Administrador')],
  }, getAdminStats)
}
