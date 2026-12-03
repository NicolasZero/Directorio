import { useEffect, useState } from 'react'
import { Link, useParams, useSearchParams } from 'react-router'
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/components/ui/card'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import BackArrowButton from '@/components/backArrowButton'
import {
  MapPin,
  Phone,
  Mail,
  Clock,
  User,
  Building2,
  FileText,
  AlertCircle,
  ArrowLeft
} from 'lucide-react'
import { type DirectoryDetailData } from '../schemes/directory'
import { FacebookLogoIcon, InstagramLogoIcon, LinkedinLogoIcon, TiktokLogoIcon, TwitterLogoIcon, WhatsappLogoIcon, YoutubeLogoIcon } from '@phosphor-icons/react'
import LocationMap from '../components/locationMap'
import '../components/locationPicker.css'

interface DefensoraContacto {
  id: number
  correo: string | null
  telefono: string | null
}

const isOfficeOpenNow = () => {
  const parts = new Intl.DateTimeFormat('en-US', {
    timeZone: 'America/Caracas',
    weekday: 'short',
    hour: '2-digit',
    minute: '2-digit',
    hourCycle: 'h23',
  }).formatToParts(new Date())
  const values = Object.fromEntries(parts.map(({ type, value }) => [type, value]))
  const minuteOfDay = Number(values.hour) * 60 + Number(values.minute)
  const isWeekday = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'].includes(values.weekday)

  return isWeekday && minuteOfDay >= 8 * 60 + 30 && minuteOfDay < 15 * 60 + 30
}

const getTelephoneHref = (telephone: string | null) => {
  if (!telephone) return null
  const firstNumber = telephone.split(/[;,/]/, 1)[0]
  const dialableNumber = firstNumber.replace(/[^\d+]/g, '')
  return dialableNumber ? `tel:${dialableNumber}` : null
}


