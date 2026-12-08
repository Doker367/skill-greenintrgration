# Colores y Tokens — HelpDesk Enterprise

> Fuente: `frontend/src/app/globals.css` (única fuente de estilos, Tailwind CSS 4 CSS-first).
> **No existe `tailwind.config.ts/js`** ni tema oscuro conmutable (sin clases `dark:`, sin `.dark`, sin `prefers-color-scheme`).

## Variables CSS raíces (valores EXACTOS)

```css
:root {
  --background:          #f8fafc;  /* slate-50 — fondo general */
  --foreground:          #0f172a;  /* slate-900 — texto principal */
  --card:                #ffffff;  /* superficies */
  --card-foreground:     #0f172a;
  --primary:             #1d4ed8;  /* blue-700 — color de acción */
  --primary-foreground:  #ffffff;
  --secondary:           #f1f5f9;  /* slate-100 */
  --secondary-foreground:#1e293b;  /* slate-800 */
  --muted:               #f1f5f9;
  --muted-foreground:    #64748b;  /* slate-500 — texto secundario */
  --border:              #e2e8f0;  /* slate-200 — bordes */
  --input:               #cbd5e1;  /* slate-300 — bordes de inputs */
  --ring:                #2563eb;  /* blue-600 — focus ring */
  --destructive:         #dc2626;  /* red-600 — acciones destructivas */
  --destructive-foreground:#ffffff;
}
```

## Mapeo a Tailwind 4 (`@theme inline`)

El bloque `@theme inline` de `globals.css` expone cada variable como color de utilidad:

| Clase Tailwind | Variable |
|---|---|
| `bg-background` / `text-foreground` | `--background` / `--foreground` |
| `bg-card` / `text-card-foreground` | `--card` / `--card-foreground` |
| `bg-primary` / `text-primary-foreground` | `--primary` / `--primary-foreground` |
| `bg-secondary` / `text-secondary-foreground` | `--secondary` / `--secondary-foreground` |
| `bg-muted` / `text-muted-foreground` | `--muted` / `--muted-foreground` |
| `border-border` | `--border` |
| `border-input` | `--input` |
| `ring-ring` (focus) | `--ring` |
| `bg-destructive` / `text-destructive-foreground` | `--destructive` / `--destructive-foreground` |

**Regla:** usar siempre las utilidades semánticas (`bg-primary`, `text-muted-foreground`), nunca hex crudos, para elementos generales.

## Colores semánticos ad-hoc (por convención, NO tokens)

Estados y feedback usan la paleta Tailwind directamente. Estos son los emparejamientos REALES usados en los componentes:

### Badges de estado (`frontend/src/components/ui/badge.tsx`)
| Variante | Clases |
|---|---|
| `default` | `bg-primary/10 text-primary` |
| `secondary` | `bg-secondary text-secondary-foreground` |
| `success` | `bg-emerald-50 text-emerald-700 border border-emerald-200` |
| `warning` | `bg-amber-50 text-amber-700 border border-amber-200` |
| `destructive` | `bg-red-50 text-red-700 border border-red-200` |
| `outline` | `text-foreground` |

### Alerts (`frontend/src/components/ui/alert.tsx`)
| Variante | Clases |
|---|---|
| `default` | fondo/borde `bg-card text-card-foreground` |
| `destructive` | `border-red-200 bg-red-50 text-red-800` |
| `success` | `border-emerald-200 bg-emerald-50 text-emerald-800` |
| `info` | `border-blue-200 bg-blue-50 text-blue-800` |

### Estados de dominio (convención usada en páginas)
- Verde (`emerald`) = resuelto/aprobado/publicado/cerrado/OK.
- Ámbar (`amber`) = pendiente/en revisión/en espera/warning.
- Rojo (`red`) = error/vencido/crítico/rechazado/desaprobado.
- Azul (`blue`) = en progreso/información.
- Cada módulo define sus mapas de etiqueta→variante: `frontend/src/components/changes/change-constants.ts`, `frontend/src/components/problems/problem-constants.ts`, `frontend/src/components/service-catalog/service-catalog-constants.ts`, `frontend/src/components/knowledge/knowledge-constants.ts` (`KB_STATUS_META`, `KB_VISIBILITY_META`).

### Sidebar administrativo (tratamiento fijo oscuro)
`bg-slate-950` con texto `text-slate-300`, íconos `text-slate-400`, hover `bg-slate-800/60`, sección activa `bg-primary/15 text-white` con borde `border-primary`. **No es un tema oscuro global**, es el estilo fijo del `<aside>` (`frontend/src/components/layout/admin-sidebar.tsx`).

## Radios, sombras y espaciados (por convención de clases)

| Concepto | Clase(s) usadas en el código real |
|---|---|
| Radio inputs/botones | `rounded-lg` |
| Radio cards/modales/paneles | `rounded-xl` (modales: `rounded-xl shadow-xl`) |
| Radio badges/avatares | `rounded-full` |
| Sombra card/botón | `shadow-xs` |
| Sombra modal/popover | `shadow-xl` |
| Sombra drawer móvil/flyout | `shadow-2xl` |
| Padding de card | `p-6` (CardHeader `p-6`, CardContent `p-6 pt-0`) |
| Padding de main | `p-4 lg:p-8` |
| Celdas de tabla | `px-4 py-3` |
| Header de tabla | `h-11 px-4` |
| Overlay de modal | `bg-slate-950/50 backdrop-blur-[2px]` |
| Focus | `focus-visible:ring-2 ring-ring ring-offset-2` |

## Reglas para nuevos componentes

1. Nuevos estados/colores de dominio: agregar al mapa de constantes del módulo (ej. `change-constants.ts`), no clases sueltas dispersas.
2. Nunca introducir variables nuevas en `:root` sin mapearlas en `@theme inline`.
3. Feedback de operación exitosa: `Alert variant="success"`; error: `Alert variant="destructive"`; información: `variant="info"`.
4. Vencido/crítico en tablas y dashboards: paleta red (ver patrón en `frontend/src/app/(admin)/tickets/page.tsx`).
