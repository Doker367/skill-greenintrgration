# Tablas y Formularios — HelpDesk Enterprise

> Patrones verificados en páginas reales: `frontend/src/app/(admin)/tickets/page.tsx`, `activos/page.tsx`, `problemas/page.tsx`, `cambios/page.tsx`, `servicios/page.tsx`.

## 1. Tablas de datos

### Estructura estándar
Usar siempre las primitivas de `@/components/ui/table`:

```tsx
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";

<Card>
  <CardContent className="p-0">
    <Table>
      <TableHeader>
        <TableRow>
          <TableHead>Folio</TableHead>
          <TableHead>Asunto</TableHead>
          <TableHead>Estado</TableHead> {/* ... */}
        </TableRow>
      </TableHeader>
      <TableBody>
        {items.map((item) => (
          <TableRow key={item.id} className="cursor-pointer" onClick={() => router.push(`/tickets/${item.id}`)}>
            <TableCell className="font-mono text-xs">{item.ticketNumber}</TableCell>
            <TableCell>{item.subject}</TableCell>
            <TableCell><Badge variant={...}>{label}</Badge></TableCell>
          </TableRow>
        ))}
      </TableBody>
    </Table>
  </CardContent>
</Card>
```

Convenciones verificadas:
- `Card` con `CardContent className="p-0"` para que la tabla ocupe todo el ancho.
- Fila clicable: `className="cursor-pointer"` + `onClick` → `router.push` (navegación a la página de detalle).
- Folios y códigos: `font-mono text-xs`.
- Celdas de estado: siempre `Badge` con variante derivada del mapa de constantes del módulo (ej. `CHANGE_STATUS_VARIANTS`).
- Fechas: `formatDateMx(...)` de `@/lib/utils`.
- Columna de acciones: iconos `Button variant="ghost" size="icon"` con `title`/`aria-label`.

### Estado vacío de tabla
Fila `<TableRow><TableCell colSpan={n} className="h-32 text-center text-sm text-muted-foreground">Sin tickets…</TableCell></TableRow>` (patrón usado en tickets/activos/problemas).

### Filtros (patrón real de `/tickets`)
- Input de texto controlado (`value`, `onChange`) con icono de búsqueda.
- **Selects nativos** `<select className="h-10 rounded-lg border border-input bg-card px-3 text-sm">` (NO existe componente Select).
- Estado local con `useState` por cada filtro + `useMemo`/`useEffect` para disparar la query (TanStack Query con los parámetros en la queryKey).
- **Quick Views** en tickets: chips/botones (`all, mine, team, unassigned, overdue, critical, pending, resolved`).
- **Vistas guardadas**: `SavedTicketFilterDto` (`FilterJson`), botón `BookmarkPlus` y `Dialog` "Guardar vista de filtros" — patrón replicado también en activos, problemas y cambios (`SavedAssetFilter`, `SavedProblemFilter`, `SavedChangeFilter`).
- Orden: `sortBy`/`sortDir` en headers clicables.

### Paginación (patrón inline, NO hay componente Pagination)
`pageSize` fijo **25** por página; pie con botones Anterior/Siguiente (`Button variant="outline" size="sm"`, `disabled` según página) y texto "Página X de Y" (ver `tickets/page.tsx`). El backend devuelve `PagedResult<T> { items, page, pageSize, totalCount }`.

## 2. Formularios

### Dos estilos reales (elegir según el caso)

**A) react-hook-form + zod** — formularios de usuario y críticos (login, `CreateTicketDialog`, registro/restablecimiento del portal):
```tsx
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { z } from "zod";

const schema = z.object({ subject: z.string().min(3, "El asunto debe tener al menos 3 caracteres"), ... });
type FormValues = z.infer<typeof schema>;
const form = useForm<FormValues>({ resolver: zodResolver(schema) });

<form onSubmit={form.handleSubmit(onSubmit)}>
  <Input {...form.register("subject")} />
  {form.formState.errors.subject && <p className="text-sm text-destructive">{form.formState.errors.subject.message}</p>}
</form>
```

**B) `useState` por campo + validación de servidor** — formularios extensos de módulos (`AssetForm` ~20 campos, cambios, diseñador de servicios). Errores del backend llegan como `ApiError.fieldErrors` / `ApiProblemDetails.errors` (RFC 7807) y se muestran con `Alert variant="destructive"`.

### Reglas de validación
- **Siempre validar en cliente** (zod o chequeos manuales) Y **confiar solo en la validación del backend** (FluentValidation server-side): el cliente solo mejora UX, nunca es la frontera de seguridad.
- Mensajes de validación en español.
- Resumen de errores del backend: patrón `FormErrorsSummary({ errors })` de `frontend/src/components/service-catalog/dynamic-service-form.tsx`.

### Elementos de formulario disponibles
- `Input` (`@/components/ui/input`), `Label` (`@/components/ui/label`), `<textarea>` y `<select>` nativos con las mismas clases del Input (`rounded-lg border-input h-10`).
- Checkbox: `<input type="checkbox" className="h-4 w-4 rounded border-input">` nativo.
- Modales de formulario: `Dialog` + botón submit `Button variant="default"` + cancelar `variant="outline"` (patrón `CreateTicketDialog`).

### Adjuntos (patrón verificable en tickets/KB/service requests)
- `<input type="file">` (oculto) + `Button variant="outline"` con icono `Paperclip`.
- Subida multipart: `apiFetch` con `FormData` (el `api-client` lo maneja).
- El backend valida extensión, MIME y *magic bytes* (`MinioFileStorageService`); el cliente muestra `formatFileSize` (en `knowledge-constants.ts`).

## 3. Reglas para nuevas pantallas con tabla/formulario

1. Tabla → `Card p-0` + primitivas `Table` + `Badge` de estado + fila clicable a detalle.
2. Filtros arriba de la tabla (input + selects nativos), estado local, queryKey incluye TODOS los parámetros de filtro para caché correcta.
3. Paginación inline pageSize 25 con `PagedResult<T>` del backend; si el módulo no tiene `PagedResult` propio, reutilizar el patrón de `TicketContracts.cs`.
4. Formulario crítico → RHF+zod; formulario extenso de administración → useState + errores de servidor.
5. Confirmaciones destructivas → `window.confirm(...)` con texto claro (patrón actual) o `Dialog` si requiere más contexto (patrón cierre de ticket en Kanban).
