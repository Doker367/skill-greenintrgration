# Responsive y Móvil — Comportamiento y Tamaños Exactos

> Fuente verificada: `frontend/src/components/layout/admin-shell.tsx`, `admin-sidebar.tsx`, `global-search-bar.tsx`, `portal-shell.tsx`, `e2e/specs/04-responsive-a11y.spec.ts`.
> El sistema se prueba en **Chromium 1440×900** y se audita en desktop/tablet/móvil.

## Breakpoints usados (convenciones del proyecto)

El proyecto usa SOLO los breakpoints estándar de Tailwind: `sm:` (640px), `md:` (768px), `lg:` (1024px). No se personalizan en `@theme`.

| Cambio de comportamiento | Breakpoint | Evidencia |
|---|---|---|
| Sidebar visible de escritorio aparece / drawer móvil desaparece | `lg` (1024px) | `hidden ... lg:flex` / `fixed inset-0 z-50 ... lg:hidden` |
| Padding del área de contenido `p-4` → `p-8` | `lg` | `<main className="... p-4 lg:p-8">` |
| Padding del header `px-4` → `px-6` | `lg` | header `px-4 ... lg:px-6` |
| Buscador global visible | `md` (768px) | `className="relative hidden w-64 md:block lg:w-80"` |
| Buscador global más ancho | `lg` | mismo elemento: `md:block lg:w-80` |
| Datos del usuario (nombre/rol) en el header | `sm` (640px) | `hidden sm:block max-w-[150px]` |
| Nav horizontal del portal / menú hamburguesa portal | `md` | `hidden md:flex` nav / `md:hidden` botón |

## Layout administrativo — medidas EXACTAS

### Contenedor raíz (viewport fijo, ADR-013)
```tsx
<div className="flex h-dvh w-full overflow-hidden bg-background">
```
- `h-dvh` (100dvh dinámico): evita el bug de 100vh en móviles con barras de navegador.
- `overflow-hidden`: el scroll vive SOLO en `<main>`.

### Sidebar de escritorio
```tsx
<aside className={cn(
  "hidden h-full shrink-0 flex-col border-r border-slate-800/80 transition-[width] duration-200 ease-out lg:flex",
  sidebarCollapsed ? "w-[72px]" : "w-64"   // 256px expandido / 72px colapsado
)}>
```
- Ancho: **`w-64` = 256px** expandido, **`w-[72px]`** colapsado, transición `duration-200 ease-out`.
- Scroll interno propio: `min-h-0 flex-1 overflow-y-auto overflow-x-hidden py-3` (dentro de `AdminSidebar`).
- El estado colapsado se persiste en `localStorage["helpdesk.sidebar.collapsed"]` y se sincroniza entre pestañas con evento custom + `useSyncExternalStore`.
- Colapsado usa **flyout flotante** (fixed, left 76px) con las secciones al hover.

### Drawer móvil (sidebar en celular)
```tsx
{mobileOpen && (
  <div className="fixed inset-0 z-50 flex lg:hidden" role="dialog" aria-modal="true" aria-label="Menú de navegación">
    <div className="fixed inset-0 bg-slate-950/60 backdrop-blur-[1px]" onClick={close} />
    <aside className="relative z-10 flex h-dvh w-72 max-w-[85vw] flex-col shadow-2xl">
      <AdminSidebar collapsed={false} onNavigate={() => setMobileOpen(false)} ... />
    </aside>
    <button className="relative z-10 m-3 flex h-9 w-9 ... rounded-full bg-slate-900/90 text-white shadow-md" aria-label="Cerrar menú">
      <X className="h-5 w-5" />
    </button>
  </div>
)}
```
- Ancho drawer: **`w-72` (288px)** con tope **`max-w-[85vw]`** (nunca cubre todo el celular).
- Overlay: `bg-slate-950/60 backdrop-blur-[1px]`; sombra `shadow-2xl`.
- Se cierra con: clic en overlay, botón X flotante, tecla Escape, y **al navegar** (`onNavigate`).

### Header (navbar fijo)
```tsx
<header className="z-30 flex h-16 shrink-0 items-center justify-between gap-3 border-b border-border bg-card/95 px-4 backdrop-blur-xs lg:px-6">
```
- Altura: **`h-16` = 64px** fija (`shrink-0`).
- Fondo translúcido con blur: `bg-card/95 backdrop-blur-xs`.
- Izquierda: botón `Menu` (solo móvil, `lg:hidden`), botón colapso `PanelLeft` (solo desktop, `hidden lg:inline-flex`), separador `w-px` (solo lg), breadcrumbs.
- Derecha: buscador global (oculto `<md`), ayuda, notificaciones, perfil. Gaps: `gap-2 sm:gap-2.5`.

