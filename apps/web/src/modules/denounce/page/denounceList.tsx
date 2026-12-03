import { useEffect, useMemo, useState } from 'react'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { Card, CardContent } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'
import { Eye, Search } from 'lucide-react'

const PAGE_SIZE = 10
const DENOUNCE_STATUSES = ['En espera', 'En proceso', 'Atendido'] as const
const DENOUNCE_PRIORITIES = ['Baja', 'Media', 'Alta'] as const
type DenounceStatus = (typeof DENOUNCE_STATUSES)[number]
type DenouncePriority = (typeof DENOUNCE_PRIORITIES)[number]

type DenounceFormData = {
  identification: string
  documentType: string | null
  documentNumber: string | null
  name: string | null
  age: number
  state: string
  municipality: string
  parish: string | null
  reference: string | null
  phone: string
  email: string | null
  safeToCall: boolean | null
  safeWhatsapp: boolean | null
  safeTimes: string[]
  situations: string[]
  relationship: string
  knowsAggressor: string
  aggressorName: string | null
  livesTogether: string
  weaponsOrThreats: string
  childrenAtHome: number
  isSafeNow: string
  details: string
}

type DenounceCase = {
  case_code: string
  status: string
  priority: DenouncePriority
  form_data: DenounceFormData
  created_at: string
  updated_at: string
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

function isNullableString(value: unknown): value is string | null {
  return value === null || typeof value === 'string'
}

function isStringList(value: unknown): value is string[] {
  return Array.isArray(value) && value.every((item) => typeof item === 'string')
}

function isDenouncePriority(value: unknown): value is DenouncePriority {
  return DENOUNCE_PRIORITIES.some((priority) => priority === value)
}

function isDenounceFormData(value: unknown): value is DenounceFormData {
  return (
    isRecord(value) &&
    typeof value.identification === 'string' &&
    isNullableString(value.documentType) &&
    isNullableString(value.documentNumber) &&
    isNullableString(value.name) &&
    typeof value.age === 'number' &&
    typeof value.state === 'string' &&
    typeof value.municipality === 'string' &&
    isNullableString(value.parish) &&
    isNullableString(value.reference) &&
    typeof value.phone === 'string' &&
    isNullableString(value.email) &&
    (value.safeToCall === null || typeof value.safeToCall === 'boolean') &&
    (value.safeWhatsapp === null || typeof value.safeWhatsapp === 'boolean') &&
    isStringList(value.safeTimes) &&
    isStringList(value.situations) &&
    typeof value.relationship === 'string' &&
    typeof value.knowsAggressor === 'string' &&
    isNullableString(value.aggressorName) &&
    typeof value.livesTogether === 'string' &&
    typeof value.weaponsOrThreats === 'string' &&
    typeof value.childrenAtHome === 'number' &&
    typeof value.isSafeNow === 'string' &&
    typeof value.details === 'string'
  )
}

function isDenounceCase(value: unknown): value is DenounceCase {
  return (
    isRecord(value) &&
    typeof value.case_code === 'string' &&
    typeof value.status === 'string' &&
    isDenouncePriority(value.priority) &&
    isDenounceFormData(value.form_data) &&
    typeof value.created_at === 'string' &&
    typeof value.updated_at === 'string'
  )
}

function formatDate(value: string) {
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return 'Fecha no disponible'

  return new Intl.DateTimeFormat('es-VE', {
    dateStyle: 'medium',
    timeStyle: 'short',
  }).format(date)
}

function displayValue(value: string | null | undefined) {
  return value?.trim() || 'No indicado'
}

function DetailField({ label, value }: { label: string; value: string }) {
  return (
    <div className="space-y-1">
      <dt className="text-sm text-muted-foreground">{label}</dt>
      <dd className="wrap-break-word font-medium">{value}</dd>
    </div>
  )
}

function statusBadgeClass(status: string) {
  if (status === 'Atendido') {
    return 'border-emerald-200 bg-emerald-50 text-emerald-800 dark:border-emerald-900 dark:bg-emerald-950 dark:text-emerald-100'
  }
  if (status === 'En proceso') {
    return 'border-sky-200 bg-sky-50 text-sky-800 dark:border-sky-900 dark:bg-sky-950 dark:text-sky-100'
  }
  return 'border-amber-200 bg-amber-50 text-amber-800 dark:border-amber-900 dark:bg-amber-950 dark:text-amber-100'
}

function priorityBadgeClass(priority: DenouncePriority) {
  if (priority === 'Alta') {
    return 'border-red-200 bg-red-50 text-red-800 dark:border-red-900 dark:bg-red-950 dark:text-red-100'
  }
  if (priority === 'Baja') {
    return 'border-slate-200 bg-slate-50 text-slate-700 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-200'
  }
  return 'border-amber-200 bg-amber-50 text-amber-800 dark:border-amber-900 dark:bg-amber-950 dark:text-amber-100'
}

export default function DenounceList() {
  const [denounces, setDenounces] = useState<DenounceCase[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [message, setMessage] = useState('')
  const [search, setSearch] = useState('')
  const [statusFilter, setStatusFilter] = useState('Todas')
  const [page, setPage] = useState(1)
  const [selectedCaseCode, setSelectedCaseCode] = useState<string | null>(null)
  const [updatingCaseCode, setUpdatingCaseCode] = useState<string | null>(null)

  useEffect(() => {
    const fetchDenounces = async () => {
      try {
        const response = await fetch('/api/denounce/manage')
        const payload: unknown = await response.json()

        if (!response.ok) {
          const errorMessage =
            isRecord(payload) && typeof payload.error === 'string'
              ? payload.error
              : 'No se pudieron cargar las denuncias.'
          throw new Error(errorMessage)
        }

        if (
          !isRecord(payload) ||
          !Array.isArray(payload.data) ||
          !payload.data.every(isDenounceCase)
        ) {
          throw new Error('El servicio devolvió una lista de denuncias inválida.')
        }

        setDenounces(payload.data)
      } catch (fetchError) {
        console.error(fetchError)
        setError(
          fetchError instanceof Error
            ? fetchError.message
            : 'No se pudieron cargar las denuncias. Intenta de nuevo más tarde.',
        )
      } finally {
        setLoading(false)
      }
    }

    void fetchDenounces()
  }, [])

  const availableStatuses = useMemo(
    () => [...new Set([...DENOUNCE_STATUSES, ...denounces.map((item) => item.status)])],
    [denounces],
  )

  const filteredDenounces = useMemo(() => {
    const query = search.trim().toLowerCase()

    return denounces.filter((item) => {
      const matchesStatus = statusFilter === 'Todas' || item.status === statusFilter
      const matchesSearch =
        !query ||
        [
          item.case_code,
          item.form_data.name ?? '',
          item.form_data.phone,
          item.form_data.state,
          item.form_data.municipality,
        ]
          .join(' ')
          .toLowerCase()
          .includes(query)

      return matchesStatus && matchesSearch
    })
  }, [denounces, search, statusFilter])

  const statusCounts = useMemo(
    () => ({
      'En espera': denounces.filter((item) => item.status === 'En espera').length,
      'En proceso': denounces.filter((item) => item.status === 'En proceso').length,
      Atendido: denounces.filter((item) => item.status === 'Atendido').length,
    }),
    [denounces],
  )

  const pageCount = Math.max(1, Math.ceil(filteredDenounces.length / PAGE_SIZE))
  const currentPage = Math.min(page, pageCount)
  const currentItems = filteredDenounces.slice((currentPage - 1) * PAGE_SIZE, currentPage * PAGE_SIZE)
  const selectedCase = denounces.find((item) => item.case_code === selectedCaseCode) ?? null

  const handleStatusChange = async (item: DenounceCase, status: DenounceStatus) => {
    setUpdatingCaseCode(item.case_code)
    setError(null)
    setMessage('')

    try {
      const response = await fetch(`/api/denounce/manage/${item.case_code}/status`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ status }),
      })
      const payload: unknown = await response.json()

      if (!response.ok) {
        const errorMessage =
          isRecord(payload) && typeof payload.error === 'string'
            ? payload.error
            : 'No se pudo actualizar el estado del caso.'
        throw new Error(errorMessage)
      }

      const data = isRecord(payload) && isRecord(payload.data) ? payload.data : null
      const updatedAt = data?.updated_at
      if (
        data === null ||
        data.case_code !== item.case_code ||
        data.status !== status ||
        typeof updatedAt !== 'string'
      ) {
        throw new Error('El servicio devolvió una respuesta que no pudimos confirmar.')
      }

      setDenounces((current) =>
        current.map((denounce) =>
          denounce.case_code === item.case_code
            ? { ...denounce, status, updated_at: updatedAt }
            : denounce,
        ),
      )
      setMessage(`El caso ${item.case_code} ahora está “${status}”.`)
    } catch (updateError) {
      console.error(updateError)
      setError(
        updateError instanceof Error
          ? updateError.message
          : 'No se pudo actualizar el estado del caso. Intenta de nuevo más tarde.',
      )
    } finally {
      setUpdatingCaseCode(null)
    }
  }

  return (
    <>
      <section className="mb-6 bg-linear-to-br from-violet-100 via-white to-violet-100/50 px-4 py-6 dark:from-violet-950/80 dark:via-black dark:to-violet-950/30">
        <div className="container mx-auto max-w-4xl text-center">
          <Badge
            variant="outline"
            className="mb-4 bg-violet-100 text-violet-700 dark:bg-violet-900 dark:text-violet-50"
          >
            Administración
          </Badge>
          <h1 className="mb-3 text-3xl font-bold md:text-4xl">Gestión de denuncias</h1>
          <p className="text-lg text-muted-foreground">
            Consulta los registros y actualiza únicamente el estado de atención.
          </p>
        </div>
      </section>

      <section className="container mx-auto space-y-5 px-4">
        <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
          <Card>
            <CardContent className="py-4">
              <p className="text-sm text-muted-foreground">Total de casos</p>
              <p className="mt-1 text-2xl font-bold text-violet-600">{denounces.length}</p>
            </CardContent>
          </Card>
          {DENOUNCE_STATUSES.map((status) => (
            <Card key={status}>
              <CardContent className="py-4">
                <p className="text-sm text-muted-foreground">{status}</p>
                <p className="mt-1 text-2xl font-bold">{statusCounts[status]}</p>
              </CardContent>
            </Card>
          ))}
        </div>

        <Card>
          <CardContent className="flex flex-col gap-4 py-4 sm:flex-row sm:items-end">
            <label className="flex-1 space-y-2 text-sm font-medium">
              Buscar
              <span className="relative block">
                <Search className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-muted-foreground" />
                <Input
                  value={search}
                  onChange={(event) => {
                    setSearch(event.target.value)
                    setPage(1)
                  }}
                  placeholder="Código, nombre, teléfono o ubicación"
                  aria-label="Buscar denuncias"
                  className="pl-9"
                />
              </span>
            </label>
            <label className="space-y-2 text-sm font-medium">
              Estado
              <Select
                value={statusFilter}
                onValueChange={(value) => {
                  setStatusFilter(value)
                  setPage(1)
                }}
              >
                <SelectTrigger aria-label="Filtrar por estado" className="w-full sm:w-48">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="Todas">Todos los estados</SelectItem>
                  {availableStatuses.map((status) => (
                    <SelectItem key={status} value={status}>{status}</SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </label>
            <Button
              variant="outline"
              onClick={() => {
                setSearch('')
                setStatusFilter('Todas')
                setPage(1)
              }}
              disabled={!search && statusFilter === 'Todas'}
            >
              Limpiar
            </Button>
          </CardContent>
        </Card>

        <div className="flex flex-wrap items-center justify-between gap-2 text-sm text-muted-foreground">
          <p>{filteredDenounces.length} resultado{filteredDenounces.length !== 1 ? 's' : ''}</p>
          <p>Los datos personales solo se muestran en la consulta del caso.</p>
        </div>

        {message && (
          <div
            role="status"
            className="rounded-3xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-700"
          >
            {message}
          </div>
        )}
        {error && denounces.length > 0 && (
          <Card>
            <CardContent className="py-5 text-center text-foreground" role="alert">
              {error}
            </CardContent>
          </Card>
        )}

        {loading ? (
          <Card><CardContent className="py-10 text-center">Cargando denuncias...</CardContent></Card>
        ) : error && denounces.length === 0 ? (
          <Card><CardContent className="py-10 text-center" role="alert">{error}</CardContent></Card>
        ) : denounces.length === 0 ? (
          <Card><CardContent className="py-10 text-center">Aún no hay denuncias registradas.</CardContent></Card>
        ) : filteredDenounces.length === 0 ? (
          <Card><CardContent className="py-10 text-center">No se encontraron denuncias.</CardContent></Card>
        ) : (
          <Card className="shadow-sm">
            <CardContent className="overflow-x-auto p-0">
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead className="min-w-40">Código</TableHead>
                    <TableHead className="min-w-36">Fecha</TableHead>
                    <TableHead className="min-w-40">Persona</TableHead>
                    <TableHead className="min-w-48">Ubicación</TableHead>
                    <TableHead className="min-w-32">Prioridad</TableHead>
                    <TableHead className="min-w-40">Estado</TableHead>
                    <TableHead><span className="sr-only">Consultar</span></TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {currentItems.map((item) => (
                    <TableRow key={item.case_code}>
                      <TableCell className="font-mono font-semibold">{item.case_code}</TableCell>
                      <TableCell>{formatDate(item.created_at)}</TableCell>
                      <TableCell>
                        {item.form_data.identification === 'anonimo'
                          ? 'Anónima'
                          : displayValue(item.form_data.name)}
                      </TableCell>
                      <TableCell className="whitespace-normal">
                        {item.form_data.municipality}, {item.form_data.state}
                      </TableCell>
                      <TableCell>
                        <Badge variant="outline" className={priorityBadgeClass(item.priority)}>
                          {item.priority}
                        </Badge>
                      </TableCell>
                      <TableCell>
                        <Select
                          value={item.status}
                          onValueChange={(value) => {
                            const nextStatus = DENOUNCE_STATUSES.find((status) => status === value)
                            if (nextStatus) void handleStatusChange(item, nextStatus)
                          }}
                          disabled={updatingCaseCode !== null}
                        >
                          <SelectTrigger aria-label={`Cambiar estado del caso ${item.case_code}`}>
                            <SelectValue />
                          </SelectTrigger>
                          <SelectContent>
                            {!DENOUNCE_STATUSES.some((status) => status === item.status) && (
                              <SelectItem value={item.status} disabled>{item.status} (actual)</SelectItem>
                            )}
                            {DENOUNCE_STATUSES.map((status) => (
                              <SelectItem key={status} value={status}>{status}</SelectItem>
                            ))}
                          </SelectContent>
                        </Select>
                        {updatingCaseCode === item.case_code && (
                          <span className="mt-1 block text-xs text-muted-foreground">Actualizando...</span>
                        )}
                      </TableCell>
                      <TableCell className="text-right">
                        <Button
                          type="button"
                          variant="outline"
                          size="sm"
                          onClick={() => setSelectedCaseCode(item.case_code)}
                          aria-label={`Consultar denuncia ${item.case_code}`}
                        >
                          <Eye aria-hidden="true" className="mr-2 size-4" />
                          Consultar
                        </Button>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </CardContent>
            <div className="flex flex-col gap-3 border-t bg-muted/50 px-4 py-3 sm:flex-row sm:items-center sm:justify-between">
              <p className="text-sm text-muted-foreground">
                Mostrando {currentItems.length} de {filteredDenounces.length} resultados
              </p>
              <div className="flex items-center gap-2">
                <Button
                  variant="outline"
                  size="sm"
                  disabled={currentPage <= 1}
                  onClick={() => setPage(currentPage - 1)}
                >
                  Anterior
                </Button>
                <span className="text-sm text-muted-foreground">
                  Página {currentPage} de {pageCount}
                </span>
                <Button
                  variant="outline"
                  size="sm"
                  disabled={currentPage >= pageCount}
                  onClick={() => setPage(currentPage + 1)}
                >
                  Siguiente
                </Button>
              </div>
            </div>
          </Card>
        )}

        {selectedCase && (
          <Card className="border-violet-200 shadow-sm dark:border-violet-900">
            <div className="flex flex-col gap-3 border-b p-5 sm:flex-row sm:items-center sm:justify-between">
              <div>
                <h2 className="text-xl font-semibold">Detalle de la denuncia</h2>
                <p className="mt-1 font-mono text-sm text-muted-foreground">{selectedCase.case_code}</p>
              </div>
              <div className="flex items-center gap-3">
                <Badge variant="outline" className={statusBadgeClass(selectedCase.status)}>
                  {selectedCase.status}
                </Badge>
                <Button variant="outline" size="sm" onClick={() => setSelectedCaseCode(null)}>
                  Cerrar detalle
                </Button>
              </div>
            </div>
            <CardContent className="space-y-6 py-5">
              <section className="space-y-3">
                <h3 className="font-semibold">Datos de la persona</h3>
                <dl className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                  <DetailField
                    label="Identificación"
                    value={
                      selectedCase.form_data.identification === 'anonimo'
                        ? 'Anónima'
                        : selectedCase.form_data.identification === 'sin-cedula'
                          ? 'Sin cédula'
                          : 'Con datos'
                    }
                  />
                  <DetailField label="Nombre o apodo" value={displayValue(selectedCase.form_data.name)} />
                  <DetailField label="Edad" value={String(selectedCase.form_data.age)} />
                  <DetailField
                    label="Documento"
                    value={
                      selectedCase.form_data.documentNumber
                        ? `${selectedCase.form_data.documentType ?? ''}-${selectedCase.form_data.documentNumber}`
                        : 'No indicado'
                    }
                  />
                  <DetailField label="Teléfono" value={selectedCase.form_data.phone} />
                  <DetailField label="Correo" value={displayValue(selectedCase.form_data.email)} />
                </dl>
              </section>

              <section className="space-y-3 border-t pt-5">
                <h3 className="font-semibold">Ubicación y contacto seguro</h3>
                <dl className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                  <DetailField label="Estado" value={selectedCase.form_data.state} />
                  <DetailField label="Municipio" value={selectedCase.form_data.municipality} />
                  <DetailField label="Parroquia" value={displayValue(selectedCase.form_data.parish)} />
                  <DetailField label="Referencia" value={displayValue(selectedCase.form_data.reference)} />
                  <DetailField
                    label="¿Es seguro llamar?"
                    value={
                      selectedCase.form_data.safeToCall === null
                        ? 'No indicado'
                        : selectedCase.form_data.safeToCall
                          ? 'Sí'
                          : 'No'
                    }
                  />
                  <DetailField
                    label="¿Es seguro escribir por WhatsApp?"
                    value={
                      selectedCase.form_data.safeWhatsapp === null
                        ? 'No indicado'
                        : selectedCase.form_data.safeWhatsapp
                          ? 'Sí'
                          : 'No'
                    }
                  />
                  <DetailField
                    label="Horario seguro"
                    value={selectedCase.form_data.safeTimes.join(', ') || 'No indicado'}
                  />
                </dl>
              </section>

              <section className="space-y-3 border-t pt-5">
                <h3 className="font-semibold">Situación reportada</h3>
                <dl className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                  <DetailField
                    label="Situaciones"
                    value={selectedCase.form_data.situations.join(', ') || 'No indicado'}
                  />
                  <DetailField label="Relación con la persona" value={selectedCase.form_data.relationship} />
                  <DetailField label="¿Conoce a la persona?" value={selectedCase.form_data.knowsAggressor} />
                  <DetailField
                    label="Nombre o apodo de la persona"
                    value={displayValue(selectedCase.form_data.aggressorName)}
                  />
                  <DetailField label="¿Viven juntos?" value={selectedCase.form_data.livesTogether} />
                  <DetailField label="Armas o amenazas" value={selectedCase.form_data.weaponsOrThreats} />
                  <DetailField
                    label="Niños, niñas o adolescentes en el hogar"
                    value={String(selectedCase.form_data.childrenAtHome)}
                  />
                  <DetailField label="Seguridad actual" value={selectedCase.form_data.isSafeNow} />
                </dl>
                <div className="space-y-1">
                  <h4 className="text-sm text-muted-foreground">Relato o ayuda solicitada</h4>
                  <p className="whitespace-pre-wrap rounded-lg bg-muted/50 p-4 text-sm">
                    {selectedCase.form_data.details}
                  </p>
                </div>
              </section>

              <p className="border-t pt-4 text-sm text-muted-foreground">
                Registrado: {formatDate(selectedCase.created_at)} · Última actualización:{' '}
                {formatDate(selectedCase.updated_at)}
              </p>
            </CardContent>
          </Card>
        )}
      </section>
    </>
  )
}