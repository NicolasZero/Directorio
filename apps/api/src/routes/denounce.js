import { createDenounce, getDenounceStatus } from '../controllers/denounceController.js'

export default async function (fastify) {
  fastify.post('/', { bodyLimit: 32 * 1024 }, createDenounce)
  fastify.post('/status', { bodyLimit: 1024 }, getDenounceStatus)
}