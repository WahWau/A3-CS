# CrediNube API · Dockerfile HEREDADO (intencionalmente inseguro)
# Control 1: búscale vulnerabilidades, corrígelo y demuestra la mejora con evidencia.
FROM node:14

WORKDIR /app
COPY . .

ENV JWT_SECRET=secreto123
RUN npm install

EXPOSE 3000
CMD ["node", "src/server.js"]
