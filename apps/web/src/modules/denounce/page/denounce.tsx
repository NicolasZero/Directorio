import { useState, type SubmitEvent } from 'react'
import {
  AlertCircle,
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  FilePlus2,
  LoaderCircle,
  Search,
  ShieldCheck,
} from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import DenounceForm from './denounceForm'
import { QuickExitButton } from '../components/quickExitButton'
import { Badge } from '@/components/ui/badge'

type View = 'home' | 'form' | 'lookup'
type CaseStatus = {
  caseCode: string
  status: string
  createdAt?: string
  updatedAt?: string
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

function formatDate(value: string | undefined) {
  if (!value) return null

  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return null

  return new Intl.DateTimeFormat('es-VE', {
    dateStyle: 'medium',
    timeStyle: 'short',
  }).format(date)
}

export default function Denounce() {
  const [view, setView] = useState<View>('home')
  const [caseCode, setCaseCode] = useState('')
  const [secretKey, setSecretKey] = useState('')
  const [caseStatus, setCaseStatus] = useState<CaseStatus | null>(null)
  const [lookupError, setLookupError] = useState('')
  const [isSearching, setIsSearching] = useState(false)

  const handleLookup = async (event: SubmitEvent<HTMLFormElement>) => {
    event.preventDefault()

    const normalizedCode = caseCode.trim().toUpperCase()
    if (!/^[0-9A-F]{16}$/.test(normalizedCode) || !/^\d{5}$/.test(secretKey)) {
      setLookupError('Escribe el código de 16 caracteres y la llave secreta de 5 dígitos.')
      setCaseStatus(null)
      return
    }

    setIsSearching(true)
    setLookupError('')
    setCaseStatus(null)

    try {
      const response = await fetch('/api/denounce/status', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ caseCode: normalizedCode, secretKey }),
      })
      const payload: unknown = await response.json().catch(() => null)

      if (!response.ok) {
        const message =
          isRecord(payload) && typeof payload.error === 'string'
            ? payload.error
            : 'No pudimos consultar el caso. Revisa los datos e inténtalo de nuevo.'
        throw new Error(message)
      }

      const data = isRecord(payload) && isRecord(payload.data) ? payload.data : null
      if (data === null || typeof data.caseCode !== 'string' || typeof data.status !== 'string') {
        throw new Error('El servicio devolvió una respuesta que no pudimos confirmar. Inténtalo más tarde.')
      }

      setCaseStatus({
        caseCode: data.caseCode,
        status: data.status,
        createdAt: typeof data.createdAt === 'string' ? data.createdAt : undefined,
        updatedAt: typeof data.updatedAt === 'string' ? data.updatedAt : undefined,
      })
    } catch (error) {
      setLookupError(
        error instanceof TypeError
          ? 'No pudimos conectar con el servicio. Inténtalo más tarde.'
          : error instanceof Error
            ? error.message
            : 'Ocurrió un problema al consultar el caso. Inténtalo de nuevo.',
      )
    } finally {
      setIsSearching(false)
    }
  }

  const formattedCreatedAt = caseStatus ? formatDate(caseStatus.createdAt) : null
  const formattedUpdatedAt = caseStatus ? formatDate(caseStatus.updatedAt) : null

  return (
    <>
      {view !== 'form' && <QuickExitButton />}

      <section className="bg-linear-to-br from-violet-100 via-white to-violet-100/50 px-4 py-10 dark:from-violet-950/80 dark:via-black dark:to-violet-950/30">
        <div className="container mx-auto max-w-3xl text-center">
          {/* <div className="mx-auto mb-4 flex size-12 items-center justify-center rounded-full bg-primary/10 text-primary"> */}
            <Badge variant="outline" className="mb-4 bg-violet-100 text-violet-700 dark:bg-violet-900 dark:text-violet-50">
            <ShieldCheck aria-hidden="true" className="mr-1 h-3 w-3" />
            Seguridad
          </Badge>
          {/* </div> */}
          <h1 className="text-3xl font-bold md:text-5xl">Denuncia en línea</h1>
          <p className="mt-3 text-lg text-muted-foreground">
            Comparte lo que estás viviendo o consulta el estado de un caso que ya registraste.
          </p>
        </div>
      </section>

      <section className="container mx-auto max-w-5xl space-y-6 px-4 py-8">
        {view !== 'home' && (
          <Button
            type="button"
            variant="outline"
            onClick={() => {
              setView('home')
              setLookupError('')
            }}
          >
            <ArrowLeft aria-hidden="true" />
            Volver a opciones
          </Button>
        )}

        {view === 'home' && (
          <>
            <section className="flex items-start gap-3 rounded-xl border border-primary/20 bg-primary/5 p-4">
              <ShieldCheck aria-hidden="true" className="mt-0.5 size-5 shrink-0 text-primary" />
              <div>
                <p className="font-semibold">Tu seguridad es lo primero</p>
                <p className="mt-1 text-sm text-muted-foreground">
                  Comparte solo la información que te resulte segura. Si estás en peligro ahora,
                  busca un lugar seguro y el apoyo de una persona de confianza.
                </p>
              </div>
            </section>

            <section className="grid gap-5 md:grid-cols-2">
              <Card className="flex flex-col border-b-4 transition-colors has-[button:hover]:border-primary has-[button:hover]:bg-primary/10">
                <CardHeader>
                  <div className="mb-2 flex size-11 items-center justify-center rounded-lg bg-primary/10 text-primary">
                    <FilePlus2 aria-hidden="true" className="size-5" />
                  </div>
                  <CardTitle>Registrar una denuncia</CardTitle>
                  <CardDescription>
                    Completa el formulario paso a paso. Al finalizar recibirás un código y una llave
                    secreta para consultar el avance.
                  </CardDescription>
                </CardHeader>
                <CardContent className="mt-auto">
                  <Button className="min-h-11 w-full" onClick={() => setView('form')}>
                    Llenar formulario
                    <ArrowRight aria-hidden="true" />
                  </Button>
                </CardContent>
              </Card>

              <Card className="flex flex-col border-b-4 transition-colors has-[button:hover]:border-primary has-[button:hover]:bg-primary/10">
                <CardHeader>
                  <div className="mb-2 flex size-11 items-center justify-center rounded-lg bg-primary/10 text-primary">
                    <Search aria-hidden="true" className="size-5" />
                  </div>
                  <CardTitle>Consultar un caso</CardTitle>
                  <CardDescription>
                    Ingresa el código de seguimiento y la llave secreta que recibiste al registrar
                    tu denuncia.
                  </CardDescription>
                </CardHeader>
                <CardContent className="mt-auto">
                  <Button
                    type="button"
                    variant="ghost"
                    className="min-h-11 w-full border hover:border-primary"
                    onClick={() => setView('lookup')}
                  >
                    Buscar mi caso
                    <ArrowRight aria-hidden="true" />
                  </Button>
                </CardContent>
              </Card>
            </section>

            <div className="flex items-start gap-3 rounded-xl border border-primary/20 bg-primary/5 p-4">
              <ShieldCheck aria-hidden="true" className="mt-0.5 size-5 shrink-0 text-primary" />
              <div>
                <p className="font-semibold">100% Confidencial y Gratuito</p>
                <p className="mt-1 text-sm text-muted-foreground">
                  Tus datos se almacenan bajo estricta reserva de la Ley Orgánica sobre el Derecho de las Mujeres a una Vida Libre de Violencia.
                </p>
              </div>
            </div>
          </>
        )}

        {view === 'form' && <DenounceForm />}

        {view === 'lookup' && (
          <Card className="mx-auto max-w-2xl">
            <CardHeader>
              <CardTitle>Consulta el estado de tu caso</CardTitle>
              <CardDescription>
                Necesitas el código y la llave secreta que se mostraron al enviar el formulario.
                Estos datos permiten proteger la privacidad de tu caso.
              </CardDescription>
            </CardHeader>
            <CardContent className="space-y-5">
              <form className="space-y-5" onSubmit={handleLookup}>
                <div className="space-y-2">
                  <label htmlFor="caseCode" className="text-sm font-medium">
                    Código de seguimiento
                  </label>
                  <Input
                    id="caseCode"
                    name="caseCode"
                    autoComplete="off"
                    autoCapitalize="characters"
                    inputMode="text"
                    maxLength={16}
                    placeholder="Código de 16 caracteres"
                    value={caseCode}
                    onChange={(event) => {
                      setCaseCode(event.target.value.toUpperCase())
                      setLookupError('')
                      setCaseStatus(null)
                    }}
                    className="h-11 font-mono tracking-widest"
                    required
                  />
                </div>
                <div className="space-y-2">
                  <label htmlFor="secretKey" className="text-sm font-medium">
                    Llave secreta
                  </label>
                  <Input
                    id="secretKey"
                    name="secretKey"
                    type="password"
                    autoComplete="off"
                    inputMode="numeric"
                    maxLength={5}
                    pattern="[0-9]{5}"
                    placeholder="5 dígitos"
                    value={secretKey}
                    onChange={(event) => {
                      setSecretKey(event.target.value.replace(/\D/g, '').slice(0, 5))
                      setLookupError('')
                      setCaseStatus(null)
                    }}
                    className="h-11 font-mono tracking-widest"
                    required
                  />
                </div>

                {lookupError && (
                  <div
                    role="alert"
                    className="flex items-start gap-2 rounded-xl border border-destructive/30 bg-destructive/5 p-4 text-sm"
                  >
                    <AlertCircle aria-hidden="true" className="mt-0.5 size-5 shrink-0" />
                    <p>{lookupError}</p>
                  </div>
                )}

                <Button type="submit" className="min-h-11 w-full" disabled={isSearching}>
                  {isSearching ? (
                    <>
                      <LoaderCircle aria-hidden="true" className="animate-spin" />
                      Buscando...
                    </>
                  ) : (
                    <>
                      Consultar estado
                      <Search aria-hidden="true" />
                    </>
                  )}
                </Button>
              </form>

              {caseStatus && (
                <section
                  aria-live="polite"
                  className="space-y-3 rounded-xl border border-emerald-300 bg-emerald-50 p-5 text-emerald-950 dark:border-emerald-900 dark:bg-emerald-950/40 dark:text-emerald-100"
                >
                  <div className="flex items-center gap-2">
                    <CheckCircle2 aria-hidden="true" className="size-5 shrink-0" />
                    <h2 className="font-semibold">Encontramos tu caso</h2>
                  </div>
                  <p>
                    Estado actual: <strong>{caseStatus.status}</strong>
                  </p>
                  <p className="break-all text-sm">
                    Código: <span className="font-mono">{caseStatus.caseCode}</span>
                  </p>
                  {formattedCreatedAt && (
                    <p className="text-sm">Registrado: {formattedCreatedAt}</p>
                  )}
                  {formattedUpdatedAt && (
                    <p className="text-sm">Última actualización: {formattedUpdatedAt}</p>
                  )}
                </section>
              )}
            </CardContent>
          </Card>
        )}
      </section>
    </>
  )
}