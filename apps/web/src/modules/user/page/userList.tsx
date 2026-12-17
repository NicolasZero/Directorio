import { useEffect, useMemo, useState } from 'react'
import { Card, CardContent } from '@/components/ui/card'
import { Badge } from '@/components/ui/badge'
import { Dialog } from '@/components/ui/dialog'
import { Input } from '@/components/ui/input'
import { Button } from '@/components/ui/button'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { Plus, Search } from 'lucide-react'
import { type UserEntry, type UserForm } from '@/modules/user/schemes/userSchemes'
import AddUserModal from '@/modules/user/components/addUserModal'
import { validateForm } from '@/modules/user/hooks/useValidateForm'
import UserTable from '../components/userTable'

const PAGE_SIZE = 10

const initialFormState: UserForm = {
  id: '',
  cedula: '',
  nombre: '',
  apellido: '',
  email: '',
  username: '',
  telefono: '',
  password: '',
  password_confirmation: '',
  rol: '',
  status: '1',
}

export default function UserList() {
  const [users, setUsers] = useState<UserEntry[]>([])
  const [loading, setLoading] = useState<boolean>(true)
  const [error, setError] = useState<string | null>(null)
  const [message, setMessage] = useState<string>('')
  const [showDeleteDialog, setShowDeleteDialog] = useState(false)
  const [showFormDialog, setShowFormDialog] = useState(false)
  const [isEditing, setIsEditing] = useState(false)
  const [userForm, setUserForm] = useState<UserForm>(initialFormState)
  const [formError, setFormError] = useState<string | null>(null)
  const [submitting, setSubmitting] = useState(false)
  const [userToDelete, setUserToDelete] = useState<UserEntry | null>(null)
  const [deletingUserId, setDeletingUserId] = useState<string | null>(null)
  const [search, setSearch] = useState<string>('')
  const [roleFilter, setRoleFilter] = useState<string>('Todas')
  const [page, setPage] = useState<number>(1)

  const loadUsers = async () => {
    setLoading(true)
    setError(null)
    setMessage('')

    try {
      const response = await fetch('/api/user')
      const data = await response.json()

      if (!response.ok) {
        throw new Error(data?.error || 'Error al cargar usuarios')
      }

      setUsers(data?.data || [])
    } catch (fetchError) {
      console.error(fetchError)
      setError('No se pudieron cargar los usuarios. Intenta de nuevo más tarde.')
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    loadUsers()
  }, [])

  const filteredUsers = useMemo(() => {
    const query = search.trim().toLowerCase()
    return users.filter((user) =>
      (roleFilter === 'Todas' || user.rol === roleFilter) &&
      (!query || [user.nombre, user.username].join(' ').toLowerCase().includes(query))
    )
  }, [users, search, roleFilter])

  const pageCount = Math.max(1, Math.ceil(filteredUsers.length / PAGE_SIZE))
  const currentPage = page > pageCount ? pageCount : page

  const currentPageUsers = filteredUsers.slice((currentPage - 1) * PAGE_SIZE, currentPage * PAGE_SIZE)

  const resetForm = () => {
    setUserForm(initialFormState)
    setFormError(null)
  }

  const openCreateDialog = () => {
    resetForm()
    setIsEditing(false)
    setShowFormDialog(true)
  }

  const openEditDialog = (user: UserEntry) => {
    setUserForm({
      id: user.id,
      cedula: String(user.cedula),
      nombre: user.nombre,
      apellido: user.apellido,
      email: user.email,
      username: user.username,
      telefono: user.telefono,
      password: '',
      password_confirmation: '',
      rol: user.rol_id,
      status: String(user.status_id),
    })
    setIsEditing(true)
    setFormError(null)
    setShowFormDialog(true)
  }

  const closeFormDialog = () => {
    setShowFormDialog(false)
    setFormError(null)
  }

  const openDeleteDialog = (user: UserEntry) => {
    setUserToDelete(user)
    setShowDeleteDialog(true)
    setError(null)
    setMessage('')
  }

  const closeDeleteDialog = () => {
    setShowDeleteDialog(false)
    setUserToDelete(null)
  }


  const handleFormSubmit = async () => {
    const validationError = validateForm(userForm, isEditing)
    if (validationError) {
      setFormError(validationError)
      return
    }

    setSubmitting(true)
    setFormError(null)
    setError(null)
    setMessage('')

    const payload: Record<string, unknown> = {
      cedula: Number(userForm.cedula),
      nombre: userForm.nombre.trim(),
      apellido: userForm.apellido.trim(),
      email: userForm.email.trim(),
      username: userForm.username.trim(),
      telefono: userForm.telefono.trim(),
      rol: userForm.rol.trim(),
      status_id: Number(userForm.status),
    }

    if (userForm.password.trim()) {
      payload.password = userForm.password.trim()
    }

    if (isEditing) {
      payload.id = userForm.id
    }

    try {
      const response = await fetch('/api/user', {
        method: isEditing ? 'PUT' : 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      })
      const data = await response.json()

      if (!response.ok) {
        throw new Error(data?.error || 'Error al guardar el usuario')
      }

      const savedUser = data?.data
      if (savedUser) {
        if (isEditing) {
          setUsers((current) => current.map((user) => (user.id === savedUser.id ? savedUser : user)))
          setMessage('Usuario actualizado correctamente.')
        } else {
          setUsers((current) => [savedUser, ...current])
          setMessage('Usuario creado correctamente.')
        }
      } else {
        await loadUsers()
        setMessage(isEditing ? 'Usuario actualizado correctamente.' : 'Usuario creado correctamente.')
      }

      setShowFormDialog(false)
      resetForm()
    } catch (submitError) {
      console.error(submitError)
      setFormError(submitError instanceof Error ? submitError.message : 'No se pudo guardar el usuario. Intenta de nuevo.')
    } finally {
      setSubmitting(false)
    }
  }

  const handleDelete = async () => {
    if (!userToDelete) return

    setShowDeleteDialog(false)
    setDeletingUserId(userToDelete.id)
    setError(null)
    setMessage('')

    try {
      const response = await fetch(`/api/user/${userToDelete.id}`, {
        method: 'DELETE',
      })
      const data = await response.json()

      if (!response.ok) {
        throw new Error(data?.error || 'Error al eliminar el usuario')
      }

      setUsers((current) => current.filter((user) => user.id !== userToDelete.id))
      setMessage('Usuario eliminado correctamente.')
    } catch (deleteError) {
      console.error(deleteError)
      setError('No se pudo eliminar el usuario. Intenta de nuevo más tarde.')
    } finally {
      setDeletingUserId(null)
      setUserToDelete(null)
    }
  }

  return (
    <div className="min-h-screen">
      <section className="bg-linear-to-br from-violet-100 dark:from-violet-950/80 via-white dark:via-black to-violet-100/50 dark:to-violet-950/30 py-6 px-4 mb-6">
        <div className="container mx-auto max-w-4xl text-center">
          <Badge variant="outline" className="mb-4 bg-violet-100 dark:bg-violet-900 dark:text-violet-50 text-violet-700">
            Gestión de Accesos
          </Badge>
          <h1 className="text-3xl md:text-4xl font-bold mb-3 text-foreground">
            Administración de cuentas y roles de acceso.
          </h1>
          <p className="text-lg text-muted-foreground">
            Administra cuentas de usuario y roles de acceso.
          </p>
        </div>
      </section>

      <section className="container mx-auto px-4">
        <div className="grid gap-4 md:grid-cols-[1fr_auto_auto] md:items-end mb-4">
          <div>
            <p className="text-sm text-muted-foreground">Total de usuarios</p>
            <p className="text-3xl font-bold text-violet-600">{users.length}</p>
            <p className="text-sm text-muted-foreground mt-1">
              {filteredUsers.length} resultado{filteredUsers.length !== 1 ? 's' : ''} encontrados
            </p>
          </div>
          <div>
            <Button size="lg" className="text-base font-bold bg-violet-600 hover:bg-violet-700" onClick={openCreateDialog}>
              Agregar usuario
              <Plus className="h-4 w-4 ml-2" />
            </Button>
          </div>
          <div className="flex flex-col gap-3 sm:flex-row sm:items-center justify-end">
            <label className="relative w-full max-w-sm">
              <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input
                value={search}
                name="search"
                onChange={(event) => {
                  setSearch(event.target.value)
                  setPage(1)
                }}
                placeholder="Buscar por nombre o usuario"
                className="pl-9"
                title="Buscar por nombre o usuario"
              />
            </label>
              <Select
                value={roleFilter}
                onValueChange={(value) => {
                  setRoleFilter(value)
                  setPage(1)
                }}
              >
                <SelectTrigger aria-label="Filtrar usuarios por rol" className="w-full sm:w-44">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="Todas">Todos los roles</SelectItem>
                  <SelectItem value="Administrador">Administrador</SelectItem>
                  <SelectItem value="Noticia">Noticia</SelectItem>
                  <SelectItem value="Directorio">Directorio</SelectItem>
                </SelectContent>
              </Select>
            <Button
              variant="outline"
              size="sm"
              onClick={() => {
                setSearch('')
                setRoleFilter('Todas')
                setPage(1)
              }}
            >
              Limpiar
            </Button>
          </div>
        </div>

        {message && (
          <div className="mb-4 rounded-3xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-700">
            {message}
          </div>
        )}

        <AddUserModal
          showFormDialog={showFormDialog}
          isEditing={isEditing}
          closeFormDialog={closeFormDialog}
          handleFormSubmit={handleFormSubmit}
          formError={formError}
          submitting={submitting}
          userForm={userForm}
          setUserForm={setUserForm}
        />

        <Dialog
          open={showDeleteDialog}
          title="Eliminar usuario"
          description={userToDelete ? `¿Estás seguro de eliminar al usuario “${userToDelete.username}”?` : ''}
          confirmText="Eliminar"
          cancelText="Cancelar"
          onClose={closeDeleteDialog}
          onConfirm={handleDelete}
          loading={deletingUserId !== null}
        />

        {loading ? (
          <Card className="shadow-sm">
            <CardContent className="text-center py-10">
              <p className="font-medium">Cargando usuarios...</p>
            </CardContent>
          </Card>
        ) : error ? (
          <Card className="shadow-sm">
            <CardContent className="text-center py-10">
              <p className="text-foreground font-medium">{error}</p>
            </CardContent>
          </Card>
        ) : users.length === 0 ? (
          <Card className="shadow-sm">
            <CardContent className="text-center py-10">
              <p className="font-medium">No hay usuarios disponibles.</p>
            </CardContent>
          </Card>
        ) : (
          <Card className="shadow-sm">
            <CardContent className="p-0 overflow-hidden">
              <UserTable
                openEditDialog={openEditDialog}
                openDeleteDialog={openDeleteDialog}
                deletingUserId={deletingUserId}
                currentPageUsers={currentPageUsers}
              />
            </CardContent>
            <div className="flex flex-col gap-3 border-t bg-muted/50 px-4 py-3 sm:flex-row sm:items-center sm:justify-between">
              <p className="text-sm text-muted-foreground">
                Mostrando {currentPageUsers.length} de {filteredUsers.length} resultados
              </p>
              <div className="inline-flex flex-wrap items-center gap-2">
                <Button
                  variant="outline"
                  size="sm"
                  disabled={currentPage <= 1}
                  onClick={() => setPage((value) => Math.max(1, value - 1))}
                >
                  Anterior
                </Button>
                {Array.from({ length: pageCount }, (_, index) => (
                  <Button
                    key={index}
                    variant={currentPage === index + 1 ? 'secondary' : 'outline'}
                    size="sm"
                    onClick={() => setPage(index + 1)}
                  >
                    {index + 1}
                  </Button>
                ))}
                <Button
                  variant="outline"
                  size="sm"
                  disabled={currentPage >= pageCount}
                  onClick={() => setPage((value) => Math.min(pageCount, value + 1))}
                >
                  Siguiente
                </Button>
              </div>
            </div>
          </Card>
        )}
      </section>
    </div>
  )
}
