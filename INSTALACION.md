# Instalación · resumen

Las instrucciones completas están en el **Manual de instalación** (Word, versión Windows o Mac).
Todas las herramientas son gratuitas y se descargan de sus sitios oficiales.

| Herramienta | Para qué | Sitio oficial |
|---|---|---|
| Git (en Windows incluye **Git Bash**) | Guardar cambios y ejecutar los scripts `.sh` | https://git-scm.com |
| Node.js (versión LTS) | Ejecutar la API y sus pruebas | https://nodejs.org |
| Trivy 0.72.0 o posterior | Buscar vulnerabilidades y errores de configuración | https://github.com/aquasecurity/trivy/releases |
| Podman Desktop (o Docker Desktop) | Construir y ejecutar contenedores | https://podman-desktop.io |
| ZAP + Java 21 | Escanear la API en ejecución | https://www.zaproxy.org · https://adoptium.net |
| VS Code | Editar archivos | https://code.visualstudio.com |

⚠ Nunca uses Trivy 0.69.4, 0.69.5 ni 0.69.6: fueron versiones falsas publicadas por atacantes (marzo de 2026).

## Comprueba tu instalación

```bash
./revisar_entorno.sh                 # debe terminar en LISTO
cd api && npm ci && npm run resumen  # debe decir: 9 en verde · 13 en rojo (… 0 funcionales)
```

Las 13 pruebas en rojo son las fallas de la práctica: es lo esperado.
