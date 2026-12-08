# HelpDesk Enterprise — Skill de Arquitectura y Diseño

Skill independiente que documenta **cómo fue diseñado y construido HelpDesk Enterprise** para poder **crear un nuevo proyecto con exactamente el mismo diseño** (paleta, tipografía, componentes, layouts, tamaños y comportamiento responsive/móvil) y la misma arquitectura.

- **Auditoría:** 2026-12-08 · Commit `fbd057a` · Rama `feat/phase8-problem-management-portal-audit`
- **Repositorio origen:** `/Users/doker/HelpDeskEnterprise` (no fue modificado)
- **Punto de entrada:** `SKILL.md`

## Instalación (un comando)

```bash
curl -fsSL https://raw.githubusercontent.com/Doker367/skill-greenintrgration/main/install.sh | bash
```

El instalador detecta el agente y deja la skill en el directorio correcto (`~/.config/opencode/skills/` para OpenCode, `~/.claude/skills/` para Claude Code). Opciones:

```bash
# Instalar en el proyecto actual (./.opencode/skills o ./.claude/skills)
curl -fsSL https://raw.githubusercontent.com/Doker367/skill-greenintrgration/main/install.sh | bash -s -- --project

# Instalar en una ruta personalizada
curl -fsSL https://raw.githubusercontent.com/Doker367/skill-greenintrgration/main/install.sh | bash -s -- --dir ~/mis-skills

# Instalación manual sin script
git clone --depth 1 https://github.com/Doker367/skill-greenintrgration.git \
  ~/.config/opencode/skills/helpdesk-enterprise-design
```

## Estructura

```
HelpDeskEnterprise-Architecture-Skill/
├── SKILL.md                       # Punto de entrada de la Skill (activación, reglas, índice)
├── README.md                      # Este archivo
│
├── architecture/
│   ├── system-overview.md         # Stack, monorepo, ADRs (20), esquemas, módulos
│   ├── frontend-architecture.md   # App Router, capas, api-client, estado, SignalR, E2E
│   └── backend-architecture.md    # Monolito modular, pipeline, patrones (referencia)
│
├── design-system/
│   ├── design-system.md           # Índice y principios del sistema visual
│   ├── colors-and-tokens.md       # Variables CSS exactas + paletas semánticas
│   ├── typography.md              # Geist/Geist Mono, escalas, fechas es-MX
│   ├── layouts.md                 # AdminShell 100dvh, PortalShell, esqueleto de página
│   ├── navigation.md              # Sidebar, breadcrumbs, búsqueda global Ctrl+K
│   ├── components.md              # Catálogo de componentes con props reales
│   ├── tables-and-forms.md       # Tablas, filtros, paginación 25, RHF+zod
│   ├── responsive-and-mobile.md   # Breakpoints, drawer móvil, tamaños táctiles exactos
│   └── ux-patterns.md            # Patrones UX + checklist de pantalla nueva
│
└── code/                          # CÓDIGO FUENTE LISTO PARA COPIAR
    ├── README.md                  # Instalación y mapeo de archivos
    ├── globals.css                # Tokens Tailwind 4 (verbatim)
    ├── app/layout.tsx             # Layout raíz (Geist, es-MX)
    ├── lib/utils.ts               # cn(), formatDateMx(), getCookie()
    └── ui/                        # button, card, badge, input, label,
                                   # dialog, table, alert (verbatim)
```

## Uso rápido en un nuevo proyecto

```bash
# 1. Crear proyecto Next.js 16 + Tailwind 4
npx create-next-app@latest mi-proyecto --typescript --tailwind --app
cd mi-proyecto

# 2. Dependencias del diseño (ver code/README.md)
npm i class-variance-authority clsx tailwind-merge lucide-react

# 3. Copiar
cp <skill>/code/globals.css src/app/globals.css
cp <skill>/code/lib/utils.ts src/lib/utils.ts
cp <skill>/code/ui/*.tsx src/components/ui/
cp <skill>/code/app/layout.tsx src/app/layout.tsx   # adaptar metadata

# 4. Configurar alias @/* en tsconfig.json y construir pantallas siguiendo
#    design-system/responsive-and-mobile.md y design-system/ux-patterns.md
```

## Instalar la Skill en agentes

- **OpenCode:** copiar la carpeta a `~/.config/opencode/skills/helpdesk-enterprise-design/` (o a `.opencode/skills/` del proyecto) de modo que `SKILL.md` quede en la raíz de la skill.
- **Claude Code:** copiar a `~/.claude/skills/helpdesk-enterprise-design/` (o `.claude/skills/` del proyecto).
- **Otros agentes compatibles:** cualquier herramienta que cargue skills desde un directorio con `SKILL.md` en su raíz.

## Nota de vigencia

Esta documentación refleja el commit `fbd057a` (2026-12-08). Si HelpDesk Enterprise evoluciona, **verificar contra el código real** antes de confiar en rutas, medidas o componentes concretos.
