import { useAuth } from '@/context/authContext'
import AdminModuleCards from '../components/adminModuleCards'

export default function AdminAccessPage() {
  const { user } = useAuth()

  return (
    <div className="min-h-screen bg-linear-to-br from-violet-100 dark:from-violet-950/80 via-white dark:via-black to-violet-100/50 dark:to-violet-950/30 px-4 py-8">
      <div className="container mx-auto max-w-7xl rounded-[2rem] border border-neutral-200 bg-neutral-50 p-6 shadow-xl dark:border-neutral-800 dark:bg-neutral-900 md:p-8">
        <div className="mb-8">
          <p className="mb-2 text-sm font-semibold uppercase tracking-wide text-violet-700 dark:text-violet-300">
            Administración
          </p>
          <h1 className="text-3xl font-bold text-foreground md:text-4xl">Selecciona un módulo</h1>
          <p className="mt-2 text-muted-foreground">
            Aquí se muestran únicamente los módulos habilitados para tu cuenta.
          </p>
        </div>
        <AdminModuleCards role={user?.role} />
      </div>
    </div>
  )
}
