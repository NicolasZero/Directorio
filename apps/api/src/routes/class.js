import { authenticate } from '../middlewares/authMiddleware.js'
import { authorizeRoles } from '../middlewares/roleMiddleware.js'
import { createClass, getClasses, getClassById, updateClass, deleteClass, getCountClasses } from '../controllers/classController.js'

export default async function (fastify) {
  // GET routes are public
  fastify.get('/', getClasses)
  fastify.get('/count', getCountClasses)
  fastify.get('/:id', getClassById)

  // Protected routes: require authentication
  fastify.post('/', { preHandler: [authenticate, authorizeRoles('Administrador')] }, createClass)
  fastify.put('/:id', { preHandler: [authenticate, authorizeRoles('Administrador')] }, updateClass)
  fastify.delete('/:id', { preHandler: [authenticate, authorizeRoles('Administrador')] }, deleteClass)
}
