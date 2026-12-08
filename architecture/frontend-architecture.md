# Arquitectura Frontend — HelpDesk Enterprise

> Fuente: `/Users/doker/HelpDeskEnterprise/frontend` (auditoría 2026-12-08, commit `fbd057a`). Este documento describe cómo está construido el frontend para poder replicarlo en un proyecto nuevo con la misma base (Next.js 16 + React 19 + Tailwind 4).

## 1. Estructura de carpetas (exacta)

```
frontend/src/
├── app/                          # App Router (rutas)
│   ├── layout.tsx                # Raíz: fuentes Geist, lang="es-MX", <Providers>
│   ├── page.tsx                  # redirect("/dashboard")
│   ├── globals.css               # ÚNICO archivo de estilos (tokens Tailwind 4)
│   ├── login/page.tsx            # Login administrativo
│   ├── (admin)/                  # GRUPO de rutas del back-office (no afecta URL)
│   │   ├── layout.tsx            # <Suspense><AdminShell>
│   │   └── ...                   # 63 páginas (dashboard, tickets, activos, cambios...)
│   └── portal/                   # Portal público/autoservicio
│       ├── layout.tsx            # <Suspense><PortalShell>
│       └── ...                   # 15 páginas (login, registro, tickets, servicios, ayuda...)
├── components/
│   ├── ui/                       # 8 primitivas reutilizables (ver ../code/ui/)
│   ├── layout/                   # admin-shell, admin-sidebar, admin-navigation.ts,
│   │                             # admin-breadcrumbs, global-search-bar, portal-shell
│   ├── providers.tsx             # QueryClientProvider + SessionHydrator
│   └── assets/ changes/ knowledge/ netpulse/ problems/ service-catalog/   # componentes de módulo
├── features/tickets/             # KanbanBoard, TicketCalendar, CreateTicketDialog
├── hooks/                        # use-ticket-signalr.ts, use-netpulse-signalr.ts
├── lib/                          # api-client.ts (fetch nativo), utils.ts (cn, formatDateMx)
├── services/api.ts               # 34 clientes API agrupados (authApi, ticketsApi, ...)
├── stores/auth-store.ts          # Único store Zustand (sesión + permisos)
└── types/api.ts                  # ~250 interfaces espejo de los DTOs del backend
```

## 2. Decisiones de arquitectura clave

| Decisión | Detalle |
|---|---|
| **App Router con route groups** | `(admin)` agrupa el back-office sin tocar la URL; `portal/` es un segmento real |
| **Sin `middleware.ts`** | El guard de sesión es 100% client-side en los shells (la API impone la seguridad real) |
| **Cliente HTTP: fetch nativo** | NO axios. `apiFetch` en `lib/api-client.ts`: `credentials: "include"`, CSRF header en mutaciones, refresh single-flight en 401 |
| **Estado servidor: TanStack Query** | Todas las llamadas vía `useQuery`/`useMutation`; queryKeys por dominio (`["tickets"]`, `["organization-settings"]`, `["notifications"]` con polling 30s) |
| **Estado cliente: Zustand (1 store)** | Solo `useAuthStore` (user, csrfToken, isHydrated, hasPermission) |
| **Formularios: RHF + zod** en críticos; `useState` + validación de servidor en extensos | Ver `design-system/tables-and-forms.md` |
| **Tipos: espejo de DTOs** | `types/api.ts` con interfaces 1:1 del backend (`PagedResult<T>`, `ApiProblemDetails` RFC 7807) |
| **i18n: es-MX hardcodeado** | Sin next-intl; cadenas en español en el código |
| **Tiempo real: SignalR → invalidación de caché** | Los hooks de SignalR solo invalidan queryKeys de TanStack Query |

## 3. Capa de servicios (`services/api.ts` — 2320 líneas, 34 clientes)

Patrón de cada cliente:

```ts
import { apiFetch } from "@/lib/api-client";

export const ticketsApi = {
  list: (params: TicketListParams) =>
    apiFetch<PagedResult<TicketSummaryDto>>(`/api/tickets?${buildQuery(params)}`),
  getById: (id: string) => apiFetch<TicketDetailDto>(`/api/tickets/${id}`),
  create: (payload: CreateTicketRequest) =>
    apiFetch<TicketDetailDto>("/api/tickets", { method: "POST", body: JSON.stringify(payload) }),
};

// Regla: un cliente por controlador del backend, mismo orden de endpoints,
// DTOs tipados desde types/api.ts, JAMÁS fetch suelto en componentes.
```

