import {
  createDenounce,
  getDenounceStatus,
  getDenounces,
  updateDenounceStatus,
} from '../controllers/denounceController.js'
import { authenticate } from '../middlewares/authMiddleware.js'
import { authorizeRoles } from '../middlewares/roleMiddleware.js'

export default async function (fastify) {
  fastify.post('/', { bodyLimit: 32 * 1024 }, createDenounce)
  fastify.post('/status', { bodyLimit: 1024 }, getDenounceStatus)
  fastify.get('/manage', {
    preHandler: [authenticate, authorizeRoles('Administrador')],
  }, getDenounces)
  fastify.patch('/manage/:caseCode/status', {
    preHandler: [authenticate, authorizeRoles('Administrador')],
  }, updateDenounceStatus)
}