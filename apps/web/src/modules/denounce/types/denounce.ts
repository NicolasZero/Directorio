export type Identification = 'datos' | 'sin-cedula' | 'anonimo'


export type DenounceFormData = {
    identification: Identification | ''
    documentType: 'V' | 'E'
    documentNumber: string
    name: string
    age: string
    state: string
    municipality: string
    parish: string
    reference: string
    phone: string
    email: string
    safeToCall: boolean | null
    safeWhatsapp: boolean | null
    safeTimes: string[]
    situations: string[]
    relationship: string
    knowsAggressor: string
    aggressorName: string
    livesTogether: string
    weaponsOrThreats: string
    childrenAtHome: string
    isSafeNow: string
    details: string
}