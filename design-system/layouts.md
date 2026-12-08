# Layouts — HelpDesk Enterprise

> Fuente: `frontend/src/app/layout.tsx`, `frontend/src/app/(admin)/layout.tsx`, `frontend/src/app/portal/layout.tsx`, `frontend/src/components/layout/*`.

## Estructura de la aplicación Next.js (App Router)

```
src/app/
├── layout.tsx              # Raíz: fuentes Geist, <html lang="es-MX">, <Providers>
├── page.tsx                # redirect("/dashboard")
├── login/page.tsx          # Login administrativo
├── (admin)/                # Grupo de rutas del panel administrativo
│   ├── layout.tsx          # <AdminShell> dentro de <Suspense>
│   └── ... 63 páginas      # /dashboard, /tickets, /activos, /cambios, ...
└── portal/                 # Portal de Autoservicio (rutas públicas + privadas)
    ├── layout.tsx          # <PortalShell>
    └── ... 15 páginas
```

- `(admin)` es un **route group** (no afecta la URL).
- **No existe `middleware.ts`**: el guard de autenticación es 100% client-side en `AdminShell`/`PortalShell`.
- `Providers` (`frontend/src/components/providers.tsx`) monta `QueryClientProvider` (TanStack Query) + `SessionHydrator` (llama `authApi.me()`, setea sesión en el store Zustand y la cookie CSRF `helpdesk_csrf`).

## AdminShell — el layout administrativo (ADR-013)

**Archivo:** `frontend/src/components/layout/admin-shell.tsx`

Viewport fijo (`100dvh`) con scroll único en el área de contenido (ADR-013: el sidebar no debe desplazarse con el contenido):

```
┌────────────────────────────────────────────────────────┐
│ Header (h-16, shrink-0)                                │
│ [menú móvil] [toggle colapso] [breadcrumbs]            │
│ [búsqueda global Ctrl+K] [ayuda] [notif] [perfil]       │
├──────────┬─────────────────────────────────────────────┤
│ Sidebar  │ main (min-h-0 flex-1 overflow-y-auto         │
│ (aside)  │      p-4 lg:p-8)                             │
│ scroll   │                                              │
│ propio   │        CONTENIDO DE PÁGINA                   │
└──────────┴─────────────────────────────────────────────┘
```

Estructura: contenedor `flex h-dvh` (overflow oculto), `<header>` con `shrink-0`, `<aside>` con scroll interno propio, `<main>` con `min-h-0 flex-1 overflow-y-auto p-4 lg:p-8`.

Comportamientos verificados:
- **Guard de sesión**: si tras hidratación `!user` → `router.replace("/login")`; mientras tanto muestra spinner "Verificando sesión segura...".
- **Colapso del sidebar**: `w-64` (expandido) ↔ `w-[72px]` (colapsado), persistido en `localStorage["helpdesk.sidebar.collapsed"]` y sincronizado entre pestañas con evento custom `"helpdesk:sidebar-collapsed"` + `useSyncExternalStore`.
- **Header móvil**: trigger `Menu` y drawer lateral `fixed inset-0 z-50 lg:hidden` con overlay.
- **Queries del shell**: `["organization-settings"]`, `["ticket-stats"]`, `["kb-analytics-sidebar"]`, `["notifications"]` (polling `refetchInterval: 30_000`) — condicionadas a permisos.
- **Perfil**: popover con roles en `Badge`, zona horaria y logout.

## PortalShell — layout del portal

**Archivo:** `frontend/src/components/layout/portal-shell.tsx`

- Header sticky blanco, contenedor centrado `max-w-6xl`.
- Nav horizontal: Inicio, Servicios, Mis servicios, Mis solicitudes, Mis equipos, Nueva solicitud, Centro de ayuda, Mi perfil + popover de notificaciones.
- Rutas públicas (`PUBLIC_PORTAL_ROUTES`): `/portal/login`, `/portal/registro`, `/portal/recuperar`, `/portal/restablecer`, `/portal/ayuda`. Sin usuario en ruta privada → redirect a `/portal/login`.
- Monta `useTicketSignalR()` para invalidaciones en vivo (portal de solicitante).

## Layout de página típico (patrón a replicar)

Las páginas admin siguen este esqueleto (ver `frontend/src/app/(admin)/tickets/page.tsx`):

```tsx
<div className="space-y-6">
  {/* Encabezado: título + descripción + acciones (Button "Nuevo...") */}
  <div className="flex items-center justify-between">
    <div>
      <h1 className="text-2xl font-bold">Tickets</h1>
      <p className="text-sm text-muted-foreground">Descripción…</p>
    </div>
    <Button>Nuevo ticket</Button>
  </div>

  {/* Filtros: inputs + selects nativos en una Card o fila flex */}
  {/* Contenido: Table dentro de Card, o grid de Cards para dashboards */}
  {/* Paginación inline: "Página X de Y" + Anterior/Siguiente */}
</div>
```

## Reglas para nuevas pantallas

1. Toda página admin vive bajo `frontend/src/app/(admin)/<sección>/` y usa el esqueleto anterior.
2. No crear layouts anidados con scroll propio: el scroll vive solo en `<main>` del AdminShell.
3. Todo texto en es-MX; título/descripción siempre presentes.
4. Registrar la nueva ruta en `ADMIN_NAV_SECTIONS` (`frontend/src/components/layout/admin-navigation.ts`) con sus permisos para que aparezca en sidebar/breadcrumbs/búsqueda.
5. Las páginas del portal usan el ancho `max-w-6xl` del PortalShell, tono claro y sin sidebar.
