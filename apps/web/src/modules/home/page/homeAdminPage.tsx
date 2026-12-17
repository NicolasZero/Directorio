import { useEffect, useState } from 'react'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Badge } from '@/components/ui/badge'
import { BookOpen, MapPin, Users, Calendar, ShieldCheck, GraduationCap } from 'lucide-react'
import { useAuth } from '@/context/authContext'
import AdminModuleCards from '../components/adminModuleCards'

function HomeAdminPage() {
  const { user } = useAuth()
  const isAdministrator = user?.role === 'Administrador'
  const [stats, setStats] = useState({ directorios: 0, cursos: 0 })
  const [loading, setLoading] = useState(isAdministrator)
  const [error, setError] = useState('')

  useEffect(() => {
    if (!isAdministrator) return

    const fetchStats = async () => {
      try {
        const response = await fetch('/api/admin/stats')
        const data = await response.json()

        if (!response.ok || data.status !== 'OK') {
          throw new Error(data.error || 'No se pudo cargar la informacion')
        }

        setStats({
          directorios: Number(data.data.directorios ?? 0),
          cursos: Number(data.data.cursos ?? 0)
        })
      } catch (err) {
        setError(err instanceof Error ? err.message : 'Ocurrio un error inesperado')
      } finally {
        setLoading(false)
      }
    }

    fetchStats()
  }, [isAdministrator])

  return (
    <div className="bg-linear-to-br from-violet-100 dark:from-violet-950/80 via-white dark:via-black to-violet-100/50 dark:to-violet-950/30 py-6 px-4">
      <div className="container mx-auto grid max-w-7xl gap-6 lg:grid-cols-[1.4fr_1fr] items-start">
        <section className="rounded-[2rem] bg-neutral-50 dark:bg-neutral-900 shadow-xl p-8 border border-neutral-200 dark:border-neutral-800">
          <div className="flex items-center gap-4 mb-6">
            <figure className="p-3 rounded-2xl bg-violet-100 text-violet-600 dark:bg-violet-900 dark:text-violet-50">
              <ShieldCheck className="h-8 w-8" />
            </figure>
            <div>
              <Badge variant="outline" className="mb-2 bg-violet-100 text-violet-700 dark:bg-violet-900 dark:text-violet-50">
                Panel de Inicio
              </Badge>
              <h1 className="text-3xl md:text-4xl font-bold text-foreground">
                Bienvenido{user?.nombre ? `, ${user.nombre}` : ''}.
              </h1>
            </div>
          </div>

          <p className="text-base text-muted-foreground max-w-2xl">
            {isAdministrator
              ? 'Aquí puedes consultar el resumen de recursos y acceder a todos los módulos de administración.'
              : 'Ya iniciaste sesión. Desde aquí puedes entrar directamente a los módulos habilitados para tu cuenta.'}
          </p>

          {isAdministrator && <div className="mt-8 grid gap-4 sm:grid-cols-2">
            <Card className="bg-violet-50 dark:bg-muted border border-violet-200 dark:border-accent">
              <CardHeader>
                <div className="flex items-center gap-3">
                  <BookOpen className="h-6 w-6 text-violet-600" />
                  <CardTitle className="text-lg">Directorios</CardTitle>
                </div>
              </CardHeader>
              <CardContent>
                <p className="text-5xl font-extrabold text-violet-700">{loading ? '...' : stats.directorios}</p>
                <CardDescription className="mt-2 text-sm text-muted-foreground">
                  Total de directorios registrados en el sistema.
                </CardDescription>
              </CardContent>
            </Card>

            <Card className="bg-violet-50 dark:bg-muted border border-violet-200 dark:border-accent">
              <CardHeader>
                <div className="flex items-center gap-3">
                  <GraduationCap className="h-6 w-6 text-violet-600" />
                  <CardTitle className="text-lg">Cursos / Clases</CardTitle>
                </div>
              </CardHeader>
              <CardContent>
                <p className="text-5xl font-extrabold text-violet-700">{loading ? '...' : stats.cursos}</p>
                <CardDescription className="mt-2 text-sm text-muted-foreground">
                  Cantidad de cursos y talleres disponibles.
                </CardDescription>
              </CardContent>
            </Card>
          </div>}

          {!isAdministrator && (
            <div className="mt-8 rounded-2xl border border-violet-200 bg-violet-50 p-5 text-sm text-violet-900 dark:border-violet-900 dark:bg-violet-950/40 dark:text-violet-100">
              Tu sesión está activa. Elige uno de los módulos disponibles para comenzar.
            </div>
          )}

          {error ? (
            <div className="mt-6 rounded-2xl bg-red-50 text-red-700 px-4 py-3 text-sm dark:bg-red-950/20 dark:text-red-300">
              {error}
            </div>
          ) : null}
        </section>

        {isAdministrator ? <section className="space-y-6">
          <Card className="overflow-hidden rounded-[2rem] bg-violet-100/80 dark:bg-violet-900/80 shadow-lg border border-violet-200 dark:border-violet-800">
            <CardHeader className="px-6 py-5">
              <div className="flex items-center justify-between gap-4">
                <div>
                  <h2 className="text-2xl font-bold text-violet-700 dark:text-violet-100">Resumen de servicio</h2>
                  <p className="text-sm text-muted-foreground">Una vista general de los modulos administrables.</p>
                </div>
                <Badge variant="outline" className="bg-white/90 text-violet-700 dark:bg-violet-950 dark:text-violet-50">Actualizado</Badge>
              </div>
            </CardHeader>
            <CardContent className="space-y-4 px-6 pb-6">
              <div className="flex items-center gap-3 rounded-3xl bg-white/90 dark:bg-neutral-950/70 p-4">
                <MapPin className="h-6 w-6 text-violet-600" />
                <div>
                  <p className="text-sm font-medium">Mapa de servicios</p>
                  <p className="text-sm text-muted-foreground">Accede a la geolocalizacion y estados.</p>
                </div>
              </div>
              <div className="flex items-center gap-3 rounded-3xl bg-white/90 dark:bg-neutral-950/70 p-4">
                <Users className="h-6 w-6 text-violet-600" />
                <div>
                  <p className="text-sm font-medium">Usuarios activos</p>
                  <p className="text-sm text-muted-foreground">Visibilidad del equipo de administracion.</p>
                </div>
              </div>
              <div className="flex items-center gap-3 rounded-3xl bg-white/90 dark:bg-neutral-950/70 p-4">
                <Calendar className="h-6 w-6 text-violet-600" />
                <div>
                  <p className="text-sm font-medium">Eventos proximos</p>
                  <p className="text-sm text-muted-foreground">Planifica y gestiona los cursos.</p>
                </div>
              </div>
            </CardContent>
          </Card>
        </section> : <section className="rounded-[2rem] bg-neutral-50 p-6 shadow-xl dark:bg-neutral-900">
          <AdminModuleCards
            role={user?.role}
            title="Tus módulos disponibles"
            description="Solo aparecen las secciones autorizadas para tu rol."
          />
        </section>}
      </div>
      {isAdministrator && (
        <div className="container mx-auto mt-8 max-w-7xl rounded-[2rem] bg-neutral-50 p-6 shadow-xl dark:bg-neutral-900 md:p-8">
          <AdminModuleCards
            role={user?.role}
            title="Accesos administrativos"
            description="Selecciona uno de los módulos disponibles para tu rol."
          />
        </div>
      )}
    </div>
  )
}

export default HomeAdminPage
