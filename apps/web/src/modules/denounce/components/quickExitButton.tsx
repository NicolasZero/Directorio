import { LogOut } from "lucide-react";

export function QuickExitButton() {
    return (
        <button
            type="button"
            className="fixed right-4 top-4 z-100 inline-flex py-1 items-center gap-2 rounded-full bg-red-700 px-4 text-sm font-semibold text-white shadow-lg ring-1 ring-white/70 transition-colors hover:bg-red-800 focus-visible:outline-none focus-visible:ring-4 focus-visible:ring-red-300"
            aria-label="Salir rápidamente a Google"
            title="Salir de esta página"
            onClick={() => window.location.replace('https://www.google.com')}
        >
            <LogOut aria-hidden="true" className="size-4" />
            <span>Ir a Google</span>
        </button>
    )
}