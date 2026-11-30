import {
  createDenounce,
  getDenounceStatus,
  getDenounces,
  updateDenounceStatus,
} from '../controllers/denounceController.js'
import { authenticate } from '../middlewares/authMiddleware.js'
import { authorizeNews } from '../middlewares/newsMiddleware.js'

const authorizeDenounceManagement = async (request, reply) => {
  if (request.newsRole !== 'Administrador') {
    return reply.code(403).send({
      status: 'failed',
      error: 'Solo un administrador puede gestionar las denuncias.',
    })
  }
}

export default async function (fastify) {
  fastify.post('/', { bodyLimit: 32 * 1024 }, createDenounce)
  fastify.post('/status', { bodyLimit: 1024 }, getDenounceStatus)
  fastify.get('/manage', {
    preHandler: [authenticate, authorizeNews, authorizeDenounceManagement],
  }, getDenounces)
  fastify.patch('/manage/:caseCode/status', {
    preHandler: [authenticate, authorizeNews, authorizeDenounceManagement],
  }, updateDenounceStatus)
}