function DirectoryDetail() {
  const { id } = useParams<{ id: string }>()
  const [searchParams] = useSearchParams()
  const selectedDefensoraQuery = searchParams.get('defensora')
  const requestedDefensoraId = Number(selectedDefensoraQuery)
  const selectedState = searchParams.get('estado')
  const selectedStateName = searchParams.get('nombre')
  const returnParams = new URLSearchParams()
  if (selectedState) {
    returnParams.set('estado', selectedState)
    if (selectedStateName) returnParams.set('nombre', selectedStateName)
  }
  const returnToDirectory = returnParams.toString()
    ? `/directorio?${returnParams.toString()}`
    : '/directorio'
  const [directorio, setDirectorio] = useState<DirectoryDetailData | null>(null)
  const [loading, setLoading] = useState<boolean>(true)
  const [error, setError] = useState<string | null>(null)
  const [selectedDefensoraId, setSelectedDefensoraId] = useState<number | null>(null)
  const [officeOpen, setOfficeOpen] = useState(isOfficeOpenNow)

  useEffect(() => {
    const timer = window.setInterval(() => setOfficeOpen(isOfficeOpenNow()), 60_000)
    return () => window.clearInterval(timer)
  }, [])

  useEffect(() => {
    if (!id) {
      setLoading(false)
      setError('No se encontró el identificador del directorio.')
      return
    }

    const fetchDirectory = async () => {
      setLoading(true)
      setError(null)
      setSelectedDefensoraId(null)

      try {
        const response = await fetch(`/api/directory/${id}`)
        const data = await response.json()

        if (!response.ok) {
          throw new Error(data?.error || 'Error al cargar el directorio')
        }

        setDirectorio(data?.data || null)
        const contacts = data?.data?.defensoras
        setSelectedDefensoraId(
          Number.isInteger(requestedDefensoraId) &&
            Array.isArray(contacts) &&
            contacts.some((defensora: DefensoraContacto) => defensora.id === requestedDefensoraId)
            ? requestedDefensoraId
            : null,
        )
        console.log(data?.data)
      } catch (fetchError) {
        console.error(fetchError)
        setError('No se pudo cargar el directorio. Intenta nuevamente más tarde.')
      } finally {
        setLoading(false)
      }
    }

    fetchDirectory()
  }, [id, requestedDefensoraId])

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center p-8">
        <div className="text-center">
          <p className="text-lg font-medium">Cargando información del directorio...</p>
        </div>
      </div>
    )
  }

  if (error) {
    return (
      <div className="min-h-screen flex items-center justify-center p-8">
        <div className="text-center text-foreground">
          <p className="text-lg font-medium mb-2">{error}</p>
          <BackArrowButton to={returnToDirectory} ariaLabel="Volver al directorio" />
        </div>
      </div>
    )
  }

  if (!directorio) {
    return (
      <div className="min-h-screen flex items-center justify-center p-8">
        <div className="text-center">
          <p className="text-lg font-medium">No se encontró el directorio.</p>
          <BackArrowButton to={returnToDirectory} ariaLabel="Volver al directorio" />
        </div>
      </div>
    )
  }

  const conDefensoras = directorio as unknown as DirectoryDetailData & {
    defensoras?: DefensoraContacto[]
    foto?: string | null
    foto2?: string | null
    parroquia?: string | null
  }
  const defensoras = conDefensoras.defensoras ?? []
  const selectedDefensora = defensoras.find((defensora) => defensora.id === selectedDefensoraId) ?? null
  const telephoneHref = getTelephoneHref(selectedDefensora?.telefono ?? null)
  const fotos = [conDefensoras.foto, conDefensoras.foto2].filter(
    (foto): foto is string => typeof foto === 'string' && foto.trim() !== '',
  )

  return (
    <>
      <BackArrowButton to={returnToDirectory} ariaLabel="Volver al directorio" className="m-2 sm:m-4" />
      <Button
        variant="ghost"
        size="sm"
        className="m-4 text-violet-600 hover:text-violet-700 hover:bg-violet-200"
        asChild
      >
        <Link to="/directorio">
          <ArrowLeft className="w-4 h-4 mr-2" />
          Volver al Directorio
        </Link>
      </Button>

      {/* Encabezado: info + imágenes (izquierda) y mapa (derecha) */}
      <section className="px-4 sm:px-8 pb-8 flex flex-col lg:flex-row items-start gap-8">
        {/* Info principal + galería: entra desde la izquierda */}
        <div className="flex-1 min-w-0 w-full">
          <div className="detail-anim-left">
            <Badge variant="outline" className="mb-4 bg-rose-100 text-rose-700 dark:bg-rose-900 dark:text-rose-50">
              <Building2 className="w-3 h-3 mr-1" />
              Detalles
            </Badge>
            <h1 className="text-3xl md:text-4xl lg:text-5xl font-bold mb-4 text-foreground">
              {directorio.nombre}
            </h1>
            <div className="flex flex-wrap gap-2 mb-6">
              {directorio.estado && (
                <Badge variant="outline" title='Estado' className="bg-rose-100 text-rose-700 dark:bg-rose-900 dark:text-rose-50 border-rose-200 dark:border-0">
                  {directorio.estado}
                </Badge>
              )}
              {directorio.municipio && (
                <Badge variant="outline" title='Municipio' className="bg-rose-100 text-rose-700 dark:bg-rose-900 dark:text-rose-50 border-rose-200 dark:border-0">
                  {directorio.municipio}
                </Badge>
              )}
              {directorio.parroquia && (
                <Badge variant="outline" title='Parroquia' className="bg-rose-100 text-rose-700 dark:bg-rose-900 dark:text-rose-50 border-rose-200 dark:border-0">
                  {directorio.parroquia}
                </Badge>
              )}
            </div>
            <p className="text-lg text-muted-foreground">
              {directorio.descripcion || 'No hay descripción disponible'}
            </p>
          </div>

          {/* Galería de fotos del centro */}
          {fotos.length > 0 && (
            <div className="mt-6 grid gap-4 sm:grid-cols-2">
              {fotos.map((foto, index) => (
                <figure
                  key={index}
                  className={`detail-anim-left detail-anim-delay-${index + 2} overflow-hidden rounded-2xl border bg-background shadow-sm detail-photo`}
                >
                  <img
                    src={foto}
                    alt={`Foto ${index + 1} del centro ${directorio.nombre}`}
                    className="h-52 w-full object-cover"
                    loading="lazy"
                  />
                </figure>
              ))}
            </div>
          )}

          {/* Dirección: debajo de las imágenes/mapa de la columna izquierda */}
          <div className="detail-anim-left detail-anim-delay-4 mt-6 flex items-start gap-3 rounded-2xl border bg-card p-4 shadow-sm">
            <div className="w-10 h-10 rounded-full bg-rose-100 dark:bg-rose-900 flex items-center justify-center shrink-0">
              <MapPin className="w-5 h-5 text-rose-600 dark:text-rose-100" />
            </div>
            <div>
              <p className="font-medium text-sm">Dirección</p>
              <p className="text-sm text-muted-foreground">
                {directorio.direccion || 'No hay dirección disponible'}
              </p>
            </div>
          </div>

          {selectedDefensora && (
            <section
              key={selectedDefensora.id}
              className="detail-anim-up mt-5 rounded-2xl border border-rose-200/70 bg-gradient-to-br from-card via-card to-rose-50/70 p-5 shadow-lg dark:border-rose-900/60 dark:to-rose-950/30"
              aria-live="polite"
              aria-label={`Datos de la Defensora ${defensoras.findIndex((defensora) => defensora.id === selectedDefensora.id) + 1}`}
            >
              <div className="mb-4 flex items-center justify-between gap-3">
                <h2 className="text-lg font-semibold">
                  Datos de la Defensora {defensoras.findIndex((defensora) => defensora.id === selectedDefensora.id) + 1}
                </h2>
                <Badge className={officeOpen
                  ? 'bg-emerald-100 text-emerald-800 dark:bg-emerald-900 dark:text-emerald-100'
                  : 'bg-muted text-muted-foreground'}
                >
                  {officeOpen ? 'Abierto' : 'Cerrado'}
                </Badge>
              </div>
              <div className="grid gap-3 sm:grid-cols-2">
                <div className="flex min-w-0 items-center gap-3 rounded-xl border bg-background/80 p-3">
                  <Phone className="h-5 w-5 shrink-0 text-rose-600" aria-hidden="true" />
                  {selectedDefensora.telefono ? (
                    <a href={telephoneHref ?? undefined} className="break-all text-sm font-medium text-rose-600 hover:underline">
                      {selectedDefensora.telefono}
                    </a>
                  ) : (
                    <span className="text-sm text-muted-foreground">Teléfono no disponible</span>
                  )}
                </div>
                <div className="flex min-w-0 items-center gap-3 rounded-xl border bg-background/80 p-3">
                  <Mail className="h-5 w-5 shrink-0 text-rose-600" aria-hidden="true" />
                  {selectedDefensora.correo ? (
                    <a href={`mailto:${selectedDefensora.correo}`} className="break-all text-sm font-medium text-rose-600 hover:underline">
                      {selectedDefensora.correo}
                    </a>
                  ) : (
                    <span className="text-sm text-muted-foreground">Correo no disponible</span>
                  )}
                </div>
              </div>
              {telephoneHref && (
                <Button asChild className="mt-4 w-full bg-rose-600 font-bold hover:bg-rose-700">
                  <a href={telephoneHref}>
                    <Phone className="mr-2 h-4 w-4" />
                    Llamar Ahora
                  </a>
                </Button>
              )}
            </section>
          )}
        </div>

        {/* Mapa: entra desde la derecha */}
        <div className="w-full lg:w-96 shrink-0 detail-anim-right detail-anim-delay-2">
          <LocationMap
            latitud={directorio.latitud}
            longitud={directorio.longitud}
            estado={directorio.estado}
            municipio={directorio.municipio}
          />

          {/* Card de contacto: solo defensora y horario */}
          <Card className="mt-4 shadow-lg detail-anim-right detail-anim-delay-3">
            <CardHeader>
              <CardTitle className="text-lg">Información de Contacto</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              {defensoras.length ? (
                <div key={selectedDefensoraId ?? 'all-defensoras'} className="space-y-3">
                  {defensoras.map((defensora, index) => defensora.id === selectedDefensoraId ? null : (
                    <Button
                      key={defensora.id}
                      type="button"
                      variant="outline"
                      className="detail-anim-up h-auto min-h-[4rem] w-full justify-start rounded-2xl p-4 text-left"
                      style={{ animationDelay: `${Math.min(index, 6) * 70}ms` }}
                      aria-pressed={false}
                      onClick={() => setSelectedDefensoraId(defensora.id)}
                    >
                      <User className="mr-3 h-5 w-5 shrink-0 text-rose-600" aria-hidden="true" />
                      Defensora {index + 1}
                    </Button>
                  ))}
                  {selectedDefensoraId && defensoras.length === 1 && (
                    <p className="text-sm text-muted-foreground">Ya se muestran los datos de esta defensora.</p>
                  )}
                </div>
              ) : (
                <>
                  <div className="flex items-start gap-3">
                    <Phone className="w-5 h-5 text-rose-500 mt-0.5" />
                    <div>
                      <p className="font-medium text-sm">Teléfono</p>
                      <a href={`tel:${directorio.telefono}`} className="text-sm text-rose-600 hover:text-rose-700">
                        {directorio.telefono || 'No hay teléfono disponible'}
                      </a>
                    </div>
                  </div>
                  <div className="flex items-start gap-3">
                    <Mail className="w-5 h-5 text-rose-500 mt-0.5" />
                    <div>
                      <p className="font-medium text-sm">Correo</p>
                      <a
                        href={`mailto:${directorio.correo}`}
                        className="text-sm text-rose-600 hover:text-rose-700"
                      >
                        {directorio.correo || 'No hay correo disponible'}
                      </a>
                    </div>
                  </div>
                </>
              )}
              <div className="flex items-start gap-3">
                <Clock className="w-5 h-5 text-rose-500 mt-0.5" />
                <div>
                  <p className="font-medium text-sm">Horario</p>
                  <p className="text-sm text-muted-foreground">Lunes a viernes: 8:30 a. m. - 3:30 p. m.</p>
                  <p className="text-xs text-muted-foreground">Horario referencial; no contempla feriados.</p>
                  <p className={`mt-1 text-sm font-semibold ${officeOpen ? 'text-emerald-600 dark:text-emerald-400' : 'text-muted-foreground'}`}>
                    {officeOpen ? 'Abierto ahora' : 'Cerrado ahora'}
                  </p>
                </div>
              </div>
            </CardContent>
          </Card>
        </div>
      </section>

      {/* Servicios */}
      <section className="p-4 sm:p-8 bg-muted/30 detail-anim-up">
        <h2 className="text-2xl font-bold mb-6">Servicios Disponibles</h2>
        <div className="grid sm:grid-cols-2 lg:grid-cols-3 gap-4">
          {directorio.servicios?.map((servicio, index) => (
            <Card key={index} className="hover:shadow-md transition-shadow">
              <CardContent className="p-4 flex items-center gap-3">
                <div className="w-10 h-10 rounded-full bg-violet-100 dark:bg-violet-900 flex items-center justify-center shrink-0">
                  <FileText className="w-5 h-5 text-violet-600 dark:text-violet-100" />
                </div>
                <span className="font-medium">{servicio}</span>
              </CardContent>
            </Card>
          ))}
          {directorio.servicios?.length === 0 || !directorio.servicios && (
            <Card>
              <CardContent className="p-4 flex items-center gap-3">
                <div className="w-10 h-10 rounded-full bg-violet-100 dark:bg-violet-900 flex items-center justify-center shrink-0">
                  <FileText className="w-5 h-5 text-violet-600 dark:text-violet-100" />
                </div>
                <span className="font-medium">No hay servicios especificados</span>
              </CardContent>
            </Card>
          )}
        </div>
      </section>

      {/* Responsables y Requisitos */}
      <section className="p-4 md:p-8 grid lg:grid-cols-2 gap-8 detail-anim-up">
        {/* Responsables */}
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <User className="w-5 h-5 text-rose-600" />
              Directora del Centro
            </CardTitle>
            <CardDescription>
              Persona a cargo del centro
            </CardDescription>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {directorio.responsables?.length ? (
                directorio.responsables.map((responsable, index) => (
                  <div key={index} className="flex items-center gap-4 p-3 rounded-lg bg-muted/50">
                    <div className="w-12 h-12 rounded-full bg-violet-100 dark:bg-violet-900 flex items-center justify-center">
                      <User className="w-6 h-6 text-violet-600 dark:text-violet-100" />
                    </div>
                    <div>
                      <p className="font-medium">{responsable.nombre}</p>
                      <p className="text-sm text-muted-foreground">{responsable.cargo}</p>
                    </div>
                  </div>
                ))) : (
                <p className="text-sm text-muted-foreground">No hay responsables especificados.</p>
              )}
            </div>
          </CardContent>
        </Card>

        {/* Requisitos */}
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <AlertCircle className="w-5 h-5 text-violet-600" />
              Requisitos de Atención
            </CardTitle>
            <CardDescription>
              Documentación necesaria para ser atendida
            </CardDescription>
          </CardHeader>
          <CardContent>
            {directorio.requisitos?.length ? (
              <ul className="space-y-3">
                {directorio.requisitos.map((requisito, index) => (
                  <li key={index} className="flex items-start gap-3">
                    <div className="w-6 h-6 rounded-full bg-violet-100 dark:bg-violet-900 flex items-center justify-center shrink-0 mt-0.5">
                      <span className="text-xs font-bold text-violet-600 dark:text-violet-100">{index + 1}</span>
                    </div>
                    <span className="text-muted-foreground">{requisito}</span>
                  </li>
                ))}
              </ul>
            ) : (
              <p className="text-sm text-muted-foreground">No hay requisitos especificados.</p>
            )}
          </CardContent>
        </Card>
      </section>

      {/* Redes */}
      <section className='p-4 md:p-8 bg-muted detail-anim-up'>
        <h2 className="text-2xl font-bold mb-6">Redes Sociales</h2>
        <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-4">
          {directorio.redes?.length ? (
            directorio.redes.map((red, index) => (
              <div key={index} className="flex items-center gap-4 p-3 rounded-lg border bg-card">
                <div className="w-12 h-12 rounded-full bg-violet-100 dark:bg-violet-900 flex items-center justify-center">
                  {red.icono === 'Facebook' && <FacebookLogoIcon className="w-6 h-6 text-violet-600 dark:text-violet-100" />}
                  {red.icono === 'Instagram' && <InstagramLogoIcon className="w-6 h-6 text-violet-600 dark:text-violet-100" />}
                  {red.icono === 'Twitter' && <TwitterLogoIcon className="w-6 h-6 text-violet-600 dark:text-violet-100" />}
                  {red.icono === 'Whatsapp' && <WhatsappLogoIcon className="w-6 h-6 text-violet-600 dark:text-violet-100" />}
                  {red.icono === 'Tiktok' && <TiktokLogoIcon className="w-6 h-6 text-violet-600 dark:text-violet-100" />}
                  {red.icono === 'Linkedin' && <LinkedinLogoIcon className="w-6 h-6 text-violet-600 dark:text-violet-100" />}
                  {red.icono === 'Youtube' && <YoutubeLogoIcon className="w-6 h-6 text-violet-600 dark:text-violet-100" />}
                </div>
                <div>
                  <p className="font-medium">{red.nombre}</p>
                  <p className="text-sm text-muted-foreground">{red.url}</p>
                </div>
              </div>
            ))) : (
            <p className="text-sm text-muted-foreground">No hay redes sociales especificadas.</p>
          )}
        </div>
      </section>
    </>
  )
}

export default DirectoryDetail