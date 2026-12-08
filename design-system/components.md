# Catálogo de Componentes — HelpDesk Enterprise

> Fuentes: `frontend/src/components/ui/` (8 primitivas), `frontend/src/components/{assets,changes,knowledge,netpulse,problems,service-catalog}/`, `frontend/src/features/tickets/`.
> **Importante:** NO existe shadcn/Radix. No existen: Select, Textarea, Checkbox, Switch, Tabs, Tooltip, Dropdown-menu, Toast, Skeleton, EmptyState, Pagination, Drawer como componentes reutilizables. Los equivalentes son patrones inline (ver `ux-patterns.md`).

## 1. Primitivas UI (`@/components/ui/`)

### Button (`button.tsx`)
```tsx
import { Button } from "@/components/ui/button";

interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement>,
  VariantProps<typeof buttonVariants> {}
```
- `variant`: `default` (bg-primary hover:bg-blue-700) | `destructive` | `outline` | `secondary` | `ghost` | `link`
- `size`: `default` (h-10 px-4) | `sm` (h-8) | `lg` (h-11) | `icon` (h-9 w-9)
- `forwardRef`, `type="button"` por defecto, `displayName="Button"`. Usa cva.

### Card (`card.tsx`)
`Card`, `CardHeader`, `CardTitle` (h3 `text-lg font-semibold`), `CardDescription` (`text-sm text-muted-foreground`), `CardContent` (`p-6 pt-0`). Superficie `bg-card rounded-xl border shadow-xs`. **No hay CardFooter ni CardAction.**

### Badge (`badge.tsx`)
```tsx
interface BadgeProps extends React.HTMLAttributes<HTMLSpanElement>,
  VariantProps<typeof badgeVariants> {}
```
- `variant`: `default` (bg-primary/10 text-primary) | `secondary` | `success` (emerald) | `warning` (amber) | `destructive` (red) | `outline`
- `rounded-full px-2.5 py-0.5 text-xs`. Uso: estados, roles en el perfil, conteos del sidebar, resultados de búsqueda global.

