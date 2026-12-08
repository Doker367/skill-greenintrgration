# Código base listo para copiar

Código fuente REAL de HelpDesk Enterprise, extraído del repositorio el **2026-12-08** (commit `fbd057a`). Copiar tal cual en el nuevo proyecto Next.js 16 + React 19 + Tailwind CSS 4.

## Instalación (dependencias exactas del diseño)

```bash
# Núcleo del sistema de diseño
npm i class-variance-authority@^0.7.1 clsx@^2.1.1 tailwind-merge@^3.7.3 lucide-react@^1.86.0

# Si el nuevo proyecto replica también los patrones de la app (state/queries/forms)
npm i @tanstack/react-query@^5.108.4 zustand@^5.1.0 react-hook-form@^7.92.0 @hookform/resolvers@^7.0.10 zod@^4.6.7

# Dev (Tailwind 4 CSS-first — NO instalar tailwindcss 3 ni crear tailwind.config)
npm i -D tailwindcss@4.3.3 @tailwindcss/turbopack@4.3.3
```

## Mapeo de archivos

| Archivo en esta carpeta | Destino en el nuevo proyecto |
|---|---|
| `globals.css` | `src/app/globals.css` |
| `app/layout.tsx` | `src/app/layout.tsx` (adaptar `metadata`) |
| `lib/utils.ts` | `src/lib/utils.ts` |
| `ui/button.tsx` | `src/components/ui/button.tsx` |
| `ui/card.tsx` | `src/components/ui/card.tsx` |
| `ui/badge.tsx` | `src/components/ui/badge.tsx` |
| `ui/input.tsx` | `src/components/ui/input.tsx` |
| `ui/label.tsx` | `src/components/ui/label.tsx` |
| `ui/dialog.tsx` | `src/components/ui/dialog.tsx` |
| `ui/table.tsx` | `src/components/ui/table.tsx` |
| `ui/alert.tsx` | `src/components/ui/alert.tsx` |

## Requisitos de `tsconfig.json`

```json
{
  "compilerOptions": {
    "paths": { "@/*": ["./src/*"] },
    "strict": true
  }
}
```
(Los imports usan `@/lib/utils` y `@/components/ui/*`.)

## Notas

- **No existe `tailwind.config.ts`** en HelpDesk Enterprise: Tailwind 4 se configura 100% en `globals.css` (`@theme inline`). No crear uno.
- Textarea/Select/Checkbox no existen como componentes: se usan etiquetas nativas `<textarea>`, `<select>`, `<input type="checkbox">` con las mismas clases del `Input` (`flex h-10 w-full rounded-lg border border-input bg-card px-3 py-2 text-sm ...`).
- El `layout.tsx` de HelpDesk envuelve los children en `<Providers>` (QueryClientProvider de TanStack Query). Si el nuevo proyecto usa queries, replicar `src/components/providers.tsx` con `[QueryClientProvider](https://tanstack.com/query)`.
- Todo el texto de UI va en español (es-MX): `<html lang="es-MX">`.
