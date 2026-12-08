# Navegación — HelpDesk Enterprise

> Fuente: `frontend/src/components/layout/admin-navigation.ts` (~920 líneas), `admin-sidebar.tsx`, `admin-breadcrumbs.tsx`, `global-search-bar.tsx`, `admin-shell.tsx`.

## Modelo de navegación

La navegación administrativa se define en un único archivo de datos: `frontend/src/components/layout/admin-navigation.ts`.

```ts
// Tipos (nombres reales)
interface AdminNavItem {
  label: string;
  href: string;
  permissions: string[];  // basta UNO para ver el ítem
  // + opciones de sección/colapsable
}
interface AdminNavSection { /* título + items: AdminNavItem[] */ }
export const ADMIN_NAV_SECTIONS: AdminNavSection[];
```

Funciones exportadas (usar, no reimplementar):
- `canAccessNavItem(item, hasPermission)` — ¿el usuario puede ver el ítem?
- `filterAuthorizedSections(hasPermission)` — filtra secciones/ítems por permisos del `useAuthStore`.
- `isNavItemActive(pathname, item)` — ruta activa (con rutas reservadas `RESERVED_KB_ROUTES`, `RESERVED_PROBLEM_ROUTES`, `RESERVED_SERVICE_CATALOG_ROUTES`).
- `findSectionForPath(pathname)` — sección actual (resalta el acordeón del sidebar).
- `buildBreadcrumbs(pathname, overrides?)` — migas de pan base.

## Secciones del sidebar (9 grupos, ítems reales)

1. **Inicio** — Dashboard (`/dashboard`), Notificaciones (`/notificaciones`)
2. **Service Desk** — Tickets (`/tickets`), Equipos de soporte (`/equipos`), Catálogos de tickets (`/configuracion/tickets`)
3. **Problem Management** — Problemas, Errores conocidos, Analíticas de problemas
4. **Gestión de Cambios** — Solicitudes de cambio, Calendario de cambios, Comité CAB/ECAB, Plantillas estándar, Ventanas y blackout, Analíticas de cambios
5. **Catálogo de Servicios** — Servicios y versiones, Categorías del catálogo, Solicitudes de servicio, Aprobaciones pendientes, Analíticas del catálogo
6. **Gestión del conocimiento** — Artículos, Categorías, Etiquetas, Revisiones editoriales, Analíticas de conocimiento
7. **Activos TI** — Inventario + 10 subrutas (`/inventario/*`: categorías, ubicaciones, proveedores, garantías, contratos, mantenimientos, software, licencias, importar, reportes)
8. **Operaciones** — Políticas SLA, Reportes SLA, Calendarios laborales, Automatizaciones
9. **Integraciones** — NetPulse
10. **Administración** — Usuarios, Roles y permisos, Departamentos, Comunicaciones y correo, Plantillas de correo, Organización y configuración

**Regla:** cada ítem declara sus `permissions`; el sidebar solo muestra lo autorizado. **Nunca** agregar un ítem sin permisos.

## Sidebar (`admin-sidebar.tsx`)

```ts
export interface SidebarCounts { ticketsOpen?: number; kbPending?: number; notificationsUnread?: number }
interface AdminSidebarProps {
  orgName: string; user: CurrentUserDto; sections: AdminNavSection[];
  counts: SidebarCounts; collapsed: boolean; onToggleCollapse: () => void;
  onNavigate?: () => void; onLogout: () => void; showCollapseControl?: boolean;
}
```

- Fondo oscuro fijo `bg-slate-950`; secciones acordeón con `grid-rows` animado.
- Badges numéricos de conteo ("99+" si >99).
- Modo colapsado (`w-[72px]`): **flyout flotante** (fixed, left 76px) con los ítems de la sección y tooltips al hover.
- Pie: link a `/portal` y perfil con iniciales del usuario.
- En móvil: drawer temporal (`fixed inset-0 z-50`) que se cierra con `onNavigate` tras cada click.

## Header (`admin-shell.tsx`)

- Trigger móvil (`Menu`) + toggle de colapso (`PanelLeft`).
- `AdminBreadcrumbs` (ver abajo).
- `GlobalSearchBar` (ver abajo).
- Link de ayuda.
- **Popover de notificaciones**: query `["notifications"]` con `refetchInterval: 30_000`, mutation `markAsRead`.
- **Menú de perfil**: nombre, email, roles como `Badge`, zona horaria, logout.

## Breadcrumbs (`admin-breadcrumbs.tsx`)

- Dinámicos: resuelven etiquetas de entidades (nº de folio · asunto) desde la caché de TanStack Query: `["ticket-detail", id]`, y equivalente para activos, artículos KB, problemas, errores conocidos, cambios, CAB.
- Se suscriben al `QueryCache` para re-renderizar cuando la entidad carga.
- Construidos con `buildBreadcrumbs(pathname, overrides?)` + `findSectionForPath`.

## Búsqueda global (`global-search-bar.tsx`)

- Oculta en `<md`; debounce 250 ms; atajo **Ctrl/Cmd+K**; cierra con Escape o clic externo.
- Lanza `Promise.allSettled` contra: `ticketsApi.list`, `knowledgeApi.searchAdminPaged`, `assetsApi.list`, `problemsApi.list`, `knownErrorsApi.list`, `changesApi.list` (pageSize 3–4) **según permisos del usuario**.
- Iconos por tipo: ticket azul, problema rose, cambio indigo, error conocido purple, artículo emerald, activo amber.

## Navegación del portal

`PortalShell`: nav horizontal blanca sticky — Inicio (`/portal`), Servicios, Mis servicios, Mis solicitudes, Mis equipos, Nueva solicitud, Centro de ayuda (`/portal/ayuda`), Mi perfil. Popover de notificaciones y logout.

## Reglas para nuevas pantallas

1. Registrar la ruta en `ADMIN_NAV_SECTIONS` con `permissions` correctos (basta uno para verse).
2. Si la sección tiene páginas "hermanas" con rutas reservadas (detalle/nuevo/editar), agregarlas al array `RESERVED_*_ROUTES` correspondiente o crear uno nuevo, para que el ítem activo del sidebar sea correcto.
3. Los breadcrumbs se generan solos; solo pasa `overrides` si la etiqueta base necesita personalización.
4. Navegación programática: `useRouter` de Next (`router.push`, `router.replace`), nunca `<a href>` interno.
5. Conteos de sidebar: si el módulo nuevo aporta un conteo pendiente, extender `SidebarCounts` y la query correspondiente en `admin-shell.tsx`.