### Input (`input.tsx`)
`export type InputProps = React.InputHTMLAttributes<HTMLInputElement>;` — `h-10 w-full rounded-lg border-input`, `focus-visible:ring-2 ring-ring`. **No hay Textarea/Select/Checkbox en ui/** (se usan `<textarea>` y `<select>` nativos con las mismas clases).

### Label (`label.tsx`)
`React.forwardRef<HTMLLabelElement, React.LabelHTMLAttributes<HTMLLabelElement>>` — `text-sm font-medium leading-none peer-disabled:...`.

### Dialog (`dialog.tsx`) — modal controlado propio (NO Radix)
```tsx
interface DialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  description?: string;
  children: React.ReactNode;
  maxWidthClass?: string;   // default "max-w-lg"
}
```
- Overlay `bg-slate-950/50 backdrop-blur-[2px]`, cierra con Escape/clic exterior, botón X con `aria-label="Cerrar"`, `role="dialog" aria-modal="true"`, scroll interno `max-h-[90vh]`.

### Table (`table.tsx`)
`Table` (envuelve `div.relative.w-full.overflow-x-auto`), `TableHeader` (`border-b bg-slate-50/70`), `TableBody`, `TableRow` (`hover:bg-slate-50/80`), `TableHead` (`h-11 px-4 text-xs font-semibold uppercase tracking-wider text-muted-foreground`), `TableCell` (`px-4 py-3`).

### Alert (`alert.tsx`)
`variant`: `default` | `destructive` (red-50/red-800) | `success` (emerald) | `info` (blue). `role="alert"`. Es la forma estándar de feedback inline (no hay toasts).

### Otros compartidos
- `frontend/src/components/providers.tsx` — `Providers` + `SessionHydrator` (hidrata sesión y CSRF al arrancar).

## 2. Componentes por módulo

### Assets (`frontend/src/components/assets/`)
| Componente | Props | Responsabilidad |
|---|---|---|
| `AssetForm` | `{ mode: "create" \| "edit"; initialAsset?: AssetDetailDto }` | Formulario ~20 campos con `useState` (no RHF); categoría con atributos dinámicos |
| `AssetQrCard` + `downloadBulkQrPdf` | `{ inventoryCode, assetName, qrToken, serialNumber? }` / `(assets: AssetSummaryDto[])` | QR PNG con `qrcode`; etiquetas PDF 90×50 mm con `jspdf` (bulk: 2 columnas, 10/página) |
| `CmdbGraphView` | `{ graph: CmdbGraphDto }` | Topología CMDB con `@xyflow/react`: layout radial, CI crítico con ★ y fondo `#fef2f2`/`#eff6ff`, `onNodeClick` → `/activos/[id]`, con `Background/Controls/MiniMap` |

### Changes (`frontend/src/components/changes/`)
| Componente | Props |
|---|---|
| `ChangeApprovalsPanel` | `{ change: ChangeDetailDto }` |
| `ChangeImplementationPanel` | `{ change; focusSection?: "all" \| "tasks" \| "tests" \| "rollback" \| "evidences" }` (permisos `changes.implement|update|admin`) |
| `ChangePirPanel` | `{ change }` — revisión post-implementación |
| `ChangeRiskPanel` | `{ change }` — evaluación de riesgo |
| `LinkedChangesCard` | `{ entityType: "ticket" \| "problem" \| "asset" \| "knowledge"; entityId: string; createQueryParam?: string }` — **se autooculta (`return null`) sin permisos**; patrón de card de entidad relacionada reutilizable |
| `change-constants.ts` | ~20 mapas de etiquetas/variantes (`CHANGE_STATUS_LABELS/VARIANTS`, `CAB_*`, `APPROVAL_*`, `TASK_STATUS_LABELS`, `EVIDENCE_STAGE_LABELS`, `PIR_OUTCOME_LABELS`) |

### Knowledge (`frontend/src/components/knowledge/`)
| Componente | Props |
|---|---|
| `KnowledgeAdminNav` | `{ title; description?; actions?: ReactNode }` — tabs condicionales por permiso (Artículos, Cola editorial, Dashboard, Categorías, Etiquetas) |
| `KnowledgeArticleRenderer` | `{ html: string }` — HTML **sanitizado en backend**, `dangerouslySetInnerHTML` + tipografía Tailwind arbitraria (`[&_h1]:text-2xl`…) |
| `KnowledgeArticleWorkspace` | `{ articleId?: string }` — editor completo (1008 líneas): creación/edición, revisiones, diff, adjuntos |
| `RichKbEditor` | `{ value; onChange(nextHtml); summaryForSecretScan? }` — WYSIWYG `document.execCommand` (Bold/Italic/H1-H3/listas/tabla/código/imagen/link), modos "visual \| html \| preview", **detector de fuga de secretos** (`detectClientSecretLeak`) |
| `PortalArticleView` | `{ idOrSlug; backHref? }` — vista portal + voto de utilidad (`knowledgeApi.vote`) |
| `TicketKnowledgePanel` | `{ ticketId; ticketSubject; canUpdate; canReplyPublic }` — vincular/compartir artículos KB en tickets (confirma antes de compartir al solicitante) |
| `knowledge-constants.ts` | `KB_STATUS_META`, `KB_VISIBILITY_META`, `KB_ACTION_LABELS`, `formatFileSize`, `detectClientSecretLeak` |

### Netpulse (`frontend/src/components/netpulse/`)
| Componente | Props |
|---|---|
| `NetpulseTicketPanel` | `{ ticketId: string }` — contexto dispositivos/eventos del ticket; degrada a `Alert variant="info"` sin datos |
| `NetpulseAssetPanel` | `{ assetId: string }` — vincular/desvincular activo (`integrations.netpulse.manage`), métricas |

### Problems (`frontend/src/components/problems/`)
- `problem-constants.ts` — `PROBLEM_STATUS_LABELS` (0 Nuevo … 8 Cancelado), `PROBLEM_STATUS_VARIANTS`, `PROBLEM_PRIORITY/IMPACT/URGENCY_LABELS`, `METHODOLOGY_LABELS`, `HYPOTHESIS_STATUS_LABELS`, `KNOWN_ERROR_STATUS_*`, `calculateItilPriority(impact, urgency)`.

### Service Catalog (`frontend/src/components/service-catalog/`)
| Componente | Props |
|---|---|
| `DynamicServiceForm` | `{ version: ServiceVersionDetailDto; values: Record<string, unknown>; onChange(fieldKey, value); errors?; lookups?: PortalFormLookupsDto \| null; disabled? }` — renderiza formularios por metadatos (16 tipos de campo del backend) |
| `validateDynamicFormClient(...)` + `FormErrorsSummary` | validación cliente espejo del `DynamicFormEvaluator` del backend; `{ errors }` |
| `ServiceFormDesigner` | `{ serviceId; version; disabled; onSaved }` — 644 líneas, diseñador de secciones/campos con `Dialog` |
| `ServiceApprovalEditor` | `{ serviceId; version; users, teams, disabled, onSaved }` |
| `ServiceTaskTemplateEditor` | `{ serviceId; version; users, teams, disabled, onSaved }` |
| `ServiceIcon` | `{ name?: string \| null; className? }` — mapa de iconos lucide con fallback `Box` |
| `service-catalog-constants.ts` | ~15 mapas de etiquetas/variantes |

### Tickets (`frontend/src/features/tickets/`)
| Componente | Props |
|---|---|
| `KanbanBoard` | `{ statuses: TicketStatusDto[]; tickets: TicketSummaryDto[]; canMove: boolean; onMoveTicket(ticketId, targetStatusId, confirmClose?) => Promise<void> }` — @dnd-kit: `DndContext`+`PointerSensor` (distance 6), `DragOverlay`, columnas `useDroppable`, tarjetas `useDraggable`; si `targetStatus.requiresCloseConfirmation` abre `Dialog` de confirmación de cierre |
| `TicketCalendar` | `{ tickets: TicketSummaryDto[] }` — calendario mensual es-MX (lunes→domingo), agrupa por `dueDate ?? createdAt`, botones Hoy/Anterior/Siguiente |
| `CreateTicketDialog` | `{ open; onOpenChange; statuses; priorities; categories; tags; teams; departments; users; onCreated? }` — RHF+zod (subject min 3, description min 5, channel numérico, tagIds array), **sugerencias KB en vivo** (debounce 300 ms, `knowledgeApi.suggest`), adjuntos |

## 3. Reglas de reutilización

1. **Buscar antes de crear**: la mayor parte de lo que falta (Select, Tabs, Tooltip, Skeleton, Pagination) se resuelve hoy con patrones inline en las páginas existentes — replicar el patrón, no inventar una primitiva nueva unilateralmente.
2. Los mapas de etiquetas/variantes de dominio viven en `*-constants.ts` del módulo (ej. `change-constants.ts`); una pantalla nueva del módulo los importa de ahí.
3. Componentes de entidad relacionada: seguir el patrón `LinkedChangesCard` — reciben `{ entityType, entityId }`, se autoocultan sin permiso y muestran `Alert` de estado vacío.
4. Todo componente nuevo que renderice HTML rico debe renderizar **solo HTML sanitizado por el backend** (patrón `KnowledgeArticleRenderer`).
5. Estados vacíos: `Alert variant="info"` o un `<div className="text-sm text-muted-foreground">` centrado con icono lucide — copiar de páginas existentes.
