import { Routes, Route, Navigate } from 'react-router'
import React from 'react'
import Loading from '@/components/loading.tsx'
import { useAuth } from '@/context/authContext.tsx'

const HomeAdminPage = React.lazy(() => import('@/modules/home/page/homeAdminPage.tsx'))
const AdminAccessPage = React.lazy(() => import('@/modules/home/page/adminAccessPage.tsx'))
const EditDirectory = React.lazy(() => import('@/modules/directory/page/directoryList'))
const DirectoryForm = React.lazy(() => import('@/modules/directory/page/addDirectory.tsx'))
const EditClass = React.lazy(() => import('@/modules/classes/page/classList'))
const ClassForm = React.lazy(() => import('@/modules/classes/page/addClass.tsx'))
const NewsAdminList = React.lazy(() => import('@/modules/news/page/newsAdminList.tsx'))
const DenounceList = React.lazy(() => import('@/modules/denounce/page/denounceList.tsx'))
const NewsForm = React.lazy(() => import('@/modules/news/page/newsForm.tsx'))
const UserList = React.lazy(() => import('@/modules/user/page/userList.tsx'))
const FileManager = React.lazy(() => import('@/modules/files/pages/fileManager.tsx'))
const AdminLayout = React.lazy(() => import('@/layout/adminLayout.tsx'))
const EditAbout = React.lazy(() => import('@/modules/about/page/editAbout.tsx'))
const NotFound = React.lazy(() => import('@/components/not-found.tsx'))

export default function PrivateRouter() {
    const { status, user } = useAuth()
    if (status === 'checking') return <Loading />
    if (status !== 'authenticated') return <Navigate to="/auth/login" replace />

    const isAdministrator = user?.role === 'Administrador'
    const isNewsManager = user?.role === 'Noticia'
    const isDirectoryManager = user?.role === 'Directorio'
    const homePath = isDirectoryManager
        ? '/admin/directorio'
        : isNewsManager
            ? '/admin/noticias'
            : '/admin/inicio'

    return (
        <Routes>
            <Route element={<AdminLayout />}>
                <Route index element={<Navigate to="/admin/inicio" replace />} />
                <Route path='inicio' element={<HomeAdminPage />} />
                <Route path='accesos' element={
                    isDirectoryManager
                        ? <Navigate to="/admin/directorio" replace />
                        : isAdministrator || isNewsManager
                            ? <AdminAccessPage />
                            : <NotFound accessDenied returnTo={homePath} />
                } />
                <Route path="directorio" element={isAdministrator || isDirectoryManager ? <EditDirectory /> : <NotFound accessDenied returnTo={homePath} />} />
                <Route path="directorio/nuevo" element={isDirectoryManager ? <DirectoryForm /> : <NotFound accessDenied returnTo={homePath} />} />
                <Route path="directorio/editar/:id" element={isDirectoryManager ? <DirectoryForm /> : <NotFound accessDenied returnTo={homePath} />} />
                <Route path='clases' element={isAdministrator ? <EditClass /> : <NotFound accessDenied returnTo={homePath} />} />
                <Route path='clases/nuevo' element={isAdministrator ? <ClassForm /> : <NotFound accessDenied returnTo={homePath} />} />
                <Route path='clases/editar/:id' element={isAdministrator ? <ClassForm /> : <NotFound accessDenied returnTo={homePath} />} />
                <Route path='noticias' element={isAdministrator || isNewsManager ? <NewsAdminList /> : <NotFound accessDenied returnTo={homePath} />} />
                <Route path='denuncias' element={isAdministrator ? <DenounceList /> : <NotFound accessDenied returnTo={homePath} />} />
                <Route path='noticias/nuevo' element={isNewsManager ? <NewsForm /> : <NotFound accessDenied returnTo={homePath} />} />
                <Route path='noticias/editar/:id' element={isNewsManager ? <NewsForm /> : <NotFound accessDenied returnTo={homePath} />} />
                <Route path='archivos' element={isAdministrator || isNewsManager ? <FileManager /> : <NotFound accessDenied returnTo={homePath} />} />
                <Route path='usuarios' element={isAdministrator ? <UserList /> : <NotFound accessDenied returnTo={homePath} />} />
                <Route path='about' element={isAdministrator ? <EditAbout /> : <NotFound accessDenied returnTo={homePath} />} />
            </Route>
            <Route path="*" element={<NotFound />} />
        </Routes>
    )
}