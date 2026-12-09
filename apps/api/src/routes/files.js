import { authenticate } from '../middlewares/authMiddleware.js'
import { authorizeFilesDelete, authorizeFilesRead, authorizeFilesWrite } from '../middlewares/filesMiddleware.js'
import { deleteImage, getImage, listImages, replaceImage, uploadImage } from '../controllers/filesController.js'

export default async function (fastify) {
  fastify.get('/images', {
    preHandler: [authenticate, authorizeFilesRead],
  }, listImages)

  fastify.get('/images/:filename', getImage)

  fastify.post('/images', {
    bodyLimit: 7 * 1024 * 1024,
    preHandler: [authenticate, authorizeFilesWrite],
  }, uploadImage)

  fastify.put('/images/:filename', {
    bodyLimit: 7 * 1024 * 1024,
    preHandler: [authenticate, authorizeFilesWrite],
  }, replaceImage)

  fastify.delete('/images/:filename', {
    preHandler: [authenticate, authorizeFilesDelete],
  }, deleteImage)
}
