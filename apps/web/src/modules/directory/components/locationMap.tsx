import { useEffect, useRef } from 'react'
import { MapPin } from 'lucide-react'
import 'leaflet/dist/leaflet.css'
import './locationPicker.css'
import L from 'leaflet'

// Icono propio dibujado con CSS (evita los assets PNG de Leaflet,
// que fallan al empaquetarse con Vite)
const pinIcon = L.divIcon({
    className: 'location-picker-pin',
    html: '<span class="location-picker-pin-dot"></span>',
    iconSize: [28, 28],
    iconAnchor: [14, 28],
})

interface LocationMapProps {
    latitud: number | null
    longitud: number | null
    estado?: string | null
    municipio?: string | null
}

const VENEZUELA_CENTER: [number, number] = [8.0, -66.0]
const DEFAULT_ZOOM = 6

/**
 * Mapa de solo lectura para mostrar la ubicación del centro
 * en la página de detalle. Reutiliza los estilos del pin del
 * LocationPicker del formulario.
 */
export default function LocationMap({ latitud, longitud, estado, municipio }: LocationMapProps) {
    const containerRef = useRef<HTMLDivElement | null>(null)
    const mapRef = useRef<L.Map | null>(null)
    const markerRef = useRef<L.Marker | null>(null)

    const hasCoords = Number.isFinite(Number(latitud)) && Number.isFinite(Number(longitud)) &&
        latitud !== null && longitud !== null

    // Crear el mapa una sola vez
    useEffect(() => {
        if (!containerRef.current || mapRef.current) return

        const startCenter: [number, number] = hasCoords
            ? [Number(latitud), Number(longitud)]
            : VENEZUELA_CENTER

        const map = L.map(containerRef.current, {
            center: startCenter,
            zoom: hasCoords ? 16 : DEFAULT_ZOOM,
            scrollWheelZoom: false,
        })
        map.setView(startCenter, hasCoords ? 16 : DEFAULT_ZOOM)
        L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
            attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
            maxZoom: 19,
        }).addTo(map)

        if (hasCoords) {
            const marker = L.marker([Number(latitud), Number(longitud)], { icon: pinIcon }).addTo(map)
            markerRef.current = marker
        }

        mapRef.current = map

        // El contenedor puede cambiar de tamaño al montarse en el layout;
        // Leaflet calcula mal el centro si el div estaba en 0 al iniciar.
        setTimeout(() => map.invalidateSize(), 150)
        setTimeout(() => map.invalidateSize(), 600)

        return () => {
            map.remove()
            mapRef.current = null
            markerRef.current = null
        }
        // eslint-disable-next-line react-hooks/exhaustive-deps
    }, [])

    return (
        <div className="overflow-hidden rounded-2xl border bg-background shadow-sm">
            <div className="flex flex-wrap items-center justify-between gap-2 border-b bg-muted/60 px-4 py-2.5">
                <div className="flex items-center gap-2 text-sm font-medium">
                    <MapPin className="h-4 w-4 text-violet-600" />
                    Ubicación del centro
                </div>
                {(estado || municipio) && (
                    <span className="text-xs text-muted-foreground">
                        {[municipio, estado].filter(Boolean).join(', ')}
                    </span>
                )}
            </div>
            <div
                ref={containerRef}
                className="h-72 w-full"
                aria-label="Mapa con la ubicación del centro"
            />
            {!hasCoords && (
                <p className="px-4 py-2.5 text-xs text-muted-foreground">
                    Este centro aún no tiene coordenadas registradas en el mapa.
                </p>
            )}
        </div>
    )
}
