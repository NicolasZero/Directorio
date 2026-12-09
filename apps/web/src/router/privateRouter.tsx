import { Routes, Route, Navigate } from 'react-router'
import React from 'react'
import Loading from '@/components/loading.tsx'
import { useAuth } from '@/context/authContext.tsx'

const HomeAdminPage = React.lazy(() => import('@/modules/home/page/homeAdminPage.tsx'))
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
                <Route path='inicio' element={isAdministrator ? <HomeAdminPage /> : <Navigate to={homePath} replace />} />
                <Route path="directorio" element={isAdministrator || isDirectoryManager ? <EditDirectory /> : <Navigate to={homePath} replace />} />
                <Route path="directorio/nuevo" element={isDirectoryManager ? <DirectoryForm /> : <Navigate to={homePath} replace />} />
                <Route path="directorio/editar/:id" element={isDirectoryManager ? <DirectoryForm /> : <Navigate to={homePath} replace />} />
                <Route path='clases' element={isAdministrator ? <EditClass /> : <Navigate to={homePath} replace />} />
                <Route path='clases/nuevo' element={isAdministrator ? <ClassForm /> : <Navigate to={homePath} replace />} />
                <Route path='clases/editar/:id' element={isAdministrator ? <ClassForm /> : <Navigate to={homePath} replace />} />
                <Route path='noticias' element={isAdministrator || isNewsManager ? <NewsAdminList /> : <Navigate to={homePath} replace />} />
                <Route path='denuncias' element={isAdministrator ? <DenounceList /> : <Navigate to={homePath} replace />} />
                <Route path='noticias/nuevo' element={isNewsManager ? <NewsForm /> : <Navigate to={homePath} replace />} />
                <Route path='noticias/editar/:id' element={isNewsManager ? <NewsForm /> : <Navigate to={homePath} replace />} />
                <Route path='archivos' element={isAdministrator || isNewsManager ? <FileManager /> : <Navigate to={homePath} replace />} />
                <Route path='usuarios' element={isAdministrator ? <UserList /> : <Navigate to={homePath} replace />} />
                <Route path='about' element={isAdministrator ? <EditAbout /> : <Navigate to={homePath} replace />} />
            </Route>
            <Route path="*" element={<Navigate to={homePath} replace />} />
        </Routes>
    )
}