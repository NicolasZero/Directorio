import query from '../database/postgre.js'
import { encrypt } from '../helpers/helperEncrypt.js'

const userFields = `u.id, u.cedula, u.nombre, u.apellido, u.email, u.username,
  u.telefono, u.rol_id, u.status_id, r.nombre AS rol, s.nombre AS status`

const createUserFields = [
  'cedula',
  'nombre',
  'apellido',
  'email',
  'username',
  'telefono',
  'password',
  'rol',
]

const isValidUserInput = (body, { isEditing = false } = {}) => {
  if (!body || typeof body !== 'object') return false
  const requiredFields = isEditing ? createUserFields.filter((field) => field !== 'password') : createUserFields
  if (requiredFields.some((field) => typeof body[field] !== 'string' && typeof body[field] !== 'number')) {
    return false
  }

  if (!Number.isInteger(Number(body.cedula)) || Number(body.cedula) <= 0) return false
  if (typeof body.nombre !== 'string' || !body.nombre.trim()) return false
  if (typeof body.apellido !== 'string' || !body.apellido.trim()) return false
  if (typeof body.email !== 'string' || !body.email.trim()) return false
  if (typeof body.username !== 'string' || !body.username.trim()) return false
  if (typeof body.telefono !== 'string' || !body.telefono.trim()) return false
  if (typeof body.rol !== 'string' || !body.rol.trim()) return false
  if (!isEditing && (typeof body.password !== 'string' || !body.password.trim())) return false
  return true
}

const getManagedRole = async (roleId) => {
  const role = await query(
    `SELECT id
     FROM auth.roles
     WHERE id = $1 AND nombre IN ('Noticia', 'Directorio')`,
    [roleId]
  )
  return role.rows[0]?.id ?? null
}

const getUserByIdQuery = async (id) => query(
  `SELECT ${userFields}
   FROM auth.users u
   JOIN auth.roles r ON r.id = u.rol_id
   JOIN auth.status s ON s.id = u.status_id
   WHERE u.id = $1 AND u.status_id <> 3`,
  [id]
)

export const getAllUser = async (_request, reply) => {
  try {
    const result = await query(
      `SELECT ${userFields}
       FROM auth.users u
       JOIN auth.roles r ON r.id = u.rol_id
       JOIN auth.status s ON s.id = u.status_id
       WHERE u.status_id <> 3
       ORDER BY u.nombre, u.username`
    )
    return reply.send({
      status: 'ok',
      msg: `Se encontraron ${result.rowCount} resultado(s)`,
      data: result.rows,
    })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ error: 'No se pudieron cargar los usuarios.', status: 'failed' })
  }
}

export const getUserById = async (request, reply) => {
  try {
    const result = await getUserByIdQuery(request.params.id)
    if (result.rowCount === 0) {
      return reply.code(404).send({ error: 'Usuario no encontrado.', status: 'failed' })
    }
    return reply.send({ status: 'ok', data: result.rows[0] })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ error: 'No se pudo cargar el usuario.', status: 'failed' })
  }
}

export const updatetUser = async (request, reply) => {
  const { id, cedula, nombre, apellido, email, username, telefono, rol, password, status_id: statusId } = request.body || {}

  if (!id || !isValidUserInput(request.body, { isEditing: true })) {
    return reply.code(400).send({ error: 'Revisa los datos obligatorios del usuario.', status: 'failed' })
  }

  const parsedStatusId = statusId === undefined ? null : Number(statusId)
  if (parsedStatusId !== null && ![1, 2].includes(parsedStatusId)) {
    return reply.code(400).send({ error: 'El estado del usuario no es válido.', status: 'failed' })
  }

  try {
    const managedRoleId = await getManagedRole(rol)
    if (!managedRoleId) {
      return reply.code(400).send({ error: 'Selecciona el rol Noticia o Directorio.', status: 'failed' })
    }

    const duplicate = await query(
      `SELECT id
       FROM auth.users
       WHERE id <> $1 AND (cedula = $2 OR email = $3 OR username = $4)`,
      [id, Number(cedula), email.trim(), username.trim()]
    )
    if (duplicate.rowCount > 0) {
      return reply.code(409).send({
        error: 'Cédula, correo o usuario ya están en uso por otra cuenta.',
        status: 'failed',
      })
    }

    if (parsedStatusId !== null && id === request.user.id && parsedStatusId !== 1) {
      return reply.code(400).send({ error: 'No puedes desactivar tu propia cuenta.', status: 'failed' })
    }

    const values = [
      Number(cedula),
      nombre.trim(),
      apellido.trim(),
      email.trim(),
      username.trim(),
      telefono.trim(),
      managedRoleId,
      parsedStatusId,
      typeof password === 'string' && password.trim() ? encrypt(password.trim()) : null,
      id,
    ]
    const result = await query(
      `UPDATE auth.users
       SET cedula = $1,
           nombre = $2,
           apellido = $3,
           email = $4,
           username = $5,
           telefono = $6,
           rol_id = $7,
           status_id = COALESCE($8, status_id),
           password = COALESCE($9, password)
       WHERE id = $10 AND status_id <> 3
       RETURNING id`,
      values
    )

    if (result.rowCount === 0) {
      return reply.code(404).send({ error: 'Usuario no encontrado.', status: 'failed' })
    }

    const updatedUser = await getUserByIdQuery(id)
    return reply.send({ status: 'ok', msg: 'Usuario actualizado correctamente.', data: updatedUser.rows[0] })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ error: 'No se pudo actualizar el usuario.', status: 'failed' })
  }
}

export const deleteUser = async (request, reply) => {
  try {
    const result = await query(
      `UPDATE auth.users u
       SET status_id = 3
       WHERE u.id = $1
         AND u.id <> $2
         AND u.status_id <> 3
         AND NOT EXISTS (
           SELECT 1
           FROM auth.roles r
           WHERE r.id = u.rol_id AND r.nombre = 'Administrador'
         )
       RETURNING u.id`,
      [request.params.id, request.user.id]
    )

    if (result.rowCount === 0) {
      return reply.code(404).send({ error: 'Usuario no encontrado o no se puede eliminar.', status: 'failed' })
    }
    return reply.send({ status: 'ok', msg: 'Usuario eliminado correctamente.' })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ error: 'No se pudo eliminar el usuario.', status: 'failed' })
  }
}

export const createUser = async (request, reply) => {
  const { cedula, nombre, apellido, email, username, telefono, password, rol } = request.body || {}

  if (!isValidUserInput(request.body)) {
    return reply.code(400).send({ error: 'Revisa los datos obligatorios del usuario.', status: 'failed' })
  }

  try {
    const managedRoleId = await getManagedRole(rol)
    if (!managedRoleId) {
      return reply.code(400).send({ error: 'Selecciona el rol Noticia o Directorio.', status: 'failed' })
    }

    const duplicate = await query(
      `SELECT id FROM auth.users WHERE cedula = $1 OR email = $2 OR username = $3`,
      [Number(cedula), email.trim(), username.trim()]
    )
    if (duplicate.rowCount > 0) {
      return reply.code(409).send({ error: 'Cédula, correo o usuario ya están en uso.', status: 'failed' })
    }

    const inserted = await query(
      `INSERT INTO auth.users
         (cedula, nombre, apellido, email, username, telefono, password, rol_id)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
       RETURNING id`,
      [
        Number(cedula),
        nombre.trim(),
        apellido.trim(),
        email.trim(),
        username.trim(),
        telefono.trim(),
        encrypt(password.trim()),
        managedRoleId,
      ]
    )
    const createdUser = await getUserByIdQuery(inserted.rows[0].id)
    return reply.code(201).send({ status: 'ok', msg: 'Usuario registrado correctamente.', data: createdUser.rows[0] })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ error: 'No se pudo registrar el usuario.', status: 'failed' })
  }
}

export const getAllRol = async (_request, reply) => {
  try {
    const result = await query(
      `SELECT id, nombre, descripcion
       FROM auth.roles
       WHERE nombre IN ('Noticia', 'Directorio')
       ORDER BY nombre`
    )
    return reply.send({
      status: 'ok',
      msg: `Se encontraron ${result.rowCount} resultado(s)`,
      data: result.rows,
    })
  } catch (error) {
    console.error(error)
    return reply.code(500).send({ error: 'No se pudieron cargar los roles.', status: 'failed' })
  }
}
