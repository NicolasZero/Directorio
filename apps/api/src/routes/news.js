import { authenticate } from '../middlewares/authMiddleware.js'
import { authorizeNews } from '../middlewares/newsMiddleware.js'
import { getImage, listImages, uploadImage } from '../controllers/filesController.js'
import {
  createNews,
  deleteNews,
  getNews,
  getNewsById,
  publishNews,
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

  fastify.post('/', { preHandler: [authenticate, authorizeNews] }, createNews)
  fastify.post('/images', {
    bodyLimit: 7 * 1024 * 1024,
    preHandler: [authenticate, authorizeNews],
  }, uploadImage)
  fastify.patch('/:id/publish', { preHandler: [authenticate, authorizeNews] }, publishNews)
  fastify.put('/:id', { preHandler: [authenticate, authorizeNews] }, updateNews)
  fastify.delete('/:id', { preHandler: [authenticate, authorizeNews] }, deleteNews)
}
