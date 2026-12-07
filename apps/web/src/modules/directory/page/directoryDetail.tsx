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
  AlertCircle
} from 'lucide-react'
import { type DirectoryDefensora, type DirectoryDetailData } from '../schemes/directory'
import { FacebookLogoIcon, InstagramLogoIcon, LinkedinLogoIcon, TiktokLogoIcon, TwitterLogoIcon, WhatsappLogoIcon, YoutubeLogoIcon } from '@phosphor-icons/react'
import LocationMap from '../components/locationMap'
import '../components/locationPicker.css'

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
            contacts.some((defensora: DirectoryDefensora) => defensora.id === requestedDefensoraId)
            ? requestedDefensoraId
            : null,
        )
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

  const defensoras = directorio.defensoras ?? []
  const selectedDefensora = defensoras.find((defensora) => defensora.id === selectedDefensoraId) ?? null
  const telephoneHref = getTelephoneHref(selectedDefensora?.telefono ?? null)
  const fotos = [directorio.foto, directorio.foto2].filter(
    (foto): foto is string => typeof foto === 'string' && foto.trim() !== '',
  )

  return (
    <>
      <nav aria-label="Navegación del directorio" className="flex items-center gap-2 p-2 sm:gap-3 sm:p-4">
        <BackArrowButton
          to={returnToDirectory}
          ariaLabel="Volver a la página anterior del directorio"
          className="m-0 h-12 w-32 sm:h-14 sm:w-36"
        />
        <Button
          variant="ghost"
          size="sm"
          className="h-9 w-32 rounded-md border border-violet-300 bg-gradient-to-r from-[#5d0ec0] to-[#a684ff] px-1.5 text-[11px] text-white shadow-[0_3px_5px_rgba(89,0,31,0.28)] transition-[filter,transform,box-shadow] duration-300 hover:-translate-y-0.5 hover:scale-[1.02] hover:bg-[#a684ff] hover:text-white hover:shadow-[0_7px_10px_rgba(89,0,31,0.42)] active:translate-y-0 active:scale-[0.98] focus-visible:ring-2 focus-visible:ring-[#d92f5d] focus-visible:ring-offset-2 sm:h-9 sm:w-36 sm:px-2 sm:text-xs"
          asChild
        >
          <Link to="/directorio" aria-label="Volver directamente al Directorio">
            Volver al Directorio
          </Link>
        </Button>
      </nav>

      {/* Encabezado: info + imágenes (izquierda) y mapa (derecha) */}
      <section className="px-4 sm:px-8 pb-8 flex flex-col lg:flex-row items-start gap-8">
        {/* Info principal + galería: entra desde la izquierda */}
        <div className="flex-1 min-w-0 w-full">
          <div className="detail-anim-left">
            <Badge variant="outline" className="mb-4 bg-violet-100 text-violet-700 dark:bg-violet-900 dark:text-violet-50">
              <Building2 className="w-3 h-3 mr-1" />
              Detalles
            </Badge>
            <h1 className="text-3xl md:text-4xl lg:text-5xl font-bold mb-4 text-foreground">
              {directorio.nombre}
            </h1>
            <div className="flex flex-wrap gap-2 mb-6">
              {directorio.estado && (
                <Badge variant="outline" title='Estado' className="bg-violet-100 text-violet-700 dark:bg-violet-900 dark:text-violet-50 border-violet-200 dark:border-0">
                  {directorio.estado}
                </Badge>
              )}
              {directorio.municipio && (
                <Badge variant="outline" title='Municipio' className="bg-violet-100 text-violet-700 dark:bg-violet-900 dark:text-violet-50 border-violet-200 dark:border-0">
                  {directorio.municipio}
                </Badge>
              )}
              {directorio.parroquia && (
                <Badge variant="outline" title='Parroquia' className="bg-violet-100 text-violet-700 dark:bg-violet-900 dark:text-violet-50 border-violet-200 dark:border-0">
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
            <div className="w-10 h-10 rounded-full bg-violet-100 dark:bg-violet-900 flex items-center justify-center shrink-0">
              <MapPin className="w-5 h-5 text-violet-600 dark:text-violet-100" />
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
              className="detail-anim-up mt-5 rounded-2xl border border-violet-200/70 bg-gradient-to-br from-card via-card to-violet-50/70 p-5 shadow-lg dark:border-violet-900/60 dark:to-violet-950/30"
              aria-live="polite"
              aria-label={`Datos de la Defensora ${defensoras.findIndex((defensora) => defensora.id === selectedDefensora.id) + 1}`}
            >
              <div className="mb-4 flex items-center justify-between gap-3">
                <h2 className="text-lg font-semibold">
                  Datos de la Defensora {defensoras.findIndex((defensora) => defensora.id === selectedDefensora.id) + 1}
                </h2>
              </div>
              <div className="grid gap-3 sm:grid-cols-2">
                <div className="flex min-w-0 items-center gap-3 rounded-xl border bg-background/80 p-3">
                  <Phone className="h-5 w-5 shrink-0 text-violet-600" aria-hidden="true" />
                  {selectedDefensora.telefono ? (
                    <a href={telephoneHref ?? undefined} className="break-all text-sm font-medium text-violet-600 hover:underline">
                      {selectedDefensora.telefono}
                    </a>
                  ) : (
                    <span className="text-sm text-muted-foreground">Teléfono no disponible</span>
                  )}
                </div>
                <div className="flex min-w-0 items-center gap-3 rounded-xl border bg-background/80 p-3">
                  <Mail className="h-5 w-5 shrink-0 text-violet-600" aria-hidden="true" />
                  {selectedDefensora.correo ? (
                    <a href={`mailto:${selectedDefensora.correo}`} className="break-all text-sm font-medium text-violet-600 hover:underline">
                      {selectedDefensora.correo}
                    </a>
                  ) : (
                    <span className="text-sm text-muted-foreground">Correo no disponible</span>
                  )}
                </div>
              </div>
              {telephoneHref && (
                <Button asChild className="mt-4 w-full bg-violet-600 font-bold hover:bg-violet-700">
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
                      aria-label={`Seleccionar Defensora ${index + 1}`}
                      onClick={() => setSelectedDefensoraId(defensora.id)}
                    >
                      <User className="mr-3 h-5 w-5 shrink-0 text-violet-600" aria-hidden="true" />
                      <span>Defensora {index + 1}</span>
                    </Button>
                  ))}
                  {selectedDefensoraId && defensoras.length === 1 && (
                    <p className="text-sm text-muted-foreground">Ya se muestran los datos de esta defensora.</p>
                  )}
                </div>
              ) : (
                <>
                  <div className="flex items-start gap-3">
                    <Phone className="w-5 h-5 text-violet-500 mt-0.5" />
                    <div>
                      <p className="font-medium text-sm">Teléfono</p>
                      <a href={`tel:${directorio.telefono}`} className="text-sm text-violet-600 hover:text-violet-700">
                        {directorio.telefono || 'No hay teléfono disponible'}
                      </a>
                    </div>
                  </div>
                  <div className="flex items-start gap-3">
                    <Mail className="w-5 h-5 text-violet-500 mt-0.5" />
                    <div>
                      <p className="font-medium text-sm">Correo</p>
                      <a
                        href={`mailto:${directorio.correo}`}
                        className="text-sm text-violet-600 hover:text-violet-700"
                      >
                        {directorio.correo || 'No hay correo disponible'}
                      </a>
                    </div>
                  </div>
                </>
              )}
              <div className="flex items-start gap-3">
                <Clock className="w-5 h-5 text-violet-500 mt-0.5" />
                <div>
                  <p className="font-medium text-sm">Horario</p>
                  <p className="text-sm text-muted-foreground">
                    {directorio.horario?.trim() || 'No Estipulado'}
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
              <User className="w-5 h-5 text-violet-600" />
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