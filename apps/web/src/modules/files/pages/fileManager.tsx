import { useCallback, useEffect, useState } from 'react'
import { ImagePlus, RefreshCw, Replace, Trash2 } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Dialog } from '@/components/ui/dialog'
import ImageCropDialog from '../components/ImageCropDialog'
import { deleteImage, replaceImage, uploadImage, validateImageFile } from '../utils/uploadImage'
import { useAuth } from '@/context/authContext'

type ImageItem = {
  url: string
  updatedAt: string
}

type PendingAction =
  | { type: 'replace'; filename: string; file: File }
  | { type: 'delete'; image: ImageItem; filename: string }

type PendingCrop =
  | { type: 'upload'; file: File }
  | { type: 'replace'; filename: string; file: File }

async function requestImages(): Promise<ImageItem[]> {
  const response = await fetch('/api/files/images')
  const result = await response.json()
  if (!response.ok) throw new Error(result?.error || 'No se pudieron cargar las imágenes.')
  return result.data ?? []
}

export default function FileManager() {
  const { user } = useAuth()
  const canEditFiles = user?.role === 'Noticia'
  const [images, setImages] = useState<ImageItem[]>([])
  const [loading, setLoading] = useState(true)
  const [uploading, setUploading] = useState(false)
  const [busyFilename, setBusyFilename] = useState<string | null>(null)
  const [pendingAction, setPendingAction] = useState<PendingAction | null>(null)
  const [pendingCrop, setPendingCrop] = useState<PendingCrop | null>(null)
  const [error, setError] = useState('')

  const fetchImages = useCallback(async () => {
    setLoading(true)
    setError('')
    try {
      setImages(await requestImages())
    } catch (fetchError) {
      console.error(fetchError)
      setError(fetchError instanceof Error ? fetchError.message : 'No se pudieron cargar las imágenes.')
    } finally {
      setLoading(false)
    }
  }, [])

  useEffect(() => {
    let cancelled = false
    void requestImages()
      .then((data) => {
        if (!cancelled) setImages(data)
      })
      .catch((fetchError: unknown) => {
        console.error(fetchError)
        if (!cancelled) setError(fetchError instanceof Error ? fetchError.message : 'No se pudieron cargar las imágenes.')
      })
      .finally(() => {
        if (!cancelled) setLoading(false)
      })

    return () => {
      cancelled = true
    }
  }, [])

  const handleUpload = (file?: File) => {
    if (!file) return
    try {
      validateImageFile(file)
      setError('')
      setPendingCrop({ type: 'upload', file })
    } catch (validationError) {
      setError(validationError instanceof Error ? validationError.message : 'No se pudo procesar la imagen.')
    }
  }

  const handleReplace = (filename: string, file?: File) => {
    if (!file) return
    try {
      validateImageFile(file)
      setError('')
      setPendingCrop({ type: 'replace', filename, file })
    } catch (validationError) {
      setError(validationError instanceof Error ? validationError.message : 'No se pudo procesar la imagen.')
    }
  }

  const handleCrop = async (file: File) => {
    if (!pendingCrop) return
    if (pendingCrop.type === 'replace') {
      setPendingAction({ type: 'replace', filename: pendingCrop.filename, file })
      setPendingCrop(null)
      return
    }

    setUploading(true)
    setError('')
    try {
      await uploadImage(file)
      await fetchImages()
      setPendingCrop(null)
    } catch (uploadError) {
      setError(uploadError instanceof Error ? uploadError.message : 'No se pudo subir la imagen.')
      throw uploadError
    } finally {
      setUploading(false)
    }
  }

  const handleDelete = (image: ImageItem) => {
    const filename = image.url.split('/').pop() || ''
    setPendingAction({ type: 'delete', image, filename })
  }

  const handleConfirmAction = async () => {
    if (!pendingAction) return
    setBusyFilename(pendingAction.filename)
    setError('')
    try {
      if (pendingAction.type === 'replace') {
        await replaceImage(pendingAction.filename, pendingAction.file)
        await fetchImages()
      } else {
        await deleteImage(pendingAction.filename)
        setImages((currentImages) => currentImages.filter((currentImage) => currentImage.url !== pendingAction.image.url))
      }
    } catch (actionError) {
      setError(actionError instanceof Error ? actionError.message : 'No se pudo completar la acción.')
    } finally {
      setBusyFilename(null)
      setPendingAction(null)
    }
  }

  return (
    <section className="container mx-auto max-w-7xl px-4 py-8">
      <header className="mb-6 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight sm:text-3xl">Gestión de archivos</h1>
          <p className="mt-1 text-sm text-muted-foreground">Administra las imágenes almacenadas en el servidor.</p>
        </div>
        <div className="flex gap-2">
          <Button type="button" variant="outline" onClick={() => void fetchImages()} disabled={loading || uploading || busyFilename !== null}>
            <RefreshCw className="mr-2 h-4 w-4" />
            Actualizar
          </Button>
          {canEditFiles && (
            <label className="inline-flex h-10 cursor-pointer items-center justify-center rounded-md bg-primary px-4 text-sm font-medium text-primary-foreground hover:bg-primary/90">
              <ImagePlus className="mr-2 h-4 w-4" />
              {uploading ? 'Subiendo...' : 'Subir imagen'}
              <input
                type="file"
                accept="image/jpeg,image/png,image/webp,image/gif"
                className="sr-only"
                disabled={uploading || busyFilename !== null}
                onChange={(event) => {
                  void handleUpload(event.currentTarget.files?.[0])
                  event.currentTarget.value = ''
                }}
              />
            </label>
          )}
        </div>
      </header>

      <p className="mb-4 text-sm text-muted-foreground">
        {images.length} imagen{images.length === 1 ? '' : 'es'} · JPG, PNG, WEBP o GIF, hasta 5 MB
      </p>
      {canEditFiles && (
        <p className="mb-4 text-xs text-muted-foreground">
          Al reemplazar una imagen se conservarán su nombre y URL, independientemente del formato del archivo nuevo.
        </p>
      )}

      {error && <p className="mb-4 rounded-lg border border-destructive/30 bg-destructive/5 p-3 text-sm text-destructive" role="alert">{error}</p>}
      {loading ? (
        <p className="rounded-xl border bg-card py-16 text-center text-muted-foreground">Cargando imágenes...</p>
      ) : images.length === 0 ? (
        <p className="rounded-xl border bg-card py-16 text-center text-muted-foreground">Todavía no hay imágenes en el servidor.</p>
      ) : (
        <div className="grid grid-cols-2 gap-4 sm:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5">
          {images.map((image) => (
            <article key={image.url} className="overflow-hidden rounded-xl border bg-card shadow-sm">
              <img src={image.url} alt="" className="aspect-square w-full object-cover" loading="lazy" />
              <div className="space-y-1 p-3">
                {/* <p className="truncate text-xs font-medium" title={image.url.split('/').pop()}>
                  {image.url.split('/').pop()}
                </p> */}
                <p className="text-xs text-muted-foreground">{new Date(image.updatedAt).toLocaleDateString('es')}</p>
                <div className="flex gap-2 pt-2">
                  {canEditFiles && (
                    <label className="inline-flex h-9 flex-1 cursor-pointer items-center justify-center gap-1 rounded-md border px-2 text-xs font-medium hover:bg-accent">
                      <Replace className="h-4 w-4" />
                      Reemplazar
                      <input
                        type="file"
                        accept="image/jpeg,image/png,image/webp,image/gif"
                        className="sr-only"
                        disabled={uploading || busyFilename !== null}
                        onChange={(event) => {
                          void handleReplace(image.url.split('/').pop() || '', event.currentTarget.files?.[0])
                          event.currentTarget.value = ''
                        }}
                      />
                    </label>
                  )}
                  <Button
                    type="button"
                    variant="outline"
                    size="icon"
                    className="text-destructive hover:text-destructive"
                    aria-label={`Eliminar ${image.url.split('/').pop()}`}
                    title="Eliminar imagen"
                    disabled={uploading || busyFilename !== null}
                    onClick={() => void handleDelete(image)}
                  >
                    <Trash2 className="h-4 w-4" />
                  </Button>
                </div>
              </div>
            </article>
          ))}
        </div>
      )}
      <Dialog
        open={pendingAction !== null}
        title={pendingAction?.type === 'delete' ? 'Eliminar imagen' : 'Reemplazar imagen'}
        description={pendingAction?.type === 'delete'
          ? `¿Eliminar "${pendingAction.filename}" del servidor? Esta acción no se puede deshacer y dejará de mostrarse donde se esté usando.`
          : `¿Reemplazar "${pendingAction?.filename}"? Se conservarán el nombre y la URL, por lo que la nueva imagen aparecerá donde se use actualmente.`}
        confirmText={pendingAction?.type === 'delete' ? 'Eliminar' : 'Reemplazar'}
        confirmVariant={pendingAction?.type === 'delete' ? 'destructive' : 'default'}
        onClose={() => setPendingAction(null)}
        onConfirm={handleConfirmAction}
        loading={busyFilename !== null}
      />
      {pendingCrop && (
        <ImageCropDialog
          open
          file={pendingCrop.file}
          onCancel={() => setPendingCrop(null)}
          onCrop={handleCrop}
        />
      )}
    </section>
  )
}