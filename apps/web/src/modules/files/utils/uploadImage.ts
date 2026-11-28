const maxImageSize = 5 * 1024 * 1024
const supportedImageTypes = new Set(['image/jpeg', 'image/png', 'image/webp', 'image/gif'])
const imageExtensions: Record<string, string> = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
  'image/gif': 'gif',
}

async function readImage(file: File) {
  if (!supportedImageTypes.has(file.type)) {
    throw new Error('Elige una imagen JPG, PNG, WEBP o GIF.')
  }
  if (file.size > maxImageSize) {
    throw new Error('La imagen debe pesar 5 MB o menos.')
  }

  const dataUrl = await new Promise<string>((resolve, reject) => {
    const reader = new FileReader()
    reader.onload = () => {
      if (typeof reader.result === 'string') resolve(reader.result)
      else reject(new Error('No se pudo leer el archivo de imagen.'))
    }
    reader.onerror = () => reject(new Error('No se pudo leer el archivo de imagen.'))
    reader.readAsDataURL(file)
  })

  return dataUrl
}

async function sendImageRequest(url: string, method: 'POST' | 'PUT', file: File) {
  const dataUrl = await readImage(file)
  const response = await fetch(url, {
    method,
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ image: dataUrl }),
  })
  const result = await response.json()

  if (!response.ok) {
    throw new Error(result?.error || 'No se pudo subir la imagen.')
  }

  return result
}

export async function uploadImage(file: File) {
  const result = await sendImageRequest('/api/files/images', 'POST', file)
  if (typeof result.url !== 'string') {
    throw new Error('La API no devolvió la dirección de la imagen.')
  }

  return result.url
}

export async function replaceImage(filename: string, file: File) {
  const expectedExtension = filename.split('.').pop()
  if (!expectedExtension || imageExtensions[file.type] !== expectedExtension) {
    throw new Error('La nueva imagen debe ser del mismo formato que la original para conservar el nombre y la URL.')
  }

  await sendImageRequest(`/api/files/images/${encodeURIComponent(filename)}`, 'PUT', file)
}

export async function deleteImage(filename: string) {
  const response = await fetch(`/api/files/images/${encodeURIComponent(filename)}`, {
    method: 'DELETE',
  })
  const result = await response.json()

  if (!response.ok) {
    throw new Error(result?.error || 'No se pudo eliminar la imagen.')
  }
}
