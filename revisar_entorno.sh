#!/usr/bin/env bash
# Antes de la práctica: revisa que tu computadora tenga todo lo necesario.
# Uso (Windows: desde Git Bash):  ./revisar_entorno.sh
set -u
OK=0; FALTA=0
bien()  { echo "  ✔ $1"; OK=$((OK+1)); }
mal()   { echo "  ✖ $1"; FALTA=$((FALTA+1)); }
aviso() { echo "  ⚠ $1"; }

echo "== Obligatorias =="
command -v git >/dev/null && bien "Git $(git --version | awk '{print $3}')" || mal "Git no instalado → https://git-scm.com"

if command -v node >/dev/null; then
  V=$(node -p 'process.versions.node'); MA=${V%%.*}; MI=$(echo "$V" | cut -d. -f2)
  if [ "$MA" -ge 24 ]; then bien "Node.js $V (LTS recomendada)"
  elif [ "$MA" -eq 22 ] && [ "$MI" -ge 13 ]; then aviso "Node.js $V funciona, pero se recomienda Node 24 o 26 (LTS)"; OK=$((OK+1))
  else mal "Node.js $V es antiguo o sin soporte → instala la versión LTS (https://nodejs.org)"; fi
else mal "Node.js no instalado → https://nodejs.org (versión LTS)"; fi

if command -v trivy >/dev/null; then
  T=$(trivy --version 2>/dev/null | awk '/^Version/{print $2}')
  case "$T" in
    0.69.4|0.69.5|0.69.6) mal "Trivy $T es una versión COMPROMETIDA (CVE-2026-33634). Desinstálala y rota tus credenciales.";;
    *) TMA=$(echo "$T" | cut -d. -f2)
       if [ "${TMA:-0}" -ge 72 ]; then bien "Trivy $T"; else aviso "Trivy $T: actualiza a 0.72.0 o posterior"; OK=$((OK+1)); fi;;
  esac
else mal "Trivy no instalado → https://github.com/aquasecurity/trivy/releases (verifica el checksum)"; fi

echo "== Contenedores =="
if command -v docker >/dev/null && docker info >/dev/null 2>&1; then bien "Docker en ejecución"
elif command -v podman >/dev/null && podman info >/dev/null 2>&1; then bien "Podman en ejecución"
elif command -v docker >/dev/null || command -v podman >/dev/null; then mal "Motor de contenedores instalado pero NO iniciado: abre Docker Desktop / Podman Desktop"
else mal "Sin Docker ni Podman → https://podman-desktop.io (libre) o Docker Desktop"; fi

echo "== Otras =="
command -v curl >/dev/null && bien "curl (para la matriz de pruebas manuales)" || mal "curl no encontrado (Git Bash lo incluye)"
command -v java >/dev/null && bien "Java (lo necesita ZAP)" || aviso "Java no encontrado en la terminal: si ZAP abre bien, puedes ignorar este aviso"

echo
if [ "$FALTA" -eq 0 ]; then echo "LISTO ✅  ($OK verificaciones correctas)"; else echo "FALTAN $FALTA herramienta(s) ❌ — revisa INSTALACION.md"; fi
