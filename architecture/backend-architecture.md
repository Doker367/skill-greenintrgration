# Arquitectura Backend (referencia) — HelpDesk Enterprise

> Fuente: `/Users/doker/HelpDeskEnterprise/backend` (auditoría 2026-12-08, commit `fbd057a`).
> Documento de REFERENCIA condensado: describe cómo está construido el backend por si el nuevo proyecto replica sus patrones. Los detalles operativos completos viven en el repositorio original.

## 1. Proyectos (solución `backend/HelpDesk.sln`)

| Proyecto | Rol |
|---|---|
| `HelpDesk.SharedKernel` | `BaseEntity` (Guid v7 en cliente, `IAuditableEntity`, `ISoftDeletable`), `Result`/`Result<T>` con `ErrorType`, catálogo `SystemRoles` (5 roles) + `Permissions` (~160 constantes), `PermissionTokenCodec`, `IFileStorageService` |
| `HelpDesk.Modules.*` (13) | SOLO `Domain/` (entidades) + `Application/` (interfaces de servicio, DTOs/records, validadores FluentValidation). **Sin lógica ni persistencia.** |
| `HelpDesk.Infrastructure` | Implementa TODOS los contratos: servicios por módulo, `AppDbContext` (~120 DbSets, esquemas por módulo), migraciones EF, Hangfire, SignalR, MinIO, MailKit, JWT/RBAC |
| `HelpDesk.Api` | 36 controladores (~421 endpoints), Program.cs (composición), middleware |

**Regla de acoplamiento:** los módulos solo referencian SharedKernel. Infrastructure referencia los 13 módulos e implementa sus interfaces. La comunicación entre módulos es por interfaces inyectadas (`ITicketRealtimeNotifier`, `IInternalNotificationService`, `IIncidentService`) y tablas puente.

## 2. Pipeline de middleware (orden exacto, `Program.cs`)

```
1. GlobalExceptionMiddleware        → ProblemDetails + traceId (499/400/409/404/500)
2. UseSwagger (Development) / UseHsts (producción)
3. UseSerilogRequestLogging()
4. UseCors("FrontendPolicy")        → orígenes configurados + AllowCredentials
5. UseRateLimiter()                 → "auth" 15 req/min; "netpulse-webhook" 240/60s
6. CsrfProtectionMiddleware         → double-submit cookie vs X-CSRF-TOKEN (Bearer exento)
7. UseAuthentication()             → JWT Bearer o cookie helpdesk_access + revocación Redis
8. UseAuthorization()               → policies dinámicas "Permission:{code}"
9. MapControllers() + MapHub<TicketHub>("/hubs/tickets")
```

## 3. Patrones verificados (lo que hay y lo que NO hay)

| Patrón | Estado |
|---|---|
| CQRS / MediatR | ❌ No existe. Controlador → servicio de aplicación directo |
| Repositorios | ❌ No hay capa de repositorios. Servicios inyectan `AppDbContext` + LINQ a DTOs |
| Result pattern | ✅ `Result`/`Result<T>` en servicios; `ToActionResult()` mapea ErrorType → 400/401/403/404/409 |
| Validación | ✅ FluentValidation 12 con filtro global (`ValidationProblemDetails` 400) |
| Eventos de dominio | ❌ Sin dispatcher formal; reacción entre módulos por interfaces directas + Hangfire |
| Transacciones | `SaveChanges` de EF; transacción explícita solo en el inbox NetPulse; `EnableRetryOnFailure(3)` |
| Concurrencia | Optimista: `RowVersion` = xmin PostgreSQL en 8 entidades + `IsConcurrencyToken` en estados de aprobación → 409 |
| IDs | Guid v7 generados en cliente (`Guid.CreateVersion7()`); folios de negocio con secuencias PostgreSQL (`nextval`) |
| Soft delete + auditoría | `AuditSaveChangesInterceptor`: CreatedAt/By, UpdatedAt/By, Delete→`IsDeleted`, + `HasQueryFilter(!IsDeleted)` |

## 4. Segresados de persistencia

- Esquemas por módulo: `identity`, `organization`, `teams`, `tickets`, `sla`, `automation`, `communications`, `kb`, `assets`, `problems`, `changes`, `servicecatalog`, `integrations` (+ `hangfire` del storage).
- 12 migraciones EF en orden de fases (la última: `20261204184440_Phase11NetpulseIntegration`); `DatabaseSeeder` siembra permisos/roles/catálogos al arrancar.
- `infra/postgres/init.sql` solo crea extensiones `uuid-ossp`, `pg_trgm`, `unaccent`.

## 5. Procesamiento asíncrono (Hangfire, PostgreSQL, workers=2)

14 jobs recurrentes registrados en `Program.cs` (SLA monitor cada minuto, automatización cada 2, email inbound cada 2 / outbox cada 1, KB stats cada 15, alertas cada 6h, asset discovery cada 12h, change/service-request monitor cada 5, netpulse recovery cada 2, retención diaria) + `ProcessNetpulseEventJob` fire-and-forget con reintentos 10/30/60/120/300s. Todos con `[DisableConcurrentExecution]` y `SystemExecutionContext` (AsyncLocal) para actuar sin HttpContext.

## 6. API REST — convenciones

- Rutas kebab-case (`/api/service-requests`), GUIDs en templates `{id:guid}`, prefijo `/api/portal/*` para el portal con aislamiento por propietario estricto.
- ~421 endpoints en 36 controladores; `[RequirePermission("...")]` con 59 combinaciones; anónimos solo auth/health/KB público/webhook HMAC.
- Errores: ProblemDetails RFC 7807 con extensiones `code` y `traceId`; paginación con DTOs `PagedResult<T>` por módulo (page/pageSize/totalCount).

## 7. Seguridad (resumen)

- JWT HS256 15 min + refresh rotativo 7 días (hash SHA-256 en BD, familias con detección de reutilización) en cookies HttpOnly; revocación inmediata vía Redis.
- RBAC: 5 roles, ~160 permisos, claim comprimido `permz` (GZip+Base64URL), policies dinámicas.
- Archivos: MinIO privado, whitelist de extensiones, magic bytes, SHA-256, anti-IDOR por matriz de acceso en `FilesController`.
- Secretos solo por variables de entorno (nunca en `appsettings.json` ni Git); AES-256-GCM para credenciales SMTP/IMAP y claves de licencias.

## 8. Observabilidad

Serilog (consola) + `GET /health` manual (PostgreSQL/Redis/MinIO, 503 si falla algo). Sin Hangfire dashboard, sin OpenTelemetry, sin métricas — puntos a considerar MEJORAR en el nuevo proyecto.

## 9. Si replicas este backend en el nuevo proyecto

1. Mantén la separación: contratos (`Application`) en proyectos de módulo; implementaciones en Infrastructure; controladores delgados que traducen `Result` → HTTP.
2. Reutiliza SharedKernel: `BaseEntity` + `Result` + `Permissions` + `IFileStorageService` son el pegamento de todo.
3. Un esquema PostgreSQL por módulo; migraciones EF explícitas + seeder idempotente.
4. Toda validación en FluentValidation; toda autorización por `[RequirePermission]`, nunca por rol directo.
5. Trabajos de fondo con Hangfire con `[AutomaticRetry]` + `[DisableConcurrentExecution]` + actor de sistema para auditoría.
