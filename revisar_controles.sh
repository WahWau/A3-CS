#!/usr/bin/env bash
# Estado de los controles 1–4: te dice qué te falta. NO sustituye tus fichas ni tus evidencias.
# Uso (desde la carpeta credinube-lab; en Windows con Git Bash):  ./revisar_controles.sh
set -u
cd "$(dirname "$0")"
LISTOS=0
marca() { if [ "$1" = ok ]; then echo "  ✔ $2"; LISTOS=$((LISTOS+1)); else echo "  ✖ $2"; [ -n "${3:-}" ] && echo "      → $3"; fi; }

if ! command -v trivy >/dev/null 2>&1; then echo "Falta Trivy: revisa el manual de instalación."; exit 1; fi
API=$(trivy config --quiet api/ 2>/dev/null)
PRUEBAS=$(cd api && npm run resumen --silent 2>/dev/null)
pasa() { echo "$PRUEBAS" | grep -q "✔ $1 "; }

echo
echo "Estado de los controles de CrediNube"
echo

# Control 1 · contenedor
C1=""
grep -qiE '^(ARG NODE_IMAGE=|FROM )node:(14|16|18|20)' api/Dockerfile && C1="$C1 imagen base sin soporte;"
echo "$API" | grep -q "DS-0031" && C1="$C1 secreto en ENV (DS-0031);"
echo "$API" | grep -q "DS-0002" && C1="$C1 corre como root (DS-0002);"
grep -qx '\.env' api/.dockerignore 2>/dev/null || C1="$C1 falta .env en api/.dockerignore;"
if [ -z "$C1" ]; then marca ok "Control 1 · Contenedor actualizado, sin secretos y sin root"
else C1="${C1# }"; marca no "Control 1 · Contenedor actualizado, sin secretos y sin root" "${C1%;}"; fi

# Controles 2, 3 y 4 · API
pasa S02 && marca ok "Control 2 · Autorización por rol (S02)" || marca no "Control 2 · Autorización por rol (S02)" "Un usuario normal todavía entra a /api/admin/usuarios"
pasa S04 && marca ok "Control 3 · Cada cliente solo ve su cuenta (S04, BOLA)" || marca no "Control 3 · Cada cliente solo ve su cuenta (S04, BOLA)" "Ana todavía puede leer la cuenta 102"
if pasa S11 && pasa S12 && pasa S13; then marca ok "Control 4 · XSS y encabezados de seguridad (S11–S13)"
else marca no "Control 4 · XSS y encabezados de seguridad (S11–S13)" "Revisa npm run resumen: alguna de S11, S12 o S13 sigue en rojo"; fi

if echo "$PRUEBAS" | grep -q "0 funcionales)"; then echo "  ✔ Las 7 pruebas funcionales siguen en verde"
else echo "  ✖ ATENCIÓN: una prueba funcional está en rojo. Ejecuta 'cd api && npm run resumen'."; fi

echo
echo "Controles listos: $LISTOS de 4"
echo "Recuerda: cada control necesita su ficha en docs/fichas_hallazgos.md con evidencia ANTES y DESPUÉS."
