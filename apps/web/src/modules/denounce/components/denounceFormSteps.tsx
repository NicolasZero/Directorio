import type { ReactNode } from 'react'
import { AlertCircle, Flag, ShieldAlert, Plus } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Card, CardContent } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { Switch } from '@/components/ui/switch'
import { Textarea } from '@/components/ui/textarea'
import type { useLocations } from '@/modules/directory/hooks/useLocations'
import type { DenounceFormData } from '@/modules/denounce/types/denounce'
import { Checkbox } from '@/components/ui/checkbox'
import { cn } from '@/lib/utils'

type LocationData = Pick<
    ReturnType<typeof useLocations>,
    'listStates' | 'listMunicipalities' | 'listParishes' | 'loadingLocation' | 'error'
>

type UpdateForm = <K extends keyof DenounceFormData>(
    key: K,
    value: DenounceFormData[K],
) => void

type DenounceFormStepsProps = {
    step: number
    form: DenounceFormData
    updateForm: UpdateForm
    updateIdentification: (identification: DenounceFormData['identification']) => void
    updateKnowsAggressor: (knowsAggressor: string) => void
    addSupportRequest: (text: string) => void
    submitError: string
    locations: LocationData
}

const situations = [
    'Violencia física',
    'Violencia psicológica',
    'Violencia en redes sociales',
    'Violencia sexual',
    'Violencia económica',
    'Acoso o persecución',
    'Amenaza de muerte o daño',
    'Daño a través de mis hijos',
]

const supportRequests = [
    { label: 'Medidas de protección', text: 'Solicito medidas de protección urgentes.' },
    { label: 'Apoyo psicológico', text: 'Requiero orientación y apoyo psicológico.' },
    { label: 'Asesoría legal', text: 'Necesito asistencia y representación legal gratuita.' },
    { label: 'No puedo salir', text: 'El agresor no me deja salir ni comunicarme.' },
]

const radioClass =
    'flex min-h-12 cursor-pointer items-center gap-3 rounded-xl border border-border border-b-4 bg-background px-4 py-3 text-left text-base transition-colors hover:border-primary/50 has-[:checked]:border-primary has-[:checked]:bg-primary/5 focus-within:ring-2 focus-within:ring-ring'

const stateFlagFiles: Record<string, string> = {
    amazonas: 'amazonas.jpg',
    anzoategui: 'anzoategui.jpg',
    apure: 'apure.jpg',
    aragua: 'aragua.jpg',
    barinas: 'barinas.jpg',
    bolivar: 'bolivar.jpg',
    carabobo: 'carabobo.jpg',
    caracas: 'distritocapital.jpg',
    cojedes: 'cojedes.jpg',
    'delta amacuro': 'deltaamacuro.jpg',
    'distrito capital': 'distritocapital.jpg',
    falcon: 'falcon.jpg',
    guarico: 'guarico.jpg',
    lara: 'lara.jpg',
    'la guaira': 'laguaira.jpg',
    'la guaira (vargas)': 'laguaira.jpg',
    merida: 'merida.jpg',
    miranda: 'miranda.jpg',
    monagas: 'monagas.jpg',
    'nueva esparta': 'nuevaesparta.jpg',
    portuguesa: 'portuguesa.jpg',
    sucre: 'sucre.jpg',
    tachira: 'tachira.jpg',
    trujillo: 'trujillo.jpg',
    yaracuy: 'yaracuy.jpg',
    zulia: 'zulia.jpg',
}

const stateDisplayNames: Record<string, string> = {
    anzoategui: 'Anzoátegui',
    bolivar: 'Bolívar',
    falcon: 'Falcón',
    guarico: 'Guárico',
    merida: 'Mérida',
    tachira: 'Táchira',
}

function normalizeStateName(state: string) {
    return state
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '')
        .trim()
        .replace(/\s+/g, ' ')
        .toLowerCase()
}

