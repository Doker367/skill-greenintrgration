#!/usr/bin/env bash
#
# HelpDesk Enterprise — Skill de Arquitectura y Diseño
# Instalador de un solo comando:
#
#   curl -fsSL https://raw.githubusercontent.com/Doker367/skill-greenintrgration/main/install.sh | bash
#
# Instala la skill en el directorio de skills detectado:
#   - OpenCode:  ~/.config/opencode/skills/helpdesk-enterprise-design
#   - Claude:    ~/.claude/skills/helpdesk-enterprise-design
#   - Genérico:  ~/.skills/helpdesk-enterprise-design
#
# Opciones:
#   --dir <ruta>    Instalar en una ruta personalizada
#   --project       Instalar en el proyecto actual (./.opencode/skills o ./.claude/skills)
#   -h | --help     Mostrar ayuda
#
set -euo pipefail

REPO_URL="https://github.com/Doker367/skill-greenintrgration.git"
SKILL_NAME="helpdesk-enterprise-design"
TARBALL_URL="https://codeload.github.com/Doker367/skill-greenintrgration/tar.gz/refs/heads/main"

DEST=""
MODE="global"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir)     DEST="$2"; shift 2 ;;
    --project) MODE="project"; shift ;;
    -h|--help)
      grep -E '^#   ' "$0" | sed 's/^#   //;s/^#//'
      exit 0 ;;
    *) echo "Opción desconocida: $1" >&2; exit 1 ;;
  esac
done

# --- Elegir destino ---------------------------------------------------------
if [[ -z "$DEST" ]]; then
  if [[ "$MODE" == "project" ]]; then
    if [[ -d ".opencode" || -f "opencode.json" ]]; then
      DEST=".opencode/skills/${SKILL_NAME}"
    elif [[ -d ".claude" || -f ".claude" ]]; then
      DEST=".claude/skills/${SKILL_NAME}"
    else
      DEST=".opencode/skills/${SKILL_NAME}"   # OpenCode la autodetecta al crear el dir
    fi
  else
    if [[ -d "${HOME}/.config/opencode" ]]; then
      DEST="${HOME}/.config/opencode/skills/${SKILL_NAME}"
    elif [[ -d "${HOME}/.claude" ]]; then
      DEST="${HOME}/.claude/skills/${SKILL_NAME}"
    else
      DEST="${HOME}/.config/opencode/skills/${SKILL_NAME}"
    fi
  fi
fi

mkdir -p "$(dirname "$DEST")"

# --- Descargar ---------------------------------------------------------------
if [[ -d "$DEST" && -f "$DEST/SKILL.md" ]]; then
  echo "↻ La skill ya existe en: $DEST — actualizando..."
  if command -v git >/dev/null 2>&1 && [[ -d "$DEST/.git" ]]; then
    git -C "$DEST" fetch --all --quiet && git -C "$DEST" reset --hard origin/main --quiet
    echo "✓ Actualizada."
    exit 0
  fi
  rm -rf "$DEST"
fi

echo "→ Instalando en: $DEST"

if command -v git >/dev/null 2>&1; then
  git clone --depth 1 "$REPO_URL" "$DEST" >/dev/null 2>&1
  rm -rf "$DEST/.git"
else
  # Fallback sin git: tarball
  TMP="$(mktemp -d)"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$TARBALL_URL" | tar -xz -C "$TMP"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO- "$TARBALL_URL" | tar -xz -C "$TMP"
  else
    echo "✗ Se requiere git, curl o wget." >&2; exit 1
  fi
  INNER="$(find "$TMP" -maxdepth 1 -mindepth 1 -type d | head -1)"
  mkdir -p "$DEST"
  mv "$INNER"/* "$DEST"/
  rm -rf "$TMP"
fi

# --- Verificar ---------------------------------------------------------------
if [[ ! -f "$DEST/SKILL.md" ]]; then
  echo "✗ La instalación falló: no se encontró SKILL.md en $DEST" >&2
  exit 1
fi

echo "✓ Skill instalada en: $DEST"
echo ""
echo "Contenido:"
find "$DEST" -maxdepth 2 -type f | sed "s|$DEST/|  |" | sort
echo ""
echo "Uso: los agentes (OpenCode, Claude Code, etc.) la cargarán automáticamente"
echo "     por su frontmatter de SKILL.md (diseño y arquitectura HelpDesk Enterprise)."
