# Patrones UX — HelpDesk Enterprise

> Patrones REALES verificados en el código. Una pantalla nueva debe seguirlos para mantener coherencia con todo el sistema.

## 1. Navegación entre módulos
- Sidebar acordeón por secciones con permisos → página de lista → fila clicable → página de detalle (`/[módulo]/[id]`).
- Botón "Nuevo..." en el header de la página de lista → `Dialog` (tickets) o ruta `/nuevo` (problemas, cambios, servicios, activos, artículos).
- Breadcrumbs automáticos con folio+asunto resueltos desde caché de TanStack Query.
- Búsqueda global Ctrl+K multi-módulo con permisos.
- Navegación programática SIEMPRE con `useRouter().push/replace`, nunca `<a href>` interna.

## 2. Búsquedas y filtros
- Debounce en inputs de texto (250–300 ms; ver `GlobalSearchBar`, sugerencias KB de `CreateTicketDialog`).
- Quick Views para visiones rápidas (patrón `/tickets`: all, mine, team, unassigned, overdue, critical, pending, resolved).
- Vistas guardadas por usuario con opción compartida (`SavedTicketFilter` etc., botón `BookmarkPlus`).
- `sortBy`/`sortDir` por columnas.
- La queryKey de TanStack Query incluye todos los parámetros de filtro: cambiar filtro = nueva entrada de caché + refetch.

## 3. Formularios extensos
- División en pestañas o secciones dentro de la misma página (ej. `KnowledgeAdminNav`, detalle de cambio con `focusSection`).
- Formularios por metadatos: `DynamicServiceForm` renderiza 16 tipos de campo definidos en el backend (`ServiceVersionDetailDto.formSections/formFields`) con reglas condicionales JSON validadas en AMBOS lados (`validateDynamicFormClient` + `DynamicFormEvaluator` del backend). Un nuevo tipo de campo requiere cambio en backend y frontend espejo.
- Adjuntos: botón Paperclip + `FormData`; validación de tipo/magic bytes en servidor.

## 4. Validaciones
- Cliente: zod con RHF (formularios de usuario), chequeos manuales (formularios extensos). Mensajes es-MX.
- Servidor: FluentValidation → `ValidationProblemDetails` con `errors` por campo → el frontend los muestra con `Alert destructive` o junto al campo (patrón `ApiError.fieldErrors`).
- Regla de oro: la UI valida para UX; el backend es la única frontera de seguridad.

## 5. Confirmaciones y acciones destructivas
- `window.confirm("¿...?")` con texto explícito en español (etiquetas KB, categorías, archivar servicio, eliminar artículo).
- `Dialog` dedicado cuando la confirmación necesita contexto (mover ticket a estado con `requiresCloseConfirmation` en Kanban; guardado de vistas).
- Acciones destructivas visuales: `Button variant="destructive"` / `Alert variant="destructive"`.

## 6. Estados de carga
- Spinner ad-hoc: `h-8 w-8 animate-spin rounded-full border-2 border-primary border-t-transparent` centrado con texto "Cargando …".
- Durante verificación de sesión: pantalla completa "Verificando sesión segura...".
- **No existe componente Skeleton**: no usar `animate-pulse` (no hay precedente); replicar el patrón spinner/texto.
- TanStack Query: `isLoading`/`isPending` de la query para condicionar el render.

## 7. Errores
- Mensajes amigables desde `@/lib/api-client.ts`: `resolveHttpErrorMessage(status, problem?)` traduce 0/400/401/403/404/409/413/422/429/500/502-504 a español; `getFriendlyErrorMessage` para Exception genérica.
- Feedback en página: estado local `feedback: { type: "success" | "destructive"; message } | null` renderizado con `<Alert variant={feedback.type}>`, o `setMsg/setErrMsg` con dos Alerts.
- **No existe librería de toasts** (sin sonner/react-hot-toast): el patrón es feedback inline con `Alert`. Mantenerlo.

