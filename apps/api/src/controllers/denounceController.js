import { createHash, randomBytes, randomInt, timingSafeEqual } from 'node:crypto'
import query from '../database/postgre.js'

const identificationTypes = ['datos', 'sin-cedula', 'anonimo']
const safeTimesOptions = ['En las mañanas', 'En las tardes', 'En las noches']
const situationOptions = [
  'Violencia física',
  'Violencia psicológica',
  'Violencia en redes sociales',
  'Violencia sexual',
  'Violencia económica',
  'Acoso o persecución',
  'Amenaza de muerte o daño',
  'Daño a través de mis hijos',
]
const relationshipOptions = [
  'Pareja actual',
  'Expareja',
  'Familiar',
  'Vecino',
  'Laboral o docente',
  'No la conozco / otra',
]
const knowsAggressorOptions = ['Sí, lo conozco', 'No lo conozco', 'No puedo decir']
const livesTogetherOptions = ['Sí, vivimos juntos', 'No vivimos juntos']
const weaponsOrThreatsOptions = ['Sí, tiene armas o me ha amenazado', 'No']
const safetyOptions = ['Sí, estoy a salvo', 'Tengo miedo y estoy en peligro']
const denounceStatuses = ['En espera', 'En proceso', 'Atendido']

const isOneOf = (value, options) => typeof value === 'string' && options.includes(value)

const getText = (value, maxLength, { required = false } = {}) => {
  if (typeof value !== 'string') return null
  const text = value.trim()
  if ((required && !text) || text.length > maxLength) return null
  return text
}

const getDenounceInput = (body) => {
  if (!body || typeof body !== 'object' || Array.isArray(body)) return null

  const identification = body.identification
  const name = getText(body.name, 200, { required: identification !== 'anonimo' })
  const ageText = typeof body.age === 'string' ? body.age.trim() : ''
  const age = Number(ageText)
  const state = getText(body.state, 150, { required: true })
  const municipality = getText(body.municipality, 150, { required: true })
  const parish = getText(body.parish, 150)
  const reference = getText(body.reference, 500)
  const phone = getText(body.phone, 50, { required: true })
  const email = getText(body.email, 254)
  const details = getText(body.details, 10000, { required: true })
  const documentNumber = getText(body.documentNumber, 20)
  const aggressorName = getText(body.aggressorName, 200)

  if (
    !isOneOf(identification, identificationTypes) ||
    (identification !== 'anonimo' && name === null) ||
    !/^\d{1,3}$/.test(ageText) ||
    !Number.isInteger(age) ||
    age < 10 ||
    age > 120 ||
    state === null ||
    municipality === null ||
    parish === null ||
    reference === null ||
    phone === null ||
    details === null ||
    (email === null && body.email !== '') ||
    (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) ||
    (identification === 'datos' &&
      (!isOneOf(body.documentType, ['V', 'E']) || !documentNumber || !/^\d+$/.test(documentNumber))) ||
    (body.safeToCall !== null && typeof body.safeToCall !== 'boolean') ||
    (body.safeWhatsapp !== null && typeof body.safeWhatsapp !== 'boolean') ||
    !Array.isArray(body.safeTimes) ||
    body.safeTimes.length > safeTimesOptions.length ||
    body.safeTimes.some((value) => !safeTimesOptions.includes(value)) ||
    !Array.isArray(body.situations) ||
    body.situations.length === 0 ||
    body.situations.length > situationOptions.length ||
    body.situations.some((value) => !situationOptions.includes(value)) ||
    !isOneOf(body.relationship, relationshipOptions) ||
    !isOneOf(body.knowsAggressor, knowsAggressorOptions) ||
    (body.knowsAggressor === 'Sí, lo conozco' && !aggressorName) ||
    !isOneOf(body.livesTogether, livesTogetherOptions) ||
    !isOneOf(body.weaponsOrThreats, weaponsOrThreatsOptions) ||
    typeof body.childrenAtHome !== 'string' ||
    !/^\d{1,4}$/.test(body.childrenAtHome.trim()) ||
    Number(body.childrenAtHome) > 1000 ||
    !isOneOf(body.isSafeNow, safetyOptions)
  ) {
    return null
  }

  return {
    identification,
    documentType: identification === 'datos' ? body.documentType : null,
    documentNumber: identification === 'datos' ? documentNumber : null,
    name: identification === 'anonimo' ? null : name,
    age,
    state,
    municipality,
    parish: parish || null,
    reference: reference || null,
    phone,
    email: email || null,
    safeToCall: body.safeToCall,
    safeWhatsapp: body.safeWhatsapp,
    safeTimes: [...new Set(body.safeTimes)],
    situations: [...new Set(body.situations)],
    relationship: body.relationship,
    knowsAggressor: body.knowsAggressor,
    aggressorName: body.knowsAggressor === 'Sí, lo conozco' ? aggressorName : null,
    livesTogether: body.livesTogether,
    weaponsOrThreats: body.weaponsOrThreats,
    childrenAtHome: Number(body.childrenAtHome),
    isSafeNow: body.isSafeNow,
    details,
  }
}

