import { useEffect, useState } from 'react'
import Cropper from 'react-easy-crop'
import { Button } from '@/components/ui/button'

type CropArea = {
  x: number
  y: number
  width: number
  height: number
}

type ImageCropDialogProps = {
  open: boolean
  file: File | null
  onCancel: () => void
  onCrop: (file: File) => Promise<void>
}

type AspectRatioOption = {
  label: string
  value: 'original' | '1' | '4/3' | '16/9'
}

const aspectRatioOptions: AspectRatioOption[] = [
  { label: 'Original', value: 'original' },
  { label: 'Cuadrada (1:1)', value: '1' },
  { label: 'Horizontal (4:3)', value: '4/3' },
  { label: 'Panorámica (16:9)', value: '16/9' },
]

function getAspectRatio(value: AspectRatioOption['value'], dimensions: { width: number; height: number } | null) {
  if (value === 'original') return dimensions ? dimensions.width / dimensions.height : 1
  const [width, height] = value.split('/').map(Number)
  return width / (height || 1)
}

async function createCroppedFile(file: File, area: CropArea) {
  const imageUrl = URL.createObjectURL(file)
  try {
    const image = await new Promise<HTMLImageElement>((resolve, reject) => {
      const element = new Image()
      element.onload = () => resolve(element)
      element.onerror = () => reject(new Error('No se pudo cargar la imagen para recortarla.'))
      element.src = imageUrl
    })
    if (
      area.x <= 1 &&
      area.y <= 1 &&
      Math.abs(area.width - image.naturalWidth) <= 1 &&
      Math.abs(area.height - image.naturalHeight) <= 1
    ) {
      return file
    }

    const canvas = document.createElement('canvas')
    canvas.width = Math.round(area.width)
    canvas.height = Math.round(area.height)
    const context = canvas.getContext('2d')
    if (!context || canvas.width === 0 || canvas.height === 0) {
      throw new Error('No se pudo preparar el recorte de la imagen.')
    }

    const outputType = file.type === 'image/gif' ? 'image/webp' : file.type
    if (outputType === 'image/jpeg') {
      context.fillStyle = '#fff'
      context.fillRect(0, 0, canvas.width, canvas.height)
    }
    context.drawImage(
      image,
      Math.round(area.x),
      Math.round(area.y),
      Math.round(area.width),
      Math.round(area.height),
      0,
      0,
      canvas.width,
      canvas.height,
    )

    const blob = await new Promise<Blob>((resolve, reject) => {
      canvas.toBlob(
        (result) => result ? resolve(result) : reject(new Error('No se pudo generar la imagen recortada.')),
        outputType,
        0.92,
      )
    })
    const extension = blob.type === 'image/jpeg' ? 'jpg' : blob.type.split('/')[1]
    const originalName = file.name.replace(/\.[^.]+$/, '')
    return new File([blob], `${originalName}.${extension}`, { type: blob.type, lastModified: Date.now() })
  } finally {
    URL.revokeObjectURL(imageUrl)
  }
}