## 8. Permisos de interfaz
- `useAuthStore().hasPermission("...")` (Zustand; concede todo si el rol es `Superadministrador`).
- Sidebar: `filterAuthorizedSections(hasPermission)` filtra la navegación.
- Botones/acciones: checks inline (`canCreate`, `canBulk`, `canExport`).
- Componentes que se autoocultan sin permiso: `LinkedChangesCard` devuelve `null`.
- Tabs condicionales: `KnowledgeAdminNav` muestra pestañas según permiso.
- **No existe componente `<Can>` genérico**: seguir el patrón de checks inline.
- Regla crítica: la UI solo oculta/habilita; TODA decisión de acceso real vive en el backend (`[RequirePermission]`).

## 9. Actualizaciones en tiempo real (SignalR)
- Hooks: `useTicketSignalR(ticketId?)` y `useNetpulseSignalR(enabled)` en `frontend/src/hooks/`.
- Conexión a `${API_BASE_URL}/hubs/tickets` con `withCredentials: true` y header `X-CSRF-TOKEN`.
- Estrategia uniforme: **al recibir un evento → invalidar queryKeys de TanStack Query** (`queryClient.invalidateQueries({ queryKey: ["tickets"] })` etc.), nunca mutar estado local de datos.
- Indicador de conexión (`Radio` icon + `signalrConnected`) en la página de tickets.
- Eventos que invalidan: `TicketCreated/Updated/Moved`, `TicketPublicMessageAdded`, `TicketInternalNoteAdded`, `NotificationReceived`, `Netpulse*`, `AssetsUpdated`, `Problem*`, `KnownErrorUpdated`, `Change*`, `CabUpdated`.

## 10. Notificaciones
- Campana en header con popover; query `["notifications"]` con polling 30 s + invalidación por SignalR (`NotificationReceived`).
- Badge de no leídos en sidebar (`SidebarCounts.notificationsUnread`).
- Marcar leído: mutation + invalidación.

## 11. Kanban y drag & drop
- `KanbanBoard` (`frontend/src/features/tickets/kanban-board.tsx`) con @dnd-kit: `PointerSensor` distance 6, `DragOverlay`, columnas droppables, resaltado `isOver` con `border-primary bg-blue-50/70`.
- `canMove` prop controla permiso; confirmación de cierre vía `requiresCloseConfirmation` del catálogo de estados del backend.

## 12. Modales, drawers y popovers
- Modal: `Dialog` de `@/components/ui/dialog` (controlado, `open`/`onOpenChange`).
- Drawer móvil del sidebar y flyout del sidebar colapsado: `fixed` + overlay `bg-slate-950/50` (implementación inline en `admin-shell.tsx`/`admin-sidebar.tsx`).
- Popovers (notificaciones, perfil): inline con `useState` + cierre por clic externo/Escape.

## 13. Accesibilidad (convenciones existentes)
- `aria-label`, `aria-expanded`, `aria-modal`, `role="dialog"` consistentes; botones con `title` cuando solo son iconos.
- Teclado: Ctrl/Cmd+K búsqueda, Escape cierra modales/popovers/flyout.
- Focus visible: `focus-visible:ring-2 ring-ring ring-offset-2`.

## 14. Exportaciones
- PDF con `jspdf` (etiquetas QR de activos: 90×50 mm, bulk 2 columnas×10/página).
- CSV/XLSX del lado servidor (ClosedXML en backend; el frontend llama al endpoint de export con permiso `*.export`).

## 15. Checklist para una pantalla nueva
- [ ] Ruta bajo `(admin)` con su sección en `ADMIN_NAV_SECTIONS` + permisos.
- [ ] Título `text-2xl font-bold` + descripción + acciones del header.
- [ ] Tabla con `Card p-0`, filtros arriba, paginación 25, fila clicable.
- [ ] `Badge` de estados con mapa de constantes del módulo.
- [ ] Permisos con `hasPermission` inline; componente se degrada sin permiso.
- [ ] Estados: spinner carga, texto vacío, `Alert` feedback éxito/error.
- [ ] Fechas `formatDateMx`; textos es-MX; folios `font-mono text-xs`.
- [ ] Queries con queryKey completa; invalidación vía hooks SignalR si aplica.
