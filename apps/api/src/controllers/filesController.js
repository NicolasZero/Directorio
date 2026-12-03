import { lstat, mkdir, readFile, readdir, stat, unlink, writeFile } from 'node:fs/promises'
import { createHash, randomUUID } from 'node:crypto'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'
import sharp from 'sharp'

const imageDirectory = fileURLToPath(new URL('../../uploads/images/', import.meta.url))
const legacyNewsImageDirectory = fileURLToPath(new URL('../../uploads/news/', import.meta.url))
const maxImageSize = 5 * 1024 * 1024
const imageTypes = {
  'image/jpeg': { extension: 'jpg', signature: (buffer) => buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff },
  'image/png': { extension: 'png', signature: (buffer) => buffer.subarray(0, 8).equals(Buffer.from([137, 80, 78, 71, 13, 10, 26, 10])) },
  'image/webp': { extension: 'webp', signature: (buffer) => buffer.toString('ascii', 0, 4) === 'RIFF' && buffer.toString('ascii', 8, 12) === 'WEBP' },
  'image/gif': { extension: 'gif', signature: (buffer) => ['GIF87a', 'GIF89a'].includes(buffer.toString('ascii', 0, 6)) },
}
const imageFilenamePattern = /^[0-9a-f-]{36}\.(jpg|png|webp|gif)$/

function parseImageData(image) {
  const match = typeof image === 'string'
    ? /^data:(image\/(?:jpeg|png|webp|gif));base64,([A-Za-z0-9+/]+={0,2})$/.exec(image)
    : null

  if (!match) {
    return { error: 'Selecciona una imagen JPG, PNG, WEBP o GIF válida.' }
  }

  const [, mimeType, encodedImage] = match
  const buffer = Buffer.from(encodedImage, 'base64')
  const imageType = imageTypes[mimeType]

  if (
    buffer.length === 0 ||
    buffer.length > maxImageSize ||
    buffer.toString('base64') !== encodedImage ||
    !imageType.signature(buffer)
  ) {
    return { error: 'La imagen es inválida o supera el máximo de 5 MB.' }
  }

  return { buffer }
}

function convertToWebp(buffer) {
  return sharp(buffer, { animated: true })
    .rotate()
    .webp({ quality: 80, effort: 4 })
    .toBuffer()
}

async function findImagePath(filename) {
  if (!imageFilenamePattern.test(filename)) return null

  for (const directory of [imageDirectory, legacyNewsImageDirectory]) {
    const imagePath = join(directory, filename)
    try {
      if ((await lstat(imagePath)).isFile()) return imagePath
    } catch (error) {
      if (error.code !== 'ENOENT') throw error
    }
  }

  return null
}

async function getImageDirectories() {
  const directories = []

  for (const directory of [imageDirectory, legacyNewsImageDirectory]) {
    try {
      await readdir(directory)
      directories.push(directory)
    } catch (error) {
      if (error.code !== 'ENOENT') throw error
    }
  }

  return directories
}

export async function listImages(request, reply) {
  try {
    const directories = await getImageDirectories()
    const images = (await Promise.all(
      directories.flatMap((directory) =>
        readdir(directory, { withFileTypes: true }).then((entries) =>
          Promise.all(
            entries
              .filter((entry) => entry.isFile() && imageFilenamePattern.test(entry.name))
              .map(async (entry) => ({
                url: `/api/files/images/${entry.name}`,
                updatedAt: (await stat(join(directory, entry.name))).mtime.toISOString(),
              }))
          )
        )
      )
    )).flat()
    images.sort((left, right) => right.updatedAt.localeCompare(left.updatedAt))

    return reply.code(200).send({ status: 'OK', data: images })
  } catch (error) {
    request.log.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudieron cargar las imágenes.' })
  }
}

export async function getImage(request, reply) {
  const { filename } = request.params
  const match = imageFilenamePattern.exec(filename)

  if (!match) {
    return reply.code(404).send({ status: 'NOT_FOUND', error: 'Imagen no encontrada.' })
  }

  try {
    const imagePath = await findImagePath(filename)
    if (!imagePath) {
      return reply.code(404).send({ status: 'NOT_FOUND', error: 'Imagen no encontrada.' })
    }

    const image = await readFile(imagePath)
    const etag = `"${createHash('sha256').update(image).digest('hex')}"`
    const contentType = imageTypes['image/webp'].signature(image)
      ? 'image/webp'
      : Object.entries(imageTypes).find(([, type]) => type.extension === match[1])?.[0]

    const imageReply = reply
      .header('ETag', etag)
      .header('Cache-Control', 'no-cache')
      .header('X-Content-Type-Options', 'nosniff')

    const ifNoneMatch = request.headers['if-none-match']
    if (
      typeof ifNoneMatch === 'string' &&
      ifNoneMatch.split(',').some((candidate) => {
        const tag = candidate.trim()
        return tag === '*' || tag.replace(/^W\//, '') === etag
      })
    ) {
      return imageReply.code(304).send()
    }

    return imageReply.header('Content-Type', contentType).send(image)
  } catch (error) {
    request.log.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo cargar la imagen.' })
  }
}

export async function uploadImage(request, reply) {
  const parsedImage = parseImageData(request.body?.image)
  if (parsedImage.error) {
    return reply.code(400).send({ status: 'BAD_REQUEST', error: parsedImage.error })
  }

  let webpImage
  try {
    webpImage = await convertToWebp(parsedImage.buffer)
  } catch (error) {
    request.log.warn(error)
    return reply.code(400).send({
      status: 'BAD_REQUEST',
      error: 'No se pudo procesar la imagen. Asegúrate de que el archivo no esté dañado.',
    })
  }

  try {
    await mkdir(imageDirectory, { recursive: true })
    const filename = `${randomUUID()}.webp`
    await writeFile(join(imageDirectory, filename), webpImage, { flag: 'wx' })

    return reply.code(201).send({ status: 'CREATED', url: `/api/files/images/${filename}` })
  } catch (error) {
    request.log.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo almacenar la imagen.' })
  }
}

export async function replaceImage(request, reply) {
  const { filename } = request.params
  const parsedImage = parseImageData(request.body?.image)

  if (parsedImage.error) {
    return reply.code(400).send({ status: 'BAD_REQUEST', error: parsedImage.error })
  }
  try {
    const imagePath = await findImagePath(filename)
    if (!imagePath) {
      return reply.code(404).send({ status: 'NOT_FOUND', error: 'Imagen no encontrada.' })
    }

    let webpImage
    try {
      webpImage = await convertToWebp(parsedImage.buffer)
    } catch (error) {
      request.log.warn(error)
      return reply.code(400).send({
        status: 'BAD_REQUEST',
        error: 'No se pudo procesar la imagen. Asegúrate de que el archivo no esté dañado.',
      })
    }

    await writeFile(imagePath, webpImage)
    return reply.code(200).send({ status: 'OK', url: `/api/files/images/${filename}` })
  } catch (error) {
    request.log.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo reemplazar la imagen.' })
  }
}

export async function deleteImage(request, reply) {
  const { filename } = request.params

  try {
    const imagePath = await findImagePath(filename)
    if (!imagePath) {
      return reply.code(404).send({ status: 'NOT_FOUND', error: 'Imagen no encontrada.' })
    }

    await unlink(imagePath)
    return reply.code(200).send({ status: 'OK' })
  } catch (error) {
    request.log.error(error)
    return reply.code(500).send({ status: 'failed', error: 'No se pudo eliminar la imagen.' })
  }
}
