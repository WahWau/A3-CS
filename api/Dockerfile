# syntax=docker/dockerfile:1
# =====================================================================
# CONTROL 1 · Contenedor actualizado, sin secretos y sin privilegios de administrador
# Copia esto sobre api/Dockerfile y reemplaza cada ____.
# Reto opcional: fija la imagen por digest (huella única) en lugar de la etiqueta.
# =====================================================================
ARG NODE_IMAGE=node:26-slim       
# Node 26 es la versión LTS actual (junio 2024). Slim es más liviana y segura que la imagen completa.

# ---------- Etapa 1: instalar dependencias ----------
FROM ${NODE_IMAGE} AS deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts && npm cache clean --force
#        ^ PISTA: comando que respeta EXACTAMENTE el package-lock
#                    ^ PISTA: ¿qué dependencias NO necesita producción?

# ---------- Etapa 2: imagen final ----------
FROM ${NODE_IMAGE}
ENV NODE_ENV=production HOST=0.0.0.0 PORT=3000
WORKDIR /app
COPY --from=deps --chown=node:node /app/node_modules ./node_modules
COPY --chown=node:node package.json ./
COPY --chown=node:node src ./src   
# PISTA: copia SOLO la carpeta del código, no todo el proyecto
USER node                             
# PISTA: usuario sin privilegios que ya trae la imagen oficial
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:3000/api/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"
CMD ["node", "src/server.js"]

# PREGUNTA: ¿dónde quedó JWT_SECRET? ¿Cómo llegará al contenedor? (mira docker-compose.yml)

# ---------------------------------------------------------------------
# Crea también api/.dockerignore con al menos estas 4 líneas:
#   ____      (archivo con secretos)
#   ____      (historial de Git)
#   ____      (dependencias locales: se instalan dentro de la imagen)
#   ____      (pruebas: no van a producción)
# ---------------------------------------------------------------------
# Y en docker-compose.yml, dentro del servicio "api", agrega:
#   read_only: true
#   tmpfs: [/tmp]
#   cap_drop: [ALL]
#   security_opt: [no-new-privileges:true]
