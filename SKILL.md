---
name: helpdesk-enterprise-design
description: Sistema de diseño y arquitectura de HelpDesk Enterprise (Next.js 16 + React 19 + Tailwind CSS 4). Usar cuando se vaya a crear o modificar una interfaz, pantalla, componente o proyecto que deba verse y comportarse exactamente como HelpDesk Enterprise — misma paleta, tipografía Geist, componentes, layouts 100dvh con sidebar oscuro, tamaños exactos y comportamiento responsive/móvil. Incluye el código fuente listo para copiar.
---

# Skill: Diseño y Arquitectura de HelpDesk Enterprise

**Fecha de auditoría:** 2026-12-08 · **Commit analizado:** `fbd057a` · **Rama:** `feat/phase8-problem-management-portal-audit`
**Repositorio origen:** `/Users/doker/HelpDeskEnterprise`

## Objetivo

Permitir que cualquier agente (o desarrollador) construya un **nuevo proyecto** — o nuevas pantallas — con **exactamente el mismo diseño, tamaños y comportamiento (incluido celular)** que HelpDesk Enterprise, respetando además su arquitectura de frontend y los patrones de su arquitectura general.

## ⚠️ Regla de verificación obligatoria

**Antes de modificar HelpDesk Enterprise (o de dar por cierta cualquier ruta, clase o medida aquí documentada), el agente debe consultar esta documentación, verificar que sigue coincidiendo con el código actual del repositorio y respetar las decisiones arquitectónicas y visuales existentes.** Esta documentación es una foto del commit `fbd057a` (2026-12-08): si el código cambió, **manda el código**, no este documento. Nada aquí es verdad absoluta.

## Cómo consultar la documentación

| Necesito… | Leer |
|---|---|
| Entender el sistema y las decisiones (ADRs) | `architecture/system-overview.md` |
| Replicar la estructura del frontend | `architecture/frontend-architecture.md` |
| Replicar los patrones del backend | `architecture/backend-architecture.md` |
| Arrancar un proyecto idéntico (copiar código) | `code/README.md` → `code/` |
| Colores, tokens, sombras, radios | `design-system/colors-and-tokens.md` |
| Tipografía y fechas es-MX | `design-system/typography.md` |
| Estructura de pantallas (shell, header, main) | `design-system/layouts.md` |
| Sidebar, breadcrumbs, búsqueda global | `design-system/navigation.md` |
| Componentes existentes y sus props | `design-system/components.md` |
| Tablas, filtros, paginación, formularios | `design-system/tables-and-forms.md` |
| **Tamaños y comportamiento en celular** | `design-system/responsive-and-mobile.md` |
| Cómo se resuelve cada interacción UX | `design-system/ux-patterns.md` |
| Índice general del sistema visual | `design-system/design-system.md` |

## Arquitectura general (resumen)

- **Monolito modular .NET 10**: SharedKernel + 13 módulos (solo contratos) + Infrastructure (implementaciones) + Api; frontend Next.js 16 desacoplado vía REST `/api/*` + SignalR `/hubs/tickets`.
- **Frontend**: App Router con route group `(admin)` (shell `h-dvh` con sidebar oscuro colapsable, header 64px, scroll único en main) y `portal/` (ancho `max-w-6xl` claro); fetch nativo + TanStack Query + 1 store Zustand + RHF/zod.
- **Detalles completos:** `architecture/system-overview.md` y `architecture/frontend-architecture.md`.

## Reglas obligatorias del sistema de diseño (no negociables)

