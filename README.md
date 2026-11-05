# CrediNube · Laboratorio: buscar vulnerabilidades en el contenedor y en la API

> **Contexto:** CrediNube es una fintech ficticia. El proveedor anterior entregó el contenedor y la API
> "funcionando", pero nadie revisó su seguridad. Tu equipo debe **encontrar fallas, explicar su riesgo,
> corregirlas y comprobar el resultado** con evidencia antes y después.
>
> ⚠ Todo es intencionalmente vulnerable y con datos ficticios. Trabaja **solo en tu computadora (127.0.0.1)**.
> No escanees sistemas que no sean tuyos.

## Fases de la actividad

| Fase | Qué haces | Apoyo |
|---|---|---|
| 0 · Preparación | Repositorio, roles y comprobación de herramientas | `revisar_entorno.sh` |
| 1 · Reconocer el sistema | Conocer la API y el contenedor antes de buscar fallas | `docs/fichas_hallazgos.md` (mapa de la API) |
| 2 · Contenedor (control 1) | Buscar vulnerabilidades en la imagen y el Dockerfile | `pistas/1_contenedor_Dockerfile.plantilla` |
| 3 · API por dentro (controles 2 y 3) | Pruebas, matriz manual y lectura del código | `pistas/2_3_api_autorizacion_y_retos.md` |
| 4 · API por fuera (control 4) | Escaneo automático con ZAP | `pistas/4_xss_encabezados_y_zap.md` |
| 5 · Comparar y documentar | ¿Qué detectó cada método? | `docs/fichas_hallazgos.md` |
| 6 · Presentar y reflexionar | Explicar los hallazgos y escribir tus impresiones | `docs/reflexion_individual.md` |

## Estructura

```
credinube-lab/
├── api/Dockerfile, api/.env ← contenedor heredado (control 1)
├── api/src/app.js           ← código de la API (controles 2, 3 y 4)
├── api/test/                ← 7 pruebas funcionales + 15 de seguridad (S01–S15)
├── pistas/                  ← plantillas y pistas, una por control
├── docs/                    ← fichas de hallazgo y reflexión individual
├── evidencias/              ← guarda aquí toda salida ANTES y DESPUÉS
├── pruebas_manuales.sh      ← prueba la API "desde afuera"
├── revisar_controles.sh     ← estado de los 4 controles
├── revisar_entorno.sh       ← ¿están instaladas las herramientas?
└── INSTALACION.md           ← resumen de instalación (ver también el manual en Word)
```

## Comandos de referencia

En Windows usa **Git Bash**. Con Docker en lugar de Podman, cambia `podman` por `docker`.
La explicación de cada paso está en la guía de la actividad.

```bash
# Fase 0
git init && git add . && git commit -m "Estado heredado"

# Fase 1 · terminal 1 (déjala abierta; Ctrl+C para detener)
cd api && node src/server.js
# Fase 1 · terminal 2
cd api && npm run resumen | tee ../evidencias/f1_pruebas_inicio.txt && cd ..

# Fase 2 · contenedor
trivy config api/ | tee evidencias/c1_antes_dockerfile.txt
podman build -t credinube-api:heredada api/
podman save -o ../heredada.tar credinube-api:heredada
trivy image --input ../heredada.tar --severity HIGH,CRITICAL | tee evidencias/c1_antes_imagen.txt
MSYS_NO_PATHCONV=1 podman run --rm credinube-api:heredada cat /app/.env
MSYS_NO_PATHCONV=1 podman run --rm credinube-api:heredada whoami

# Fase 3 · API por dentro (con ZAP abierto como proxy)
PROXY=http://127.0.0.1:8080 ./pruebas_manuales.sh | tee evidencias/f3_matriz_antes.txt

# Al final
./revisar_controles.sh | tee evidencias/estado_controles.txt
git archive -o ../CrediNube_equipo<NN>.zip HEAD
```

`MSYS_NO_PATHCONV=1` evita que Git Bash en Windows cambie `/app/.env` por una ruta de Windows. En Mac no hace nada.

## Reglas del laboratorio
1. **Un commit por control**, con su número: `git add -A && git commit -m "C1: contenedor seguro"`.
2. **No hay commit sin revisión:** antes de cada commit, el revisor pregunta qué estaba mal, a quién afectaba y qué evidencia lo demuestra.
3. Ninguna evidencia sin el comando que la produjo.
4. Nunca modifiques las pruebas para que "pasen".
5. Lo que encuentres y no corrijas se documenta en las fichas: encontrarlo y explicarlo también cuenta.
