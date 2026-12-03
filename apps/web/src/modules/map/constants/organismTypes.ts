import {
  Banknote,
  Building,
  Building2,
  HandHeart,
  Handshake,
  HeartHandshake,
  HeartPulse,
  Hospital,
  HouseHeart,
  HousePlus,
  Landmark,
  MapPinned,
  Network,
  Scale,
  UsersRound,
} from 'lucide-react'
import type { LucideIcon } from 'lucide-react'

export const ORGANISM_TYPE_OPTIONS = [
  { value: 'INAMUJER', label: 'INAMUJER', color: '#ff4f9a', icon: HouseHeart },
  { value: 'MINISTERIO', label: 'Ministerio', color: '#c084fc', icon: Landmark },
  { value: 'CAFIM', label: 'CAFIM', color: '#f97316', icon: HandHeart },
  { value: 'CAFIM_UAIM', label: 'CAFIM y UAIM', color: '#fb923c', icon: Building2 },
  { value: 'UAIM', label: 'UAIM', color: '#06b6d4', icon: Hospital },
  { value: 'CIAC', label: 'CIAC / Atención integral', color: '#14b8a6', icon: HeartHandshake },
  { value: 'INSTITUTO_MUJER', label: 'Instituto de la Mujer', color: '#8b5cf6', icon: UsersRound },
  { value: 'CENTRO_MUNICIPAL_MUJER', label: 'Centro Municipal de la Mujer', color: '#a855f7', icon: Building },
  { value: 'JUSTICIA_DEFENSORIA', label: 'Justicia / Defensoría', color: '#3b82f6', icon: Scale },
  { value: 'GOBIERNO_LOCAL', label: 'Gobierno local', color: '#64748b', icon: Building2 },
  { value: 'GOBIERNO_REGIONAL', label: 'Enlace regional / Gobernación', color: '#0f766e', icon: MapPinned },
  { value: 'CASA_MUJER', label: 'Casa de la Mujer / Abrigo', color: '#e11d48', icon: HousePlus },
  { value: 'SALUD_MATERNO', label: 'Salud / Materno-infantil', color: '#22c55e', icon: HeartPulse },
  { value: 'BANMUJER', label: 'Banco de la Mujer', color: '#d97706', icon: Banknote },
  { value: 'AUTOGOBIERNO_COMUNAL', label: 'Autogobierno / Comunal', color: '#ec4899', icon: Network },
  { value: 'FUNDACION_ENLACE', label: 'Fundación / Enlace local', color: '#eab308', icon: Handshake },
] as const satisfies readonly {
  value: string
  label: string
  color: string
  icon: LucideIcon
}[]

export type OrganismType = (typeof ORGANISM_TYPE_OPTIONS)[number]['value']
export type MapOrganismType = OrganismType | 'MIXTO'

export const ORGANISM_TYPE_COLORS = ORGANISM_TYPE_OPTIONS.reduce(
  (colors, { value, color }) => {
    colors[value] = color
    return colors
  },
  { MIXTO: '#64748b' } as Record<MapOrganismType, string>,
)

export const getOrganismTypeLabel = (type: MapOrganismType) =>
  ORGANISM_TYPE_OPTIONS.find((option) => option.value === type)?.label ?? 'Varios tipos'