function formatStateName(state: string) {
    const normalizedName = normalizeStateName(state)
    if (stateDisplayNames[normalizedName]) return stateDisplayNames[normalizedName]

    return state.toLocaleLowerCase('es-VE').replace(/(^|[\s(])(\p{L})/gu, (_, prefix, letter: string) =>
        `${prefix}${letter.toLocaleUpperCase('es-VE')}`,
    )
}

function ChoiceGroup({
    name,
    options,
    value,
    onChange,
    className,
}: {
    name: string
    options: string[]
    value: string
    onChange: (value: string) => void
    className?: string
}) {
    return (
        <div className={cn("grid gap-3 sm:grid-cols-2 md:grid-cols-3", className)}>
            {options.map((option) => (
                <label key={option} className={radioClass}>
                    <input
                        className="size-5 accent-primary peer sr-only"
                        type="radio"
                        name={name}
                        value={option}
                        checked={value === option}
                        onChange={() => onChange(option)}
                    />
                    <span>{option}</span>
                </label>
            ))}
        </div>
    )
}

function StateChoiceGroup({
    name,
    options,
    value,
    onChange,
}: {
    name: string
    options: string[]
    value: string
    onChange: (value: string) => void
}) {
    return (
        <div className="grid grid-cols-2 gap-3 min-[420px]:grid-cols-3 sm:grid-cols-4 lg:grid-cols-5">
            {options.map((option) => {
                const displayName = formatStateName(option)
                const flagFile = stateFlagFiles[normalizeStateName(option)]

                if (displayName == "Sin Especificar") return

                return (
                    <label
                        key={option}
                        className="flex cursor-pointer flex-col items-center gap-2 rounded-xl border border-border border-b-4 bg-background p-2 text-center transition-colors hover:border-primary/50 has-checked:border-primary has-checked:bg-primary/5 has-checked:ring-1 has-checked:ring-primary has-focus-visible:ring-2 has-focus-visible:ring-ring"
                    >
                        <input
                            className="peer sr-only"
                            type="radio"
                            name={name}
                            value={option}
                            checked={value === option}
                            onChange={() => onChange(option)}
                        />
                        {flagFile ? (
                            <img
                                src={`/banderas/${flagFile}`}
                                alt=""
                                className="aspect-3/2 w-full rounded-md object-cover"
                                loading="lazy"
                            />
                        ) : (
                            <span className="flex aspect-3/2 w-full flex-col items-center justify-center gap-1 rounded-md bg-muted text-xs text-muted-foreground">
                                <Flag aria-hidden="true" className="size-6" />
                                Bandera no disponible
                            </span>
                        )}
                        <span className="text-xs font-medium leading-tight sm:text-sm">{displayName}</span>
                    </label>
                )
            })}
        </div>
    )
}

function CheckGroup({
    name,
    options,
    value,
    onChange,
    className,
}: {
    name: string
    options: string[]
    value: string[]
    onChange: (value: string[]) => void
    className?: string
}) {
    const toggleOption = (option: string) => {
        onChange(value.includes(option) ? value.filter((item) => item !== option) : [...value, option])
    }

    return (
        <div className={cn("grid gap-3 sm:grid-cols-2 md:grid-cols-3", className)}>
            {options.map((option) => (
                <label key={option} className={radioClass}>
                    <Checkbox
                        className="size-5 accent-primary"
                        name={name}
                        value={option}
                        checked={value.includes(option)}
                        onCheckedChange={() => toggleOption(option)}
                    />
                    <span>{option}</span>
                </label>
            ))}
        </div>
    )
}

function Field({
    label,
    htmlFor,
    hint,
    children,
}: {
    label: string
    htmlFor?: string
    hint?: string
    children: ReactNode
}) {
    return (
        <div className="space-y-2">
            <label htmlFor={htmlFor} className="block text-base font-semibold">
                {label}
            </label>
            {hint && <p className="text-sm text-muted-foreground">{hint}</p>}
            {children}
        </div>
    )
}

export function DenounceFormSteps(props: DenounceFormStepsProps) {
    switch (props.step) {
        case 0:
            return <IdentificationStep {...props} />
        case 1:
            return <LocationStep {...props} />
        case 2:
            return <ContactStep {...props} />
        case 3:
            return <SituationStep {...props} />
        case 4:
            return <SafetyStep {...props} />
        case 5:
            return <DetailsStep {...props} />
        default:
            return null
    }
}

function IdentificationStep({ form, updateForm, updateIdentification }: DenounceFormStepsProps) {
    const isUnderage = /^\d+$/.test(form.age) && Number(form.age) < 17 && Number(form.age) > 9

    return (
        <div className="space-y-6">
            <fieldset className="space-y-3">
                <legend className="mb-3 text-base font-semibold">¿Cómo prefieres identificarte?</legend>
                <ChoiceGroup
                    name="identification"
                    options={['Dar mis datos', 'No tengo cédula', 'Prefiero no decir']}
                    value={
                        form.identification === 'datos'
                            ? 'Dar mis datos'
                            : form.identification === 'sin-cedula'
                                ? 'No tengo cédula'
                                : form.identification === 'anonimo'
                                    ? 'Prefiero no decir'
                                    : ''
                    }
                    onChange={(value) =>
                        updateIdentification(
                            value === 'Dar mis datos'
                                ? 'datos'
                                : value === 'No tengo cédula'
                                    ? 'sin-cedula'
                                    : 'anonimo',
                        )
                    }
                />
            </fieldset>

            {form.identification === 'datos' && (
                <Field label="Documento de identidad" htmlFor="documentNumber">
                    <div className="flex gap-3">
                        <Select
                            value={form.documentType}
                            onValueChange={(value) => updateForm('documentType', value as 'V' | 'E')}
                        >
                            <SelectTrigger aria-label="Tipo de documento" className="h-12">
                                <SelectValue />
                            </SelectTrigger>
                            <SelectContent>
                                <SelectItem value="V">V</SelectItem>
                                <SelectItem value="E">E</SelectItem>
                            </SelectContent>
                        </Select>
                        <Input
                            id="documentNumber"
                            type="number"
                            min={1}
                            step={1}
                            inputMode="numeric"
                            autoComplete="off"
                            placeholder="Número de cédula"
                            value={form.documentNumber}
                            onChange={(event) => updateForm('documentNumber', event.target.value)}
                            className="h-12"
                        />
                    </div>
                </Field>
            )}

            {form.identification !== '' && form.identification !== 'anonimo' && (
                <Field label="Dinos tu nombre y apellido (o un apodo)" htmlFor="name">
                    <Input
                        id="name"
                        autoComplete="name"
                        placeholder="Tu nombre o apodo"
                        value={form.name}
                        onChange={(event) => updateForm('name', event.target.value)}
                        className="h-12"
                    />
                </Field>
            )}

            <div className={isUnderage ? 'grid gap-4 sm:grid-cols-2 sm:items-end' : undefined}>
                <Field label="¿Qué edad tienes?" htmlFor="age">
                    <Input
                        id="age"
                        type="number"
                        min={10}
                        max={120}
                        inputMode="numeric"
                        placeholder="Ej.: 25"
                        value={form.age}
                        onChange={(event) => updateForm('age', event.target.value)}
                        className="h-12 max-w-xs"
                    />
                </Field>
                {isUnderage && (
                    <Card className="border-amber-300 bg-amber-50 text-amber-950 dark:border-amber-900 dark:bg-amber-950 dark:text-amber-100">
                        <CardContent className="flex items-start gap-3 p-4">
                            <ShieldAlert aria-hidden="true" className="mt-0.5 size-5 shrink-0" />
                            <div>
                                <p className="font-semibold">Prioritaria NNA / LOPNNA</p>
                                <p className="mt-1 text-sm">
                                    Atención con máxima protección para niñas y adolescentes.
                                </p>
                            </div>
                        </CardContent>
                    </Card>
                )}
            </div>
        </div>
    )
}

function LocationStep({ form, updateForm, locations }: DenounceFormStepsProps) {
    const { listStates, listMunicipalities, listParishes, loadingLocation, error: locationError } = locations

    return (
        <div className="space-y-6">
            {locationError && (
                <p role="alert" className="rounded-xl border border-destructive/30 p-4 text-sm">
                    {locationError}
                </p>
            )}
            <fieldset className="space-y-3">
                <legend className="mb-3 text-base font-semibold">Estado</legend>
                {loadingLocation ? (
                    <p className="text-sm text-muted-foreground">Cargando estados...</p>
                ) : (
                    <StateChoiceGroup
                        name="state"
                        options={listStates}
                        value={form.state}
                        onChange={(state) => {
                            updateForm('state', state)
                            updateForm('municipality', '')
                            updateForm('parish', '')
                        }}
                    />
                )}
            </fieldset>
            <div className='grid grid-cols-2 gap-3'>

                {form.state && (
                    <fieldset className="space-y-3">
                        <legend className="mb-3 text-base font-semibold">Municipio</legend>
                        <Select
                            value={form.municipality}
                            onValueChange={(municipality) => {
                                updateForm('municipality', municipality)
                                updateForm('parish', '')
                            }}
                        >
                            <SelectTrigger aria-label="Municipio" className="h-12 w-full">
                                <SelectValue placeholder="Selecciona un municipio" />
                            </SelectTrigger>
                            <SelectContent>
                                {(listMunicipalities[form.state] || []).map((municipality) => (
                                    <SelectItem key={municipality} value={municipality}>
                                        {municipality}
                                    </SelectItem>
                                ))}
                            </SelectContent>
                        </Select>
                    </fieldset>
                )}
                {form.municipality && (
                    <fieldset className="space-y-3">
                        <legend className="mb-3 text-base font-semibold">Parroquia (opcional)</legend>
                        {listParishes[form.state]?.[form.municipality]?.length ? (
                            <Select
                                value={form.parish}
                                onValueChange={(parish) => updateForm('parish', parish)}
                            >
                                <SelectTrigger aria-label="Parroquia (opcional)" className="h-12 w-full">
                                    <SelectValue placeholder="Selecciona una parroquia (opcional)" />
                                </SelectTrigger>
                                <SelectContent>
                                    {listParishes[form.state][form.municipality].map((parish) => (
                                        <SelectItem key={parish} value={parish}>
                                            {parish}
                                        </SelectItem>
                                    ))}
                                </SelectContent>
                            </Select>
                        ) : (
                            <p role="status" className="text-sm text-muted-foreground">
                                No hay parroquias registradas para este municipio.
                            </p>
                        )}
                        <p className="text-sm text-muted-foreground">
                            Si no la sabes, puedes dejar este espacio sin seleccionar.
                        </p>
                    </fieldset>
                )}
            </div>
            <Field label="Comunidad o punto de referencia (opcional)" htmlFor="reference">
                <Input
                    id="reference"
                    placeholder="Ej.: sector, calle o punto de referencia"
                    value={form.reference}
                    onChange={(event) => updateForm('reference', event.target.value)}
                    className="h-12"
                />
            </Field>
        </div>
    )
}

function ContactStep({ form, updateForm }: DenounceFormStepsProps) {
    return (
        <div className="grid grid-cols-2 gap-4">
            <Field label="¿Cuál es tu número de teléfono?" htmlFor="phone">
                <Input
                    id="phone"
                    type="tel"
                    autoComplete="tel"
                    placeholder="Ej.: 0412 123 4567"
                    value={form.phone}
                    onChange={(event) => updateForm('phone', event.target.value)}
                    className="h-12"
                />
            </Field>
            <Field label="¿Cuál es tu correo? (opcional)" htmlFor="email">
                <Input
                    id="email"
                    type="email"
                    autoComplete="email"
                    placeholder="Ej.: nombre@correo.com"
                    value={form.email}
                    onChange={(event) => updateForm('email', event.target.value)}
                    className="h-12"
                />
            </Field>
            <fieldset>
                <legend className="text-base font-semibold">¿Es seguro llamarte por teléfono?</legend>
                <div className="flex min-h-12 items-center justify-start gap-4">
                    <span id="safeToCallStatus" className="text-primary">
                        {form.safeToCall === null ? 'Sin responder' : form.safeToCall ? 'Sí' : 'No'}
                    </span>
                    <Switch
                        aria-label="¿Es seguro llamarte por teléfono?"
                        aria-describedby="safeToCallStatus"
                        checked={form.safeToCall === true}
                        onCheckedChange={(checked) => updateForm('safeToCall', checked)}
                    />
                </div>
                <span className='text-sm text-muted-foreground'>
                    Desactívalo si la persona agresora revisa tus llamadas.
                </span>
            </fieldset>
            <fieldset>
                <legend className="text-base font-semibold">¿Es seguro escribirte por WhatsApp?</legend>
                <div className="flex min-h-12 items-center justify-start gap-4">
                    <span id="safeWhatsappStatus" className="text-primary">
                        {form.safeWhatsapp === null ? 'Sin responder' : form.safeWhatsapp ? 'Sí' : 'No'}
                    </span>
                    <Switch
                        aria-label="¿Es seguro escribirte por WhatsApp?"
                        aria-describedby="safeWhatsappStatus"
                        checked={form.safeWhatsapp === true}
                        onCheckedChange={(checked) => updateForm('safeWhatsapp', checked)}
                    />
                </div>
                <span className='text-sm text-muted-foreground'>
                    Nos comunicaremos discretamente por mensaje de texto.
                </span>
            </fieldset>
            <fieldset className="space-y-3 col-span-full">
                <legend className="mb-3 text-base font-semibold">¿En qué momento del día es más seguro contactarte?</legend>
                <CheckGroup
                    name="safeTimes"
                    options={['En las mañanas', 'En las tardes', 'En las noches']}
                    value={form.safeTimes}
                    onChange={(value) => updateForm('safeTimes', value)}
                />
            </fieldset>
        </div>
    )
}

function SituationStep({ form, updateForm }: DenounceFormStepsProps) {
    return (
        <fieldset className="space-y-3">
            <legend className="mb-3 text-base font-semibold">
                Marca todas las opciones que se parezcan a lo que estás viviendo.
            </legend>
            <CheckGroup
                name="situations"
                options={situations}
                value={form.situations}
                className='md:grid-cols-2'
                onChange={(value) => updateForm('situations', value)}
            />
        </fieldset>
    )
}

function SafetyStep({ form, updateForm, updateKnowsAggressor }: DenounceFormStepsProps) {
    return (
        <div className="space-y-6">
            <fieldset className="space-y-3">
                <legend className="mb-3 text-base font-semibold">¿Qué relación tiene esa persona contigo?</legend>
                <ChoiceGroup
                    name="relationship"
                    options={['Pareja actual', 'Expareja', 'Familiar', 'Vecino', 'Laboral o docente', 'No la conozco / otra']}
                    value={form.relationship}
                    onChange={(value) => updateForm('relationship', value)}
                />
            </fieldset>
            <fieldset className="space-y-3">
                <legend className="mb-3 text-base font-semibold">¿Conoces el nombre o apodo de esa persona?</legend>
                <ChoiceGroup
                    name="knowsAggressor"
                    options={['Sí, lo conozco', 'No lo conozco', 'No puedo decir']}
                    value={form.knowsAggressor}
                    onChange={updateKnowsAggressor}
                />
            </fieldset>
            {form.knowsAggressor === 'Sí, lo conozco' && (
                <Field label="¿Cuál es su nombre o apodo?" htmlFor="aggressorName">
                    <Input
                        id="aggressorName"
                        placeholder="Nombre o apodo"
                        value={form.aggressorName}
                        onChange={(event) => updateForm('aggressorName', event.target.value)}
                        className="h-12"
                    />
                </Field>
            )}
            <fieldset className="space-y-3">
                <legend className="mb-3 text-base font-semibold">¿Viven en la misma casa?</legend>
                <ChoiceGroup
                    name="livesTogether"
                    className='md:grid-cols-2'
                    options={['Sí, vivimos juntos', 'No vivimos juntos']}
                    value={form.livesTogether}
                    onChange={(value) => updateForm('livesTogether', value)}
                />
            </fieldset>
            <fieldset className="space-y-3">
                <legend className="mb-3 text-base font-semibold">
                    ¿Tiene armas o te ha amenazado con hacerte daño?
                </legend>
                <ChoiceGroup
                    name="weaponsOrThreats"
                    className='md:grid-cols-2'
                    options={['Sí, tiene armas o me ha amenazado', 'No tiene armas']}
                    value={form.weaponsOrThreats}
                    onChange={(value) => updateForm('weaponsOrThreats', value)}
                />
            </fieldset>
            <Field
                label="¿Cuántos niños, niñas o adolescentes viven en tu hogar?"
                htmlFor="childrenAtHome"
            >
                <Input
                    id="childrenAtHome"
                    type="number"
                    min={0}
                    inputMode="numeric"
                    placeholder="Ej.: 2"
                    value={form.childrenAtHome}
                    onChange={(event) => updateForm('childrenAtHome', event.target.value)}
                    className="h-12 max-w-xs"
                />
            </Field>
            <fieldset className="space-y-3">
                <legend className="mb-3 text-base font-semibold">¿Estás en un lugar seguro ahora?</legend>
                <ChoiceGroup
                    name="isSafeNow"
                    className='md:grid-cols-2'
                    options={['Sí, estoy a salvo', 'No, yo tengo miedo y estoy en peligro']}
                    value={form.isSafeNow}
                    onChange={(value) => updateForm('isSafeNow', value)}
                />
            </fieldset>
            {form.isSafeNow === 'Tengo miedo y estoy en peligro' && (
                <p className="rounded-xl border border-amber-300 bg-amber-50 p-4 text-sm text-amber-950">
                    Tu seguridad es lo más importante. Si puedes, ve a un lugar seguro y busca ahora a una persona adulta
                    de confianza.
                </p>
            )}
        </div>
    )
}

function DetailsStep({
    form,
    updateForm,
    addSupportRequest,
    submitError,
}: DenounceFormStepsProps) {
    return (
        <div className="space-y-5">
            <p className="text-muted-foreground">
                Puedes escribir con tus propias palabras. Comparte solo lo que te sientas listo o lista para contar.
            </p>
            <div className="flex flex-wrap gap-2">
                {supportRequests.map((request) => (
                    <Button
                        key={request.label}
                        type="button"
                        variant="outline"
                        className="h-auto min-h-10 whitespace-normal text-left"
                        onClick={() => addSupportRequest(request.text)}
                    >
                        <Plus />
                        {request.label}
                    </Button>
                ))}
            </div>
            <Field label="¿Qué ocurrió o qué ayuda necesitas?" htmlFor="details">
                <Textarea
                    id="details"
                    rows={7}
                    value={form.details}
                    onChange={(event) => updateForm('details', event.target.value)}
                    placeholder="Escribe aquí. No tienes que usar palabras especiales."
                    className="min-h-40 text-base"
                />
            </Field>
            {submitError && (
                <p role="alert" className="flex gap-2 rounded-xl border border-destructive/30 bg-destructive/5 p-4 text-sm">
                    <AlertCircle aria-hidden="true" className="size-5 shrink-0" />
                    <span>{submitError}</span>
                </p>
            )}
            <p className="text-sm text-muted-foreground">
                Al enviar, tus respuestas se mandarán al servicio de atención para crear tu caso.
            </p>
        </div>
    )
}