### Área de contenido
```tsx
<main className="min-h-0 flex-1 overflow-y-auto overflow-x-hidden p-4 lg:p-8">{children}</main>
```
- Padding: **16px en móvil/tablet (`p-4`), 32px desde `lg` (`p-8`)**.
- `min-h-0 flex-1` obligatorios dentro del flex column para que el scroll funcione.

### Buscador global (responsive)
```tsx
<div ref={containerRef} className="relative hidden w-64 md:block lg:w-80">
  <input className="h-9 bg-slate-50/80 pl-8 pr-14 text-xs focus:bg-white" ... />
  <kbd className="... text-[10px]">Ctrl K</kbd>
```
- Oculto en móvil (`hidden md:block`); ancho `w-64` → `lg:w-80`; altura input `h-9` (36px).
- Resultados: dropdown `absolute left-0 right-0 top-11 max-h-96 overflow-y-auto rounded-xl border shadow-xl`.

### Popover de notificaciones
```tsx
<div className="absolute right-0 top-12 z-50 w-80 max-w-[90vw] rounded-xl border border-border bg-card shadow-xl">
```
- Ancho 320px, **`max-w-[90vw]`** para móvil; lista interna `max-h-80` con scroll.

### Perfil en header
- Avatar iniciales: `h-8 w-8 rounded-full bg-primary/10 text-primary`.
- Nombre/rol: `hidden sm:block max-w-[150px]` con `truncate` (en móvil solo el avatar).

## Portal de autoservicio — medidas EXACTAS
```tsx
<header className="sticky top-0 z-30 border-b border-slate-200 bg-white/95 backdrop-blur-xs">
  <div className="mx-auto flex h-16 max-w-6xl items-center justify-between px-4">
    <nav className="hidden md:flex items-center gap-1"> ... </nav>   {/* hamburguesa en <md */}
<main className="mx-auto w-full max-w-6xl flex-1 px-4 py-8">{children}</main>
```
- Contenedor centrado **`max-w-6xl` (1152px)**, padding lateral `px-4` (16px), vertical `py-8`.
- Header sticky blanco translúcido, altura 64px; nav horizontal desde `md`, menú desplegable tipo acordeón (`md:hidden`) antes.
- Nombre de usuario y logout con `hidden sm:inline` (en móvil queda compacto).

## Tamaños táctiles / hit-target estándar del sistema

| Elemento | Clase | Tamaño real |
|---|---|---|
| Input / Select / Textarea | `h-10` | **40px** |
| Botón default | `h-10 px-4` | 40px |
| Botón sm | `h-8 px-3 text-xs` | 32px |
| Botón lg | `h-11 px-6` | 44px |
| Botón icono | `h-9 w-9` | 36px (mínimo táctil aceptable) |
| Input del buscador | `h-9` | 36px |
| Celda de tabla | `px-4 py-3` | 12px vertical |
| Header de tabla | `h-11` | 44px |
| Iconos habituales | `h-4 w-4` (inline) / `h-5 w-5` (menú móvil) | 16/20px |
| Avatar | `h-8 w-8` | 32px |
| Badge de conteo notificaciones | `h-4 min-w-4 text-[10px]` | 16px |

## Reglas para que el nuevo proyecto se vea igual en celular

1. Raíz del shell: SIEMPRE `flex h-dvh overflow-hidden` (no `h-screen`, no `min-h-screen`).
2. Sidebar `hidden lg:flex` + drawer `fixed inset-0 z-50 lg:hidden` con `w-72 max-w-[85vw]`.
3. Scroll único en `<main className="min-h-0 flex-1 overflow-y-auto p-4 lg:p-8">`.
4. Header `h-16 shrink-0 px-4 lg:px-6` con `bg-card/95 backdrop-blur-xs`.
5. Elementos no esenciales del header se ocultan progresivamente: buscador `hidden md:block`, nombre de usuario `hidden sm:block`.
6. Tablas SIEMPRE dentro del wrapper `overflow-x-auto` de `<Table>` (scroll horizontal en celular, nunca romper el layout).
7. Modales: `fixed inset-0 z-50 p-4` + `max-h-[90vh] overflow-y-auto` para que quepan en pantallas pequeñas.
8. Popovers/dropdowns: `max-w-[90vw]` para no desbordar en móvil.
9. Grids de dashboard: `grid gap-4 sm:grid-cols-2 lg:grid-cols-6` (adaptar número de columnas por breakpoint como en `dashboard/page.tsx`).
10. Contenedores de contenido tipo portal: `mx-auto max-w-6xl px-4 py-8`.
