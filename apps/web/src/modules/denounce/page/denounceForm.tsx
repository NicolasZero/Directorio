import { useState, type SubmitEvent } from 'react'
import { ArrowLeft, ArrowRight, CheckCircle2, LoaderCircle, ShieldCheck } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Card, CardContent } from '@/components/ui/card'
import { useLocations } from '@/modules/directory/hooks/useLocations'
import type {DenounceFormData } from '@/modules/denounce/types/denounce'
import { DenounceFormSteps } from '../components/denounceFormSteps'
import { QuickExitButton } from '../components/quickExitButton'


type FormResponse = {
    data?: {
        caseCode?: unknown
        secretKey?: unknown
    }
    error?: unknown
}

const steps = [
    { title: 'Sobre ti', question: '¿Cómo quieres identificarte?' },
    { title: 'Dónde estás', question: '¿En qué parte de Venezuela estás?' },
    { title: 'Contacto seguro', question: '¿Cómo podemos comunicarnos contigo?' },
    { title: 'Qué está pasando', question: '¿Qué tipo de situación estás viviendo?' },
    { title: 'Tu seguridad', question: 'Cuéntanos sobre la persona y tu seguridad' },
    { title: 'Lo que ocurrió', question: 'Cuéntanos lo que quieras compartir' },
]

const initialForm: DenounceFormData = {
    identification: '',
    documentType: 'V',
    documentNumber: '',
    name: '',
    age: '',
    state: '',
    municipality: '',
    parish: '',
    reference: '',
    phone: '',
    email: '',
    safeToCall: false,
    safeWhatsapp: false,
    safeTimes: [],
    situations: [],
    relationship: '',
    knowsAggressor: '',
    aggressorName: '',
    livesTogether: '',
    weaponsOrThreats: '',
    childrenAtHome: '',
    isSafeNow: '',
    details: '',
}

function isRecord(value: unknown): value is FormResponse {
    return typeof value === 'object' && value !== null
}

function createDenouncePayload(form: DenounceFormData): DenounceFormData {
    return {
        ...form,
        name: form.identification === 'anonimo' ? '' : form.name,
        documentNumber: form.identification === 'datos' ? form.documentNumber : '',
        aggressorName: form.knowsAggressor === 'Sí, lo conozco' ? form.aggressorName : '',
    }
}



