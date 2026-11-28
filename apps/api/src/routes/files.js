import { authenticate } from '../middlewares/authMiddleware.js'
import { authorizeFiles } from '../middlewares/filesMiddleware.js'
import { deleteImage, getImage, listImages, replaceImage, uploadImage } from '../controllers/filesController.js'

export default async function (fastify) {
  fastify.get('/images', {
    preHandler: [authenticate, authorizeFiles],
  }, listImages)

  fastify.get('/images/:filename', getImage)

  fastify.post('/images', {
    bodyLimit: 7 * 1024 * 1024,
    preHandler: [authenticate, authorizeFiles],
  }, uploadImage)

  fastify.put('/images/:filename', {
    bodyLimit: 7 * 1024 * 1024,
    preHandler: [authenticate, authorizeFiles],
  }, replaceImage)

  fastify.delete('/images/:filename', {
    preHandler: [authenticate, authorizeFiles],
  }, deleteImage)
}
