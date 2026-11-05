#!/usr/bin/env bash
# Matriz de pruebas manuales: prueba la API "desde afuera", como lo haría un usuario o un atacante.
# Uso:  ./pruebas_manuales.sh            (API en http://127.0.0.1:3000)
#       PROXY=http://127.0.0.1:8080 ./pruebas_manuales.sh   (para que el tráfico pase por ZAP)
# Guarda la salida en evidencias/ (ANTES y DESPUÉS de tus correcciones).
set -u
BASE="${BASE:-http://127.0.0.1:3000}"
case "$BASE" in http://127.0.0.1*|http://localhost*) ;; *) echo "Solo se permite localhost"; exit 1;; esac
CURL=(curl -s -o /dev/null -w "%{http_code}")
[ -n "${PROXY:-}" ] && CURL+=(--proxy "$PROXY")

token() { curl -s ${PROXY:+--proxy "$PROXY"} -H 'content-type: application/json' \
  -d "{\"usuario\":\"$1\",\"password\":\"$2\"}" "$BASE/api/login" | sed -E 's/.*"token":"([^"]+)".*/\1/'; }

ANA=$(token ana 'Ana#2026')
ADMIN=$(token admin 'Admin#2026')
fila() { printf "%-48s esperado %-5s obtenido %s\n" "$1" "$2" "$3"; }

echo "=== Matriz CrediNube · $(date -Iseconds) · $BASE ==="
fila "GET /api/admin/usuarios (sin token)"        401     "$("${CURL[@]}" "$BASE/api/admin/usuarios")"
fila "GET /api/admin/usuarios (ana, rol user)"    403     "$("${CURL[@]}" -H "Authorization: Bearer $ANA" "$BASE/api/admin/usuarios")"
fila "GET /api/admin/usuarios (admin)"            200     "$("${CURL[@]}" -H "Authorization: Bearer $ADMIN" "$BASE/api/admin/usuarios")"
fila "GET /api/cuentas/101 (ana, propia)"         200     "$("${CURL[@]}" -H "Authorization: Bearer $ANA" "$BASE/api/cuentas/101")"
fila "GET /api/cuentas/102 (ana, AJENA → BOLA)"   403/404 "$("${CURL[@]}" -H "Authorization: Bearer $ANA" "$BASE/api/cuentas/102")"
fila "GET /api/cuentas/101 (token basura)"        401     "$("${CURL[@]}" -H "Authorization: Bearer basura" "$BASE/api/cuentas/101")"
echo
echo "--- SQLi: nombre=' OR '1'='1  (¿cuántos clientes devuelve?)"
curl -s ${PROXY:+--proxy "$PROXY"} -H "Authorization: Bearer $ANA" \
  "$BASE/api/clientes?nombre=%27%20OR%20%271%27%3D%271"; echo
echo "--- XSS: q=<script>alert(1)</script>  (¿aparece sin escapar?)"
curl -s ${PROXY:+--proxy "$PROXY"} "$BASE/reportes/buscar?q=%3Cscript%3Ealert(1)%3C%2Fscript%3E" | grep -i "resultados"
echo "--- Encabezados de seguridad"
curl -s -D - -o /dev/null ${PROXY:+--proxy "$PROXY"} "$BASE/reportes/buscar?q=x" \
  | grep -iE "content-security-policy|x-content-type-options|x-powered-by" || echo "(ninguno)"
