import { authenticate } from '../middlewares/authMiddleware.js'
import { authorizeNews } from '../middlewares/newsMiddleware.js'
import { authorizeRoles } from '../middlewares/roleMiddleware.js'
import { getImage, listImages, uploadImage } from '../controllers/filesController.js'
import {
  createNews,
  deleteNews,
  getNews,
  getNewsById,
  publishNews,
  unpublishNews,
  updateNews,
} from '../controllers/newsController.js'

export default async function (fastify) {
  fastify.get('/', getNews)
  fastify.get('/manage', { preHandler: [authenticate, authorizeNews] }, getNews)
  fastify.get('/manage/:id', { preHandler: [authenticate, authorizeNews] }, getNewsById)
  fastify.get('/images', {
    preHandler: [authenticate, authorizeNews],
  }, listImages)
  fastify.get('/images/:filename', getImage)
  fastify.get('/:id', getNewsById)

  fastify.post('/', { preHandler: [authenticate, authorizeRoles('Noticia')] }, createNews)
  fastify.post('/images', {
    bodyLimit: 7 * 1024 * 1024,
    preHandler: [authenticate, authorizeRoles('Noticia')],
  }, uploadImage)
  fastify.patch('/:id/publish', { preHandler: [authenticate, authorizeRoles('Noticia')] }, publishNews)
  fastify.patch('/:id/unpublish', { preHandler: [authenticate, authorizeNews] }, unpublishNews)
  fastify.put('/:id', { preHandler: [authenticate, authorizeRoles('Noticia')] }, updateNews)
  fastify.delete('/:id', { preHandler: [authenticate, authorizeRoles('Noticia')] }, deleteNews)
}
