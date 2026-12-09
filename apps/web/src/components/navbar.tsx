import { useState } from "react";
import { NavLink, useNavigate } from "react-router";
import { Menu, X, LogOut, ChevronDownIcon } from "lucide-react";
import { ModeToggle } from "./mode-toggle";
import { useAuth } from "@/context/authContext";
import { Button } from "./ui/button";
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuTrigger } from '@/components/ui/dropdown-menu'

const Navbar = () => {
    const [isOpen, setIsOpen] = useState(false);
    const toggleMenu = () => setIsOpen(!isOpen);

    const { logout, user, status } = useAuth();
    const navigate = useNavigate();

    const handleLogout = async () => {
        await logout();
        navigate("/auth/login");
    };

    const publicLinks = [
        { name: "Inicio", path: "/" },
        { name: "Directorio", path: "/directorio" },
        { name: "Mapa", path: "/mapa" },
        { name: "Noticias", path: "/noticias" },
        { name: "Aprendizaje", path: "/clases" },
        { name: "Conócenos", path: "/conocenos" },
        { name: "Denuncia en linea", path: "/denuncia"}
    ];

    const adminLinks = [
        { name: "Panel principal", path: "/admin/inicio", adminOnly: false },
        { name: "Directorio", path: "/admin/directorio", adminOnly: false },
        { name: "Gestión de Accesos", path: "/admin/usuarios", adminOnly: true },
        { name: "Aprendizaje", path: "/admin/clases", adminOnly: false },
        { name: "Noticias", path: "/admin/noticias", adminOnly: false },
        { name: "Archivos", path: "/admin/archivos", adminOnly: false },
        { name: "Descripción", path: "/admin/about", adminOnly: false },
        { name: "Denuncias", path: "/admin/denuncias", adminOnly: true },
    ];
    const visibleAdminLinks = adminLinks.filter((link) => {
        if (user?.role === 'Administrador') return true
        if (user?.role === 'Noticia') return ['/admin/noticias', '/admin/archivos'].includes(link.path)
        if (user?.role === 'Directorio') return link.path === '/admin/directorio'
        return false
    })

    const canAccessAdmin = status === 'authenticated' && visibleAdminLinks.length > 0

    return (
        <nav className="bg-linear-to-r from-violet-800 dark:from-violet-950 dark:to-violet-600 to-violet-400 text-white px-4 py-2 relative z-50">
            <div className="flex justify-between items-center w-full">
                {/* Mobile Menu Button */}
                <button
                    className="md:hidden p-2 -ml-2 rounded-md hover:bg-black/20 focus:outline-none transition-colors"
                    onClick={toggleMenu}
                    aria-label={isOpen ? "Cerrar menú" : "Abrir menú"}
                    aria-expanded={isOpen}
                    aria-controls="mobile-navigation"
                >
                    {isOpen ? <X size={24} /> : <Menu size={24} />}
                </button>

                {/* Desktop Menu */}
                <ul className="hidden min-w-0 flex-1 flex-row items-center gap-1 overflow-x-auto md:flex">
                    {publicLinks.map((link) => (
                        <li key={link.path}>
                            <NavLink
                                className={({ isActive }) =>
                                    `rounded-md px-4 py-2 block transition-colors duration-200 hover:bg-black/20 ${isActive ? "bg-black/20 font-medium" : ""}`
                                }
                                to={link.path}
                            >
                                {link.name}
                            </NavLink>
                        </li>
                    ))}
                    {canAccessAdmin && (

                        <li>
                            <DropdownMenu>
                                <DropdownMenuTrigger asChild className="px-4 py-2 transition-colors duration-200 hover:bg-black/20 rounded-md">
                                    <button className="flex items-center gap-1 focus:outline-none">
                                        Administrar <ChevronDownIcon className="w-4 h-4" />
                                    </button>
                                </DropdownMenuTrigger>
                                <DropdownMenuContent>
                                    {visibleAdminLinks.map((link) => (
                                        <DropdownMenuItem key={link.path} asChild>
                                            <NavLink to={link.path}>{link.name}</NavLink>
                                        </DropdownMenuItem>
                                    ))}
                                </DropdownMenuContent>
                            </DropdownMenu>
                        </li>
                    )}
                </ul>

                {/* Right section: theme toggle + admin actions */}
                <div className="ml-auto flex items-center gap-2">
                    {canAccessAdmin && (
                        <p className="text-white text-sm hidden md:block">
                            Hola, {user?.nombre}
                        </p>
                    )}
                    <ModeToggle />
                    {canAccessAdmin && (
                        <Button
                            onClick={handleLogout}
                            variant="outline"
                            className="text-accent-foreground border-none"
                            title="Cerrar sesión"
                        >
                            <LogOut />
                        </Button>
                    )}
                </div>
            </div>

            {/* Mobile Menu Dropdown */}
            {isOpen && (
                <div id="mobile-navigation" className="md:hidden absolute top-full left-0 w-full bg-violet-700 dark:bg-violet-900 shadow-xl border-t border-white/10 flex flex-col">
                    <ul className="flex flex-col">
                        {publicLinks.map((link) => (
                            <li key={link.path} className="px-3">
                                <NavLink
                                    className={({ isActive }) =>
                                        `px-6 py-4 block transition-colors duration-200 hover:bg-black/20 rounded-xl ${isActive ? "bg-black/20 font-medium" : ""}`
                                    }
                                    to={link.path}
                                    onClick={() => setIsOpen(false)}
                                >
                                    {link.name}
                                </NavLink>
                            </li>
                        ))}
                        {canAccessAdmin && (
                            <li className="px-3">
                                <DropdownMenu>
                                    <DropdownMenuTrigger asChild className="px-4 py-2 transition-colors duration-200 hover:bg-black/20 rounded-md">
                                        <button className="flex items-center gap-1 focus:outline-none">
                                            Administrar <ChevronDownIcon className="w-4 h-4" />
                                        </button>
                                    </DropdownMenuTrigger>
                                    <DropdownMenuContent>
                                        {visibleAdminLinks.map((link) => (
                                            <DropdownMenuItem key={link.path} onClick={() => setIsOpen(false)}>
                                                <NavLink to={link.path}>{link.name}</NavLink>
                                            </DropdownMenuItem>
                                        ))}
                                    </DropdownMenuContent>
                                </DropdownMenu>
                            </li>
                        )}
                    </ul>
                </div>
            )}
        </nav>
    );
};

export default Navbar;