const generateCaseCode = () => randomBytes(8).toString('hex').toUpperCase()
const generateSecretKey = () => randomInt(0, 100000).toString().padStart(5, '0')
const hashSecretKey = (secretKey) => createHash('sha256').update(secretKey).digest('hex')

export const createDenounce = async (request, reply) => {
  const formData = getDenounceInput(request.body)

  if (!formData) {
    return reply.code(400).send({
      status: 'BAD_REQUEST',
      error: 'Revisa las respuestas del formulario. Hay datos obligatorios o inválidos.',
    })
  }

  const secretKey = generateSecretKey()
  const secretKeyHash = hashSecretKey(secretKey)
  const priority = formData.age < 17 ? 'Alta' : 'Media'

  try {
    for (let attempt = 0; attempt < 3; attempt += 1) {
      const caseCode = generateCaseCode()
      const result = await query(
        `INSERT INTO denounce_cases (case_code, secret_key_hash, priority, form_data)
         VALUES ($1, $2, $3, $4::jsonb)
         ON CONFLICT (case_code) DO NOTHING
         RETURNING case_code`,
        [caseCode, secretKeyHash, priority, JSON.stringify(formData)]
      )

      if (result.rowCount === 1) {
        return reply.code(201).send({
          status: 'CREATED',
          data: { caseCode, secretKey },
        })
      }
    }

    throw new Error('No se pudo generar un código de caso único.')
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo guardar tu solicitud.' })
  }
}

export const getDenounceStatus = async (request, reply) => {
  const { caseCode, secretKey } = request.body || {}

  if (
    typeof caseCode !== 'string' ||
    !/^[0-9A-F]{16}$/i.test(caseCode) ||
    typeof secretKey !== 'string' ||
    !/^\d{5}$/.test(secretKey)
  ) {
    return reply.code(400).send({
      status: 'BAD_REQUEST',
      error: 'Escribe un código de caso y una llave secreta válidos.',
    })
  }

  try {
    const result = await query(
      `SELECT case_code, secret_key_hash, status, created_at, updated_at
       FROM denounce_cases
       WHERE case_code = $1`,
      [caseCode.toUpperCase()]
    )

    if (result.rowCount === 0) {
      return reply.code(404).send({ status: 'NOT_FOUND', error: 'No se encontró un caso con esos datos.' })
    }

    const record = result.rows[0]
    const expectedHash = Buffer.from(record.secret_key_hash, 'hex')
    const suppliedHash = Buffer.from(hashSecretKey(secretKey), 'hex')

    if (expectedHash.length !== suppliedHash.length || !timingSafeEqual(expectedHash, suppliedHash)) {
      return reply.code(404).send({ status: 'NOT_FOUND', error: 'No se encontró un caso con esos datos.' })
    }

    return reply.code(200).send({
      status: 'OK',
      data: {
        caseCode: record.case_code,
        status: record.status,
        createdAt: record.created_at,
        updatedAt: record.updated_at,
      },
    })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo consultar el estado del caso.' })
  }
}

export const getDenounces = async (request, reply) => {
  try {
    const result = await query(
      `SELECT case_code, status, priority, form_data, created_at, updated_at
       FROM denounce_cases
       ORDER BY created_at DESC, case_code`
    )

    return reply.code(200).send({ status: 'OK', data: result.rows })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudieron cargar las denuncias.' })
  }
}

export const updateDenounceStatus = async (request, reply) => {
  const { caseCode } = request.params || {}
  const { status } = request.body || {}

  if (
    typeof caseCode !== 'string' ||
    !/^[0-9A-F]{16}$/i.test(caseCode) ||
    !denounceStatuses.includes(status)
  ) {
    return reply.code(400).send({
      status: 'BAD_REQUEST',
      error: 'El código de caso o el estado seleccionado no es válido.',
    })
  }

  try {
    const result = await query(
      `UPDATE denounce_cases
       SET status = $2, updated_at = NOW()
       WHERE case_code = $1
       RETURNING case_code, status, updated_at`,
      [caseCode.toUpperCase(), status]
    )

    if (result.rowCount === 0) {
      return reply.code(404).send({ status: 'NOT_FOUND', error: 'No se encontró el caso indicado.' })
    }

    return reply.code(200).send({ status: 'OK', data: result.rows[0] })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo actualizar el estado del caso.' })
  }
}