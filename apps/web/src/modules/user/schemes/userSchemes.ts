export type UserEntry = {
    id: string
    cedula: number
    nombre: string
    apellido: string
    email: string
    telefono: string
    username: string
    rol_id: string
    status_id: number
    rol: string
    status: string
}

export type UserForm = {
    id: string
    cedula: string
    nombre: string
    apellido: string
    email: string
    username: string
    telefono: string
    password: string
    password_confirmation: string
    rol: string
    status: string
}