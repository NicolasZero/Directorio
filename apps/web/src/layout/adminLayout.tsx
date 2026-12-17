import { Outlet, useLocation } from "react-router"
import Header from "@/components/header"
import Navbar from "@/components/navbar";
import BackArrowButton from "@/components/backArrowButton"
import { useAuth } from "@/context/authContext"
import { getAdminModules } from "@/modules/home/data/adminModules"

const AdminLayout = () => {
    const { user } = useAuth()
    const { pathname } = useLocation()
    const availableModules = getAdminModules(user?.role)
    const canReturnToModuleSelection = pathname !== '/admin/about' &&
        availableModules.length > 1 &&
        availableModules.some((module) => module.path === pathname)

    return (
        <div className="min-h-screen w-full flex flex-col">
            <Header />
            <Navbar />
            <main className="relative w-full flex-1 pb-3">
                {canReturnToModuleSelection && (
                    <div className="absolute left-4 top-2 z-10 md:left-8 md:top-4">
                        <BackArrowButton
                            to="/admin/accesos"
                            ariaLabel="Volver a la selección de módulos"
                        />
                    </div>
                )}
                <div className={canReturnToModuleSelection ? "admin-module-content-with-back-arrow" : undefined}>
                    <Outlet />
                </div>
            </main>
            <footer className="p-4 bg-violet-700 dark:bg-violet-950">
                <p className="text-center text-violet-50 dark:text-violet-100">© Copyright {new Date().getFullYear()} Inamujer. Oficina de Sistema y Tecnología de la Información</p>
            </footer>
        </div>
    )
}

export default AdminLayout