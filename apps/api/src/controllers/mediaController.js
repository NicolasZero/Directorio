import { randomUUID } from 'node:crypto'
import { mkdir, readFile, writeFile } from 'node:fs/promises'
import { resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const MAX_IMAGE_BYTES = 5 * 1024 * 1024
const MEDIA_DIRECTORY = process.env.MEDIA_STORAGE_DIR
  ? resolve(process.env.MEDIA_STORAGE_DIR)
  : fileURLToPath(new URL('../../uploads/', import.meta.url))

const getImageFormat = (image) => {
  if (image.length >= 3 && image[0] === 0xff && image[1] === 0xd8 && image[2] === 0xff) {
    return { extension: 'jpg', contentType: 'image/jpeg' }
  }

  if (image.subarray(0, 8).equals(Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]))) {
    return { extension: 'png', contentType: 'image/png' }
  }

  if (image.length >= 12 && image.toString('ascii', 0, 4) === 'RIFF' && image.toString('ascii', 8, 12) === 'WEBP') {
    return { extension: 'webp', contentType: 'image/webp' }
  }

  return null
}

export const uploadCenterImage = async (request, reply) => {
  const { data, mimeType } = request.body || {}

  if (typeof data !== 'string' || typeof mimeType !== 'string') {
    return reply.code(400).send({ status: 'BAD_REQUEST', error: 'Selecciona un archivo de imagen válido.' })
  }

  if (data.length > Math.ceil(MAX_IMAGE_BYTES * 4 / 3) + 4) {
    return reply.code(413).send({ status: 'PAYLOAD_TOO_LARGE', error: 'La imagen optimizada supera el límite de 5 MB.' })
  }

  if (!/^(?:[A-Za-z0-9+/]{4})*(?:[A-Za-z0-9+/]{2}==|[A-Za-z0-9+/]{3}=)?$/.test(data)) {
    return reply.code(400).send({ status: 'BAD_REQUEST', error: 'El archivo de imagen tiene un formato inválido.' })
  }

  const image = Buffer.from(data, 'base64')
  if (image.length === 0 || image.length > MAX_IMAGE_BYTES || image.toString('base64') !== data) {
    return reply.code(400).send({ status: 'BAD_REQUEST', error: 'El archivo de imagen está vacío o supera el límite permitido.' })
  }

  const format = getImageFormat(image)
  if (!format || format.contentType !== mimeType) {
    return reply.code(400).send({ status: 'BAD_REQUEST', error: 'Usa una imagen JPG, PNG o WebP válida.' })
  }

  const filename = `${randomUUID()}.${format.extension}`
  await mkdir(MEDIA_DIRECTORY, { recursive: true })
  await writeFile(resolve(MEDIA_DIRECTORY, filename), image, { flag: 'wx' })

  return reply.code(201).send({
    status: 'CREATED',
    data: { url: `/api/directory/images/${filename}` },
  })
}

export const getCenterImage = async (request, reply) => {
  const { filename } = request.params
  if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.(jpg|png|webp)$/.test(filename)) {
    return reply.code(404).send({ status: 'NOT_FOUND', error: 'No se encontró la imagen.' })
  }

  const filePath = resolve(MEDIA_DIRECTORY, filename)
  try {
    const image = await readFile(filePath)
    const extension = filename.split('.').pop()
    const contentType = extension === 'jpg' ? 'image/jpeg' : `image/${extension}`

    return reply
      .header('Content-Type', contentType)
      .header('Cache-Control', 'public, max-age=31536000, immutable')
      .header('X-Content-Type-Options', 'nosniff')
      .send(image)
  } catch (error) {
    if (error.code === 'ENOENT') {
      return reply.code(404).send({ status: 'NOT_FOUND', error: 'No se encontró la imagen.' })
    }
    throw error
  }
}