export default function DenounceForm() {
    const [form, setForm] = useState(initialForm)
    const [step, setStep] = useState(0)
    const [errors, setErrors] = useState<string[]>([])
    const [submitError, setSubmitError] = useState('')
    const [isSubmitting, setIsSubmitting] = useState(false)
    const [confirmation, setConfirmation] = useState<{ caseCode: string; secretKey: string } | null>(null)
    const locations = useLocations()

    const clearFeedback = () => {
        setErrors([])
        setSubmitError('')
    }

    const updateForm = <K extends keyof DenounceFormData>(key: K, value: DenounceFormData[K]) => {
        setForm((current) => ({ ...current, [key]: value }))
        clearFeedback()
    }

    const updateIdentification = (identification: DenounceFormData['identification']) => {
        setForm((current) => ({
            ...current,
            identification,
            name: identification === 'anonimo' ? '' : current.name,
            documentNumber: identification === 'datos' ? current.documentNumber : '',
        }))
        clearFeedback()
    }

    const updateKnowsAggressor = (knowsAggressor: string) => {
        setForm((current) => ({
            ...current,
            knowsAggressor,
            aggressorName: knowsAggressor === 'Sí, lo conozco' ? current.aggressorName : '',
        }))
        clearFeedback()
    }

    const validateStep = (stepToValidate: number) => {
        const messages: string[] = []

        if (stepToValidate === 0) {
            if (!form.identification) messages.push('Elige cómo quieres identificarte.')
            if (
                form.identification === 'datos' &&
                (!/^\d+$/.test(form.documentNumber.trim()) || Number(form.documentNumber) < 1)
            ) {
                messages.push('Escribe tu número de cédula usando solo números.')
            }
            if (form.identification !== 'anonimo' && !form.name.trim()) {
                messages.push('Escribe tu nombre, apellido o un apodo.')
            }
            const age = Number(form.age)
            if (!form.age || !Number.isInteger(age) || age < 10 || age > 120) {
                messages.push('Escribe una edad válida. Este formulario es para personas de 10 años o más.')
            }
        }

        if (stepToValidate === 1) {
            if (!form.state) messages.push('Elige el estado donde estás.')
            if (!form.municipality) messages.push('Elige tu municipio.')
        }

        if (stepToValidate === 2 && !form.phone.trim()) {
            messages.push('Escribe un número de teléfono para poder contactarte.')
        }
        if (stepToValidate === 2 && form.email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(form.email)) {
            messages.push('Revisa el correo electrónico o déjalo vacío si no quieres compartirlo.')
        }

        if (stepToValidate === 3 && form.situations.length === 0) {
            messages.push('Elige al menos una situación. Puedes marcar varias.')
        }

        if (stepToValidate === 4) {
            if (!form.relationship) messages.push('Elige qué relación tiene esa persona contigo.')
            if (!form.knowsAggressor) messages.push('Dinos si conoces su nombre o apodo.')
            if (form.knowsAggressor === 'Sí, lo conozco' && !form.aggressorName.trim()) {
                messages.push('Escribe el nombre o apodo, si lo sabes.')
            }
            if (!form.livesTogether) messages.push('Cuéntanos si viven en la misma casa.')
            if (!form.weaponsOrThreats) messages.push('Elige una respuesta sobre armas o amenazas.')
            if (form.childrenAtHome === '' || !Number.isInteger(Number(form.childrenAtHome)) || Number(form.childrenAtHome) < 0) {
                messages.push('Escribe cuántos niños, niñas o adolescentes viven en tu hogar. Si no hay, escribe 0.')
            }
            if (!form.isSafeNow) messages.push('Dinos si estás en un lugar seguro ahora.')
        }

        if (stepToValidate === 5 && !form.details.trim()) {
            messages.push('Escribe algo sobre lo que ocurrió o qué ayuda necesitas.')
        }

        return messages
    }

    const goToNextStep = () => {
        const messages = validateStep(step)
        if (messages.length) {
            setErrors(messages)
            return
        }
        setErrors([])
        setStep((current) => Math.min(current + 1, steps.length - 1))
    }

    const addSupportRequest = (text: string) => {
        const separator = form.details.trim() ? '\n' : ''
        updateForm('details', `${form.details.trimEnd()}${separator}${text}`)
    }

    const handleSubmit = async (event: SubmitEvent<HTMLFormElement>) => {
        event.preventDefault()
        const messages = validateStep(step)
        if (messages.length) {
            setErrors(messages)
            return
        }

        setIsSubmitting(true)
        setSubmitError('')
        try {
            const response = await fetch('/api/denounce', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(createDenouncePayload(form)),
            })
            const result: unknown = await response.json()

            if (!response.ok) {
                throw new Error('No pudimos enviar tu solicitud. Inténtalo de nuevo más tarde.')
            }

            if (
                !isRecord(result) ||
                !isRecord(result.data) ||
                typeof result.data.caseCode !== 'string' ||
                !result.data.caseCode.trim() ||
                typeof result.data.secretKey !== 'string' ||
                !/^\d{5}$/.test(result.data.secretKey)
            ) {
                throw new Error('El servidor recibió una respuesta que no pudimos confirmar. Contacta a una persona de confianza.')
            }

            setConfirmation({ caseCode: result.data.caseCode, secretKey: result.data.secretKey })
        } catch (error) {
            setSubmitError(
                error instanceof TypeError
                    ? 'No pudimos conectar con el servicio para enviar tu solicitud. Tus respuestas no se guardaron. Inténtalo más tarde o pide ayuda a una persona de confianza.'
                    : error instanceof Error
                      ? error.message
                      : 'Ocurrió un problema al enviar tu solicitud. Inténtalo de nuevo.',
            )
        } finally {
            setIsSubmitting(false)
        }
    }

    if (confirmation) {
        return (
            <Card className="mx-auto max-w-2xl border-emerald-200">
                <CardContent className="space-y-5 p-6 text-center sm:p-10">
                    <QuickExitButton />
                    <CheckCircle2 aria-hidden="true" className="mx-auto size-14 text-emerald-600" />
                    <h1 className="text-2xl font-bold">Recibimos tu solicitud</h1>
                    <p className="text-muted-foreground">
                        Guarda estos datos en un lugar seguro. Los necesitarás para consultar el avance de tu caso.
                    </p>
                    <div className="grid gap-4 rounded-xl bg-muted p-5 text-left sm:grid-cols-2">
                        <div>
                            <p className="text-sm text-muted-foreground">Código de caso</p>
                            <p className="break-all text-xl font-bold">{confirmation.caseCode}</p>
                        </div>
                        <div>
                            <p className="text-sm text-muted-foreground">Llave secreta</p>
                            <p className="text-xl font-bold tracking-widest">{confirmation.secretKey}</p>
                        </div>
                    </div>
                    <p className="text-sm text-muted-foreground">
                        Si no estás a salvo ahora, busca a una persona adulta de confianza o un lugar seguro.
                    </p>
                </CardContent>
            </Card>
        )
    }

    return (
        <Card className="mx-auto max-w-3xl">
            <CardContent className="space-y-7 p-5 sm:p-8">
                <QuickExitButton />
                <header className="space-y-4">
                    <div className="flex items-start gap-3 rounded-xl border border-primary/20 bg-primary/5 p-4">
                        <ShieldCheck aria-hidden="true" className="mt-0.5 size-6 shrink-0 text-primary" />
                        <div>
                            <p className="font-semibold">Tú decides qué compartir</p>
                            <p className="mt-1 text-sm text-muted-foreground">
                                Responde con calma. Si no sabes una respuesta, puedes dejarla sin contestar cuando sea opcional.
                                Si estás en peligro ahora, busca a una persona adulta de confianza o un lugar seguro.
                            </p>
                        </div>
                    </div>

                    <div>
                        <p className="text-sm font-medium text-muted-foreground">
                            Paso {step + 1} de {steps.length}
                        </p>
                        <div
                            className="mt-2 h-2 overflow-hidden rounded-full bg-muted"
                            role="progressbar"
                            aria-label="Avance del formulario"
                            aria-valuemin={1}
                            aria-valuemax={steps.length}
                            aria-valuenow={step + 1}
                        >
                            <div
                                className="h-full rounded-full bg-primary transition-all"
                                style={{ width: `${((step + 1) / steps.length) * 100}%` }}
                            />
                        </div>
                        <h1 className="mt-5 text-2xl font-bold">{steps[step].question}</h1>
                    </div>
                </header>

                {errors.length > 0 && (
                    <div role="alert" className="rounded-xl border border-destructive/30 bg-destructive/5 p-4 text-sm">
                        <p className="font-semibold">Revisa estas respuestas:</p>
                        <ul className="mt-2 list-inside list-disc space-y-1">
                            {errors.map((error) => <li key={error}>{error}</li>)}
                        </ul>
                    </div>
                )}

                <form onSubmit={handleSubmit} noValidate>
                    <DenounceFormSteps
                        step={step}
                        form={form}
                        updateForm={updateForm}
                        updateIdentification={updateIdentification}
                        updateKnowsAggressor={updateKnowsAggressor}
                        addSupportRequest={addSupportRequest}
                        submitError={submitError}
                        locations={locations}
                    />

                    <div className="mt-8 flex flex-col-reverse justify-between gap-3 border-t pt-5 sm:flex-row">
                        {step > 0 ? (
                            <Button
                                type="button"
                                variant="outline"
                                onClick={() => {
                                    setErrors([])
                                    setSubmitError('')
                                    setStep((current) => current - 1)
                                }}
                                className="min-h-12 px-5 text-base"
                            >
                                <ArrowLeft aria-hidden="true" />
                                Atrás
                            </Button>
                        ) : <span />}

                        {step < steps.length - 1 ? (
                            <Button type="button" onClick={goToNextStep} className="min-h-12 px-5 text-base">
                                Continuar
                                <ArrowRight aria-hidden="true" />
                            </Button>
                        ) : (
                            <Button type="submit" disabled={isSubmitting} className="min-h-12 px-5 text-base">
                                {isSubmitting ? (
                                    <>
                                        <LoaderCircle aria-hidden="true" className="animate-spin" />
                                        Enviando...
                                    </>
                                ) : 'Enviar solicitud'}
                            </Button>
                        )}
                    </div>
                </form>
            </CardContent>
        </Card>
    )
}