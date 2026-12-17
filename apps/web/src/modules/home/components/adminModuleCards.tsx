import { ArrowRight } from 'lucide-react'
import { Link } from 'react-router'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { getAdminModules } from '../data/adminModules'

type Props = {
  role: string | undefined
  title?: string
  description?: string
}

export default function AdminModuleCards({
  role,
  title = 'Módulos disponibles',
  description = 'Selecciona un módulo para continuar.',
}: Props) {
  const modules = getAdminModules(role)

  return (
    <section aria-labelledby="admin-modules-title">
      <header className="mb-5">
        <h2 id="admin-modules-title" className="text-2xl font-bold text-foreground">{title}</h2>
        <p className="mt-1 text-sm text-muted-foreground">{description}</p>
      </header>
      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
        {modules.map(({ title: moduleTitle, description: moduleDescription, path, icon: Icon }) => (
          <Link key={path} to={path} className="group rounded-xl focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-violet-500">
            <Card className="h-full transition-colors group-hover:border-violet-400 group-hover:bg-violet-50/50 dark:group-hover:bg-violet-950/30">
              <CardHeader>
                <div className="mb-2 flex h-11 w-11 items-center justify-center rounded-xl bg-violet-100 text-violet-700 dark:bg-violet-900 dark:text-violet-100">
                  <Icon className="h-5 w-5" />
                </div>
                <CardTitle>{moduleTitle}</CardTitle>
                <CardDescription>{moduleDescription}</CardDescription>
              </CardHeader>
              <CardContent className="flex items-center justify-end text-sm font-medium text-violet-700 dark:text-violet-300">
                Abrir módulo
                <ArrowRight className="ml-2 h-4 w-4 transition-transform group-hover:translate-x-1" />
              </CardContent>
            </Card>
          </Link>
        ))}
      </div>
    </section>
  )
}
