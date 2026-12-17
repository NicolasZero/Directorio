import { authorizeRoles } from './roleMiddleware.js'

const authorizeNewsRole = authorizeRoles('Administrador', 'Noticia')

export const authorizeNews = async (request, reply) => {
  await authorizeNewsRole(request, reply)
  request.newsRole = request.authRole
}
