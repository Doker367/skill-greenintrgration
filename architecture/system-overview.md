# Visión General del Sistema — HelpDesk Enterprise

> Auditoría: 2026-12-08 · Commit `fbd057a` · Rama `feat/phase8-problem-management-portal-audit`.
> Este documento resume la arquitectura REAL encontrada en `/Users/doker/HelpDeskEnterprise`. Para detalles visuales ver `../design-system/`; para el código copiable ver `../code/`.

## Stack real

| Capa | Tecnología |
|---|---|
| Backend | ASP.NET Core 10 (net10.0), EF Core 10 + Npgsql, PostgreSQL 17, Redis 7 (SignalR backplane + revocación de sesiones + locks), MinIO (S3 privado), Hangfire (PostgreSQL), SignalR, MailKit, Serilog |
| Frontend | Next.js 16.5 (App Router), React 19.3, TypeScript 5 (strict, alias `@/*`), Tailwind CSS 4.3.3 (CSS-first), TanStack Query 5, Zustand 5, react-hook-form + zod, lucide-react, @dnd-kit, @xyflow/react, jspdf, qrcode, cva + clsx + tailwind-merge |
| Infra | Docker Compose (dev + full), imágenes multi-stage con usuario no-root, puertos solo en 127.0.0.1 |

## Organización del monorepo

```
HelpDeskEnterprise/
├── backend/
│   ├── HelpDesk.sln
│   ├── src/
│   │   ├── HelpDesk.SharedKernel/        # BaseEntity (Guid v7, audit, soft delete), Result<T>, Permisos, IFileStorageService
│   │   ├── Modules/                      # 13 módulos: Domain (entidades) + Application (interfaces, DTOs, validadores FluentValidation)
│   │   │   ├── HelpDesk.Modules.Identity/        # ... y 12 más (Tickets, Sla, Automation, Communications,
│   │   │   └── ...                                 #   KnowledgeBase, Assets, ProblemManagement, ChangeManagement,
│   │   │                                           #   ServiceCatalog, NetpulseIntegration, Organization, SupportTeams)
│   │   ├── HelpDesk.Infrastructure/     # AppDbContext (~120 DbSets), implementaciones de TODOS los servicios,
│   │   │                                #   Hangfire jobs, SignalR hub, MinIO, seguridad JWT/RBAC, migraciones EF
│   │   └── HelpDesk.Api/                # 36 controladores (~421 endpoints), Program.cs, middleware (excepciones, CSRF)
│   └── tests/                           # UnitTests (xUnit) + IntegrationTests (WebApplicationFactory + Testcontainers)
├── frontend/                            # Next.js 16 (ver architecture/frontend-architecture.md)
│   ├── e2e/                             # Playwright (10 specs)
│   └── src/{app,components,features,hooks,lib,services,stores,types}
├── infra/                               # docker-compose dev/full, Dockerfiles, minio-init.sh, scripts up/down
└── docs/                                # ADRs, guías por fase, reportes QA
```

## Decisiones arquitectónicas clave (resumen de 20 ADRs en `docs/architecture/decisions.md`)

1. **ADR-001 — Monolito modular**: módulos con solo Domain+Application; implementaciones centralizadas en Infrastructure; los módulos NO se referencian entre sí (solo SharedKernel); el cruce ocurre vía interfaces y el AppDbContext compartido.
2. **ADR-002 — JWT corto (15 min) + refresh tokens rotativos (7 días) en cookies HttpOnly** (`helpdesk_access` en `/`, `helpdesk_refresh` en `/api/auth`); revocación inmediata en Redis.
3. **ADR-003 — RBAC granular**: permisos en BD evaluados por `[RequirePermission("...")]` (policies dinámicas `"Permission:{code}"`); el frontend solo oculta controles.
4. **ADR-005 — Archivos en MinIO privado** (bucket `helpdesk-files`, IAM de mínimos privilegios, magic bytes + SHA-256).
5. **ADR-006 — Migraciones EF explícitas + `AuditSaveChangesInterceptor`** (audit fields automáticos + soft delete global `IsDeleted` con query filters).
6. **ADR-007 — es-MX + zona horaria configurable** (`OrganizationSettings.TimeZoneId`, fechas UTC en backend, `formatDateMx` en frontend).
7. **ADR-013 — Layout admin de viewport fijo** `100dvh` con scroll único en main (ver `../design-system/layouts.md`).
8. **ADR-019 — Permisos comprimidos en claim único `permz`** (GZip+Base64URL) para no exceder el límite de cookie de 4 KB; formularios dinámicos declarativos evaluados por `DynamicFormEvaluator` (sin JS arbitrario).
9. **ADR-020 — Inbox durable para NetPulse**: webhook HMAC-SHA256 con anti-replay, idempotencia por `EventId`, claim atómico + advisory lock + dead-letter en Hangfire.

## Esquemas PostgreSQL por módulo

`identity`, `organization`, `teams`, `tickets`, `sla`, `automation`, `communications`, `kb`, `assets`, `problems`, `changes`, `servicecatalog`, `integrations`, `hangfire` (+ `monitoring` huérfano de la Fase 6 retirada). Folios con secuencias nativas: `HD-` tickets, `PRB-`/`KE-` problemas, `CHG-`/`CAB-` cambios, `SR-` solicitudes, `ACT-`/`RES-` activos.

## Módulos existentes (estado real)

| Módulo | Estado |
|---|---|
| Identity, Organization, SupportTeams, Tickets, SLA, Automation, Communications, KnowledgeBase, Assets/CMDB, ProblemManagement+KEDB, ChangeManagement, ServiceCatalog, NetpulseIntegration | ✅ Implementados (13/13) |
| Portal de Autoservicio (`/portal`) | ✅ Implementado |
| Operations Intelligence (BI corporativo) | ❌ Ausente (solo analíticas por módulo) |
| Módulo global de Reportes/Auditoría | ⚠️ Parcial (analíticas distribuidas; `audit.view` definido sin endpoint) |
| Monitoring/NOC interno (Fase 6) | ❌ Retirado (delegado a NetPulse; migración y esquema `monitoring` quedan huérfanos en BD) |

## Reglas de oro si se replica esta arquitectura

1. Frontend y backend desacoplados: comunicación exclusiva por API REST (`/api/*`) + SignalR (`/hubs/tickets`); el frontend nunca toca la BD.
2. Toda validación real en backend (FluentValidation); el frontend valida solo para UX.
3. Seguridad: cookies HttpOnly + CSRF double-submit (`helpdesk_csrf` + header `X-CSRF-TOKEN`) en mutaciones.
4. Texto UI siempre es-MX; fechas con `Intl.DateTimeFormat("es-MX")` y zona horaria configurada.
5. Nuevas capacidades = nuevo módulo con su esquema de BD propio, no tablas en esquemas ajenos.
