# Sistema de Diseño — HelpDesk Enterprise

> Auditoría: 2026-12-08 · Commit `fbd057a` · Rama `feat/phase8-problem-management-portal-audit`
> Fuente primaria: `frontend/src/app/globals.css` (único archivo de estilos, 45 líneas), componentes en `frontend/src/components/ui/`.

## Principios del sistema

HelpDesk Enterprise **no usa** una librería de componentes de terceros (sin shadcn, sin Radix, sin Material UI). Todo el sistema visual es "estilo shadcn hecho a mano" sobre:

- **Tailwind CSS 4.3.3 con configuración CSS-first** (`@import "tailwindcss"` + bloque `@theme inline` en `globals.css`). **No existe `tailwind.config.ts/js`**.
- **Variables CSS semánticas** (`:root`) mapeadas a utilidades Tailwind mediante `@theme inline` (ej. `--color-primary` → `bg-primary`).
- **class-variance-authority (cva)** para variantes de `Button`, `Badge` y `Alert`.
- **`cn()`** (clsx + tailwind-merge) en `frontend/src/lib/utils.ts` para componer clases.
- Iconografía: **lucide-react** exclusivamente.
- Tipografía: **Geist** y **Geist Mono** vía `next/font/google` (`frontend/src/app/layout.tsx`).

## Regla de oro para nuevos desarrollos

1. **Nunca** introducir una librería de UI (Radix, shadcn, Headless UI) ni `tailwind.config.*`: el proyecto no las tiene.
2. Antes de crear un componente, revisar si existe en `frontend/src/components/ui/` o como patrón inline en una página existente (ver `ux-patterns.md`).
3. Usar las variables semánticas (`bg-primary`, `text-muted-foreground`, `border-input`), no colores crudos (`bg-blue-700`) salvo estados ad-hoc documentados en `colors-and-tokens.md`.
4. Español (es-MX) en TODO texto de UI: `<html lang="es-MX">` está en el layout raíz; etiquetas, placeholders, mensajes de error y validaciones van en español.
5. Radios por defecto: `rounded-lg` inputs/botones, `rounded-xl` cards/modales/paneles, `rounded-full` badges/avatares.
6. Sin tema oscuro conmutable: no usar clases `dark:`. El sidebar admin oscuro (`bg-slate-950`) es un tratamiento fijo, no un tema.

## Mapa del sistema de diseño

| Tema | Documento |
|---|---|
| Tokens, paleta y variables CSS | `colors-and-tokens.md` |
| Tipografía y escalas | `typography.md` |
| Estructura de layouts (AdminShell, PortalShell, 100dvh) | `layouts.md` |
| Navegación (sidebar, breadcrumbs, búsqueda global) | `navigation.md` |
| Catálogo de componentes (ui/ y por módulo) | `components.md` |
| Tablas, formularios, filtros y paginación | `tables-and-forms.md` |
| Responsive, móvil y tamaños exactos | `responsive-and-mobile.md` |
| Patrones UX obligatorios | `ux-patterns.md` |
| **Código fuente listo para copiar** | `../code/` (globals.css, utils, 8 componentes UI, layout) |

## Archivos fuente del sistema de diseño

```
frontend/src/app/globals.css          # tokens y @theme (ÚNICO archivo de estilos)
frontend/src/app/layout.tsx           # fuentes Geist, lang="es-MX", Providers
frontend/src/components/ui/button.tsx
frontend/src/components/ui/card.tsx
frontend/src/components/ui/badge.tsx
frontend/src/components/ui/input.tsx
frontend/src/components/ui/label.tsx
frontend/src/components/ui/dialog.tsx
frontend/src/components/ui/table.tsx
frontend/src/components/ui/alert.tsx
frontend/src/components/providers.tsx  # QueryClientProvider + SessionHydrator
frontend/src/lib/utils.ts             # cn(), formatDateMx(), getCookie()
```