1. **Tailwind 4 CSS-first**: usar `code/globals.css` tal cual; **NO crear `tailwind.config.*`** ni instalar librerías de UI (Radix, shadcn, Headless UI). Todo es "estilo shadcn hecho a mano".
2. **Solo los 8 componentes base** (`Button, Card, Badge, Input, Label, Dialog, Table, Alert` — en `code/ui/`): no existen Select/Textarea/Tabs/Tooltip/Toast/Skeleton/Pagination/Drawer; se usan elementos nativos y patrones inline documentados en `design-system/components.md` y `ux-patterns.md`.
3. **Colores por tokens semánticos** (`bg-primary`, `text-muted-foreground`, `border-input`), no hex crudos; estados con las paletas emerald/amber/red/blue documentadas.
4. **Medidas exactas**: inputs/botones `h-10` (40px), header `h-16`, sidebar `w-64`/`w-[72px]`, main `p-4 lg:p-8`, tablas `px-4 py-3` / head `h-11` — ver tabla completa en `design-system/responsive-and-mobile.md`.
5. **Responsive obligatorio**: raíz `flex h-dvh overflow-hidden`, sidebar `hidden lg:flex` + drawer móvil `lg:hidden w-72 max-w-[90vw]`, buscador `hidden md:block`, scroll único en `<main>`, tablas con `overflow-x-auto`, modales `max-h-[90vh]` y popovers `max-w-[90vw]`.
6. **Español es-MX en TODO texto** (`<html lang="es-MX">`) y fechas SIEMPRE con `formatDateMx` (nunca `toLocaleDateString` crudo).
7. **Tipografía Geist/Geist Mono** vía `next/font/google` (ver `code/app/layout.tsx`); escala: h1 `text-2xl font-bold`, título card `text-lg font-semibold`, cuerpo `text-sm`, meta `text-xs`.
8. **Feedback sin toasts**: `Alert` inline (`success`/`destructive`/`info`); carga con spinner ad-hoc `h-8 w-8 animate-spin...`; sin skeletons.
9. **Permisos en UI** con `hasPermission(...)` inline (checks, secciones filtradas, componentes que se autoocultan); la seguridad real siempre en el backend.
10. **Iconografía: solo lucide-react.** `cn()` (clsx+tailwind-merge) para componer clases; cva para variantes.

## Convenciones de desarrollo (si se extiende el original)

- Nuevas pantallas admin: ruta bajo `src/app/(admin)/` + registro en `ADMIN_NAV_SECTIONS` (`frontend/src/components/layout/admin-navigation.ts`) con `permissions` + esqueleto de página de `design-system/tables-and-forms.md` + checklist final de `design-system/ux-patterns.md`.
- Nuevos módulos backend: proyecto `HelpDesk.Modules.X` (Domain+Application solo) + implementaciones en `HelpDesk.Infrastructure` + esquema de BD propio + registro en `DependencyInjection.AddInfrastructure` — ver `architecture/backend-architecture.md`.
- Queries TanStack con queryKey completa (filtros incluidos); SignalR invalida queryKeys, nunca muta estado local.
- Ejecutar pruebas antes de dar por terminado: `dotnet test backend/HelpDesk.sln` y `npm run test:e2e` (Playwright, chromium 1440×900).

## Cómo evitar regresiones visuales

1. Partir de `code/` (copiar, no reinventar).
2. Comparar contra las páginas de referencia del original: `tickets/page.tsx` (tabla+filtros+kanban), `dashboard/page.tsx` (grid `sm:grid-cols-2 lg:grid-cols-6`), `problemas/page.tsx`, `portal/tickets/page.tsx`.
3. Verificar móvil con las reglas de `design-system/responsive-and-mobile.md` (drawer ≤85vw, header 64px, sin scroll del sidebar con el contenido).
4. Probar en Chromium 1440×900 (formato de los E2E del original) + viewport móvil.

## Ausencias documentadas (no inventarlas)

Tema oscuro conmutable, middleware.ts, axios, componentes Select/Tabs/Tooltip/Toast/Skeleton/Pagination — **no existen** en HelpDesk Enterprise. Si el nuevo proyecto los necesita, decidirlo explícitamente y documentarlo como desviación, nunca asumir que pertenecen al sistema.
