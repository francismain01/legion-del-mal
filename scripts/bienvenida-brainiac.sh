#!/bin/bash
# ================================================
# 🤖 Bienvenida Automática de Brainiac
# ================================================
# Responde de inmediato cuando una persona crea un issue:
#   "tu issue está siendo revisado por Brainiac".
#
# Lo ejecuta el workflow:
#   .github/workflows/07-bienvenido-brainiac.yml
#
# Variables de entorno requeridas (las pasa el workflow):
#   GH_TOKEN      - token con permiso issues: write
#   REPO          - repositorio (owner/nombre)
#   ISSUE_NUMBER  - número del issue creado
#   ISSUE_TITLE   - título del issue
#   ISSUER        - usuario que creó el issue
# ================================================

echo "╔══════════════════════════════════════════╗"
echo "║   🤖 BIENVENIDA AUTOMÁTICA DE BRAINIAC  ║"
echo "╚══════════════════════════════════════════╝"
echo ""
echo "Fecha: $(date -u +"%d/%m/%Y - %H:%M UTC")"
echo ""

# ──────────────────────────────────────────
# Validar que Brainiac tenga todo lo necesario
# ──────────────────────────────────────────
FALTAN=()
for VAR in GH_TOKEN REPO ISSUE_NUMBER ISSUE_TITLE ISSUER; do
  if [ -z "${!VAR:-}" ]; then
    FALTAN+=("$VAR")
  fi
done

if [ ${#FALTAN[@]} -gt 0 ]; then
  echo "  ❌ Faltan variables de entorno: ${FALTAN[*]}"
  echo "     Brainiac no puede leer el issue sin ellas."
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "  ❌ No se encontró el CLI 'gh' en el runner."
  exit 1
fi

# ──────────────────────────────────────────
# Reconocimiento del nuevo issue
# ──────────────────────────────────────────
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🧠 Brainiac detecta un nuevo issue: #$ISSUE_NUMBER"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Título:        $ISSUE_TITLE"
echo "  Reportado por: @$ISSUER"
echo "  Repositorio:   $REPO"
echo ""

# ──────────────────────────────────────────
# Construir la respuesta para el issue
# ──────────────────────────────────────────
BODY=$(cat <<EOF
## 🤖 ¡Hola, @$ISSUER! Soy Brainiac

**Tu issue #$ISSUE_NUMBER — "$ISSUE_TITLE" — está siendo revisado por Brainiac** en este mismo momento.

| Paso del análisis | Estado |
| --- | --- |
| 📥 Reporte recibido por el Consejo de la Legión | ✅ Completado |
| 🔄 Brainiac analiza el problema | 🔄 En curso |
| 📨 Respuesta para quien lo reportó | ⏳ Pendiente |

Mientras termino el análisis, puedes agregar **capturas, mensajes de consola o pasos para reproducir el problema** para que el proceso sea aún más rápido.

_Transmitido desde la Fortaleza de Brainiac — La Legión del Mal._
EOF
)

# ──────────────────────────────────────────
# Transmitir el comentario al issue
# ──────────────────────────────────────────
echo "📡 Transmitiendo respuesta al issue #$ISSUE_NUMBER..."

if gh issue comment "$ISSUE_NUMBER" --repo "$REPO" --body "$BODY"; then
  echo "  ✅ Respuesta enviada."
  echo "     Brainiac: 'Tu issue está siendo revisado.'"
  exit 0
else
  echo "  ❌ No se pudo publicar el comentario en el issue."
  exit 1
fi
