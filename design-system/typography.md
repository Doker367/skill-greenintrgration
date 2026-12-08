# Tipografía — HelpDesk Enterprise

> Fuentes: `frontend/src/app/layout.tsx` con `next/font/google`. Definición: `frontend/src/app/globals.css` (`@theme inline`).

## Familias tipográficas

| Token | Fuente | Carga |
|---|---|---|
| `--font-sans` = `var(--font-geist-sans)` | **Geist** | `next/font/google` en `src/app/layout.tsx`, variable CSS `--font-geist-sans` |
| `--font-mono` = `var(--font-geist-mono)` | **Geist Mono** | ídem, variable `--font-geist-mono` |

Fallback declarado en `body`: `ui-sans-serif, system-ui, -apple-system, sans-serif`.

```css
/* globals.css */
@theme inline {
  --font-sans: var(--font-geist-sans);
  --font-mono: var(--font-geist-mono);
}
body { font-family: var(--font-sans), ui-sans-serif, system-ui, -apple-system, sans-serif; }
```

## Escala tipográfica (uso real en el código)

No hay tokens de tamaño de fuente; se usan las utilidades Tailwind con estas convenciones verificadas:

| Uso | Clase | Dónde se observa |
|---|---|---|
| Título de página (h1) | `text-2xl font-bold` (a veces `tracking-tight`) | todas las páginas admin |
| Título de card | `text-lg font-semibold` | `CardTitle` en `ui/card.tsx` |
| Descripción de card | `text-sm text-muted-foreground` | `CardDescription` |
| Texto base / tablas | `text-sm` | `ui/table.tsx` (`TableCell` `px-4 py-3`) |
| Encabezados de tabla | `text-xs font-semibold uppercase tracking-wider text-muted-foreground` | `ui/table.tsx` (`TableHead` `h-11`) |
| Meta-información / badges | `text-xs`, `text-[11px]`, `text-[10px]` | badgets, folios, fechas relativas |
| Etiquetas de formulario | `text-sm font-medium leading-none` | `ui/label.tsx` |

## Idioma y formato

- `<html lang="es-MX">` (layout raíz): todo el texto de UI, placeholders, validaciones y mensajes de error en español (es-MX).
- Fechas siempre formateadas con `formatDateMx(value, timeZone?, includeTime?)` de `frontend/src/lib/utils.ts` — `Intl.DateTimeFormat("es-MX")`, zona horaria por defecto `America/Mexico_City` (obtenida de `OrganizationSettings.TimeZoneId` vía la query `["organization-settings"]`).
- El backend almacena todo en UTC (`DateTimeOffset`); el frontend convierte siempre con `formatDateMx`, nunca con `new Date().toLocaleString()` directo.

## Reglas para nuevos desarrollos

1. No importar fuentes adicionales ni `@font-face` manuales: usar Geist/Geist Mono ya cargadas.
2. Mantener la escala: h1 de página `text-2xl`, títulos de card `text-lg`, cuerpo `text-sm`, meta `text-xs`.
3. Toda cadena visible en español, con acentos correctos y es-MX (ej. "Buscar tickets…", "Guardar cambios").
4. Fechas: `formatDateMx`, nunca `toLocaleDateString` crudo.
