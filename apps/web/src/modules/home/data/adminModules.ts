import {
  BookOpen,
  FileImage,
  FileText,
  FolderKanban,
  MapPin,
  Newspaper,
  Users,
  type LucideIcon,
} from 'lucide-react'

export type AdminModule = {
  title: string
  description: string
  path: string
  icon: LucideIcon
  roles: string[]
}

const adminModules: AdminModule[] = [
  {
    title: 'Directorio',
    description: 'Consulta y administra los centros y sus defensoras.',
    path: '/admin/directorio',
    icon: MapPin,
    roles: ['Administrador', 'Directorio'],
  },
  {
    title: 'Gestión de Accesos',
    description: 'Administra cuentas de usuario y roles.',
    path: '/admin/usuarios',
    icon: Users,
    roles: ['Administrador'],
  },
  {
    title: 'Aprendizaje',
    description: 'Administra cursos y clases del sistema.',
    path: '/admin/clases',
    icon: BookOpen,
    roles: ['Administrador'],
  },
  {
    title: 'Noticias',
    description: 'Crea, edita y administra las publicaciones.',
    path: '/admin/noticias',
    icon: Newspaper,
    roles: ['Administrador', 'Noticia'],
  },
  {
    title: 'Archivos',
    description: 'Consulta y administra los archivos del sistema.',
    path: '/admin/archivos',
    icon: FileImage,
    roles: ['Administrador', 'Noticia'],
  },
  {
    title: 'Descripción',
    description: 'Edita la información institucional del portal.',
    path: '/admin/about',
    icon: FileText,
    roles: ['Administrador'],
  },
  {
    title: 'Denuncias',
    description: 'Consulta y gestiona las denuncias recibidas.',
    path: '/admin/denuncias',
    icon: FolderKanban,
    roles: ['Administrador'],
  },
]

export const getAdminModules = (role: string | undefined) =>
  adminModules.filter((module) => role && module.roles.includes(role))