export default function ImageCropDialog({ open, file, onCancel, onCrop }: ImageCropDialogProps) {
  const [imageUrl, setImageUrl] = useState('')
  const [crop, setCrop] = useState({ x: 0, y: 0 })
  const [zoom, setZoom] = useState(1)
  const [aspectRatio, setAspectRatio] = useState<AspectRatioOption['value']>('original')
  const [dimensions, setDimensions] = useState<{ width: number; height: number } | null>(null)
  const [cropArea, setCropArea] = useState<CropArea | null>(null)
  const [processing, setProcessing] = useState(false)
  const [error, setError] = useState('')

  useEffect(() => {
    if (!open || !file) return
    const reader = new FileReader()
    reader.onload = () => {
      if (typeof reader.result === 'string') setImageUrl(reader.result)
      else setError('No se pudo leer el archivo de imagen.')
    }
    reader.onerror = () => setError('No se pudo leer el archivo de imagen.')
    reader.readAsDataURL(file)
    return () => {
      if (reader.readyState === FileReader.LOADING) reader.abort()
    }
  }, [open, file])

  useEffect(() => {
    if (!open) return
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape' && !processing) onCancel()
    }
    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [open, onCancel, processing])

  if (!open || !file) return null

  const handleCrop = async () => {
    if (!cropArea) return
    setProcessing(true)
    setError('')
    try {
      await onCrop(await createCroppedFile(file, cropArea))
    } catch (cropError) {
      setError(cropError instanceof Error ? cropError.message : 'No se pudo recortar la imagen.')
    } finally {
      setProcessing(false)
    }
  }

  return (
    <div
      className="fixed inset-0 z-[60] flex items-center justify-center bg-slate-950/70 px-4 py-6 backdrop-blur-sm"
      onMouseDown={(event) => {
        if (event.target === event.currentTarget && !processing) onCancel()
      }}
    >
      <section
        role="dialog"
        aria-modal="true"
        aria-labelledby="image-crop-title"
        className="flex max-h-[92vh] w-full max-w-3xl flex-col rounded-2xl border bg-background p-5 shadow-2xl"
      >
        <header className="mb-4">
          <h2 id="image-crop-title" className="text-xl font-semibold">Recortar imagen</h2>
          <p className="mt-1 truncate text-sm text-muted-foreground">{file.name}</p>
        </header>

        <div className="relative h-64 overflow-hidden rounded-xl bg-slate-950 sm:h-[min(55vh,460px)]">
          {imageUrl && (
            <Cropper
              image={imageUrl}
              crop={crop}
              zoom={zoom}
              aspect={getAspectRatio(aspectRatio, dimensions)}
              onCropChange={setCrop}
              onZoomChange={setZoom}
              onCropComplete={(_area, pixels) => setCropArea(pixels)}
              onMediaLoaded={({ naturalWidth, naturalHeight }) => setDimensions({ width: naturalWidth, height: naturalHeight })}
              minZoom={1}
              maxZoom={3}
              showGrid
            />
          )}
        </div>
        {file.type === 'image/gif' && (
          <p className="mt-2 text-xs text-muted-foreground">
            Si recortas un GIF animado, se conservará solo el primer fotograma.
          </p>
        )}

        <div className="mt-4 grid gap-4 sm:grid-cols-2">
          <label className="space-y-2 text-sm">
            <span className="font-medium">Proporción</span>
            <select
              className="h-10 w-full rounded-md border bg-background px-3"
              value={aspectRatio}
              disabled={processing}
              onChange={(event) => {
                setAspectRatio(event.target.value as AspectRatioOption['value'])
                setCrop({ x: 0, y: 0 })
                setZoom(1)
              }}
            >
              {aspectRatioOptions.map((option) => (
                <option key={option.value} value={option.value}>{option.label}</option>
              ))}
            </select>
          </label>
          <label className="space-y-2 text-sm">
            <span className="flex justify-between font-medium">
              <span>Zoom</span>
              <span className="text-muted-foreground">{zoom.toFixed(1)}×</span>
            </span>
            <input
              type="range"
              min={1}
              max={3}
              step={0.1}
              value={zoom}
              disabled={processing}
              onChange={(event) => setZoom(Number(event.target.value))}
              className="w-full accent-primary"
              aria-label="Zoom de imagen"
            />
          </label>
        </div>

        {error && <p className="mt-3 text-sm text-destructive" role="alert">{error}</p>}
        <footer className="mt-5 flex justify-end gap-3">
          <Button type="button" variant="outline" onClick={onCancel} disabled={processing}>Cancelar</Button>
          <Button type="button" onClick={() => void handleCrop()} disabled={processing || !cropArea}>
            {processing ? 'Procesando...' : 'Usar recorte'}
          </Button>
        </footer>
      </section>
    </div>
  )
}
