import { authorizeRoles } from './roleMiddleware.js'

export const authorizeFilesRead = authorizeRoles('Administrador', 'Noticia')
export const authorizeFilesWrite = authorizeRoles('Noticia')
export const authorizeFilesDelete = authorizeRoles('Administrador', 'Noticia')