## 4. Cliente HTTP (`lib/api-client.ts` — comportamiento exacto)

- `API_BASE_URL = process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:5080"` (única variable de entorno del frontend).
- `ApiError { status, code?, fieldErrors? }` + `resolveHttpErrorMessage(status, problem?)` con mensajes en español para 0/400/401/403/404/409/413/422/429/500/502-504.
- CSRF: en POST/PUT/PATCH/DELETE agrega header `X-CSRF-TOKEN` (desde el store o la cookie `helpdesk_csrf`).
- Refresh single-flight: en 401, un único `attemptTokenRefresh()` (promesa compartida) → `POST /api/auth/refresh` → reintenta la petición original UNA vez (excluye login/refresh/bootstrap).
- Maneja `FormData` (multipart), 204 sin cuerpo, `credentials: "include"` siempre.

## 5. Shell administrativo (el corazón del diseño)

`components/layout/admin-shell.tsx` — ver medidas exactas en `../design-system/responsive-and-mobile.md`:
- `flex h-dvh` + sidebar `hidden lg:flex w-64/w-[72px]` + drawer móvil `lg:hidden w-72 max-w-[85vw]` + header `h-16` + main con scroll único.
- Colapso del sidebar persistido en `localStorage` + `useSyncExternalStore` con evento custom (sincronización multi-pestaña).
- Popovers (notificaciones/perfil) hechos a mano: `useState` + cierre por clic externo/Escape.
- Guard: si `isHydrated && !user` → `router.replace("/login")` + pantalla "Verificando sesión segura...".

## 6. Navegación por datos (`components/layout/admin-navigation.ts`, ~920 líneas)

- `ADMIN_NAV_SECTIONS: AdminNavSection[]` — única fuente de verdad del menú (10 secciones), cada ítem con `permissions: string[]` (basta uno).
- Funciones puras: `filterAuthorizedSections(hasPermission)`, `isNavItemActive`, `findSectionForPath`, `buildBreadcrumbs`.
- Breadcrumbs resuelven etiquetas de entidades desde la caché de TanStack Query (ej. `["ticket-detail", id]` → `HD-2026-000001 · Asunto`).

## 7. Tiempo real

```ts
// hooks/use-ticket-signalr.ts (patrón)
const connection = new signalR.HubConnectionBuilder()
  .withUrl(`${API_BASE_URL}/hubs/tickets`, { withCredentials: true, accessTokenFactory: ... })
  .withAutomaticReconnect()
  .build();
// Cada evento → queryClient.invalidateQueries({ queryKey: [...] })
connection.on("TicketCreated", () => queryClient.invalidateQueries({ queryKey: ["tickets"] }));
```

## 8. Configuración

- `next.config.ts`: `distDir` configurable, `cacheComponents: true`, `partialPrefetching: true`, turbopack CSS con `@tailwindcss/turbopack`.
- `tsconfig.json`: `paths {"@/*": ["./src/*"]}`, `strict: true`, `moduleResolution: "bundler"`.
- `.env`: solo `NEXT_PUBLIC_API_URL`.
- ESLint flat config con `eslint-config-next`.

## 9. Pruebas E2E (Playwright)

- `playwright.config.ts`: `workers: 1`, `fullyParallel: false`, proyecto **chromium 1440×900**, `baseURL http://localhost:3009`, `globalSetup` propio que levanta API (5089) + frontend (3009) + BD aislada `helpdesk_e2e` y genera storage states por rol (admin/tech/requester).
- 10 specs en `e2e/specs/` (navegación, RBAC, regresión, responsive/a11y, problemas, portal, contratos API, cambios, catálogo, NetPulse con `page.route` mocks).

## 10. Checklist para replicar esta arquitectura en el nuevo proyecto

1. Next.js 16 App Router + alias `@/*` + strict TS + Tailwind 4 CSS-first (sin config JS).
2. Copiar `globals.css`, `lib/utils.ts` y `components/ui/*` desde `../code/`.
3. Crear `lib/api-client.ts` (fetch nativo + CSRF + refresh single-flight) y `services/api.ts` (un cliente por dominio).
4. Un solo store Zustand de sesión; el resto, TanStack Query con queryKeys por dominio.
5. Route group `(admin)` con shell `h-dvh` (scroll único) y sección pública separada tipo `portal/`.
6. Navegación en un archivo de datos con permisos por ítem.
7. SignalR solo para invalidar caché; feedback inline con `Alert` (sin toasts); formularios RHF+zod.
8. Todo el texto en es-MX y fechas con `formatDateMx`.
