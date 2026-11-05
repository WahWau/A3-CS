# Fichas de hallazgo · CrediNube · Equipo ___

Integrantes:  A = Daniella Hernández Hernández <3   B = Juan Manuel Díaz Rivas   C = Mauricio Hernández Quintanar

Escribe con tus palabras mientras trabajas. Cada ficha responde tres preguntas:
**¿Qué estaba mal? · ¿A quién afectaba? · ¿Qué evidencia demuestra que lo corregiste?**

---

## Fase 1 · Mapa de la API

Completa la tabla **antes** de buscar fallas: así sabrás qué debería pasar en cada caso.

| Endpoint | ¿Qué hace? | ¿Quién debería poder usarlo? | ¿Qué datos devuelve? |
|---|---|---|---|
| `GET /api/health` | Verifica el estado del servidor  | Administradores y operadores del sistema | status del servidor |
| `POST /api/login` | inicio de sesión para los usuarios |Todos los usuarios | Sólo el token de sesión  |
| `GET /api/cuentas/:id` | Datos bancarios de un usuario específico | Cada usuario debería poder ver su cuenta  | Los datos bancarios del usuario  |
| `GET /api/clientes?nombre=` | Buscador de clientes  | Administradores | Datos del cliente especificado en la búsqueda |
| `GET /api/admin/usuarios` | Lista a los usuarios  | Administradores | Toda la lista de usuarios con su información completa (nombre de usuario, id y rol )  |
| `GET /reportes/buscar?q=` | Buscador de reportes  | Usuarios registras y Administradores | Los reportes que coincidan con la búsqueda |

_¿Qué datos de CrediNube serían los más dañinos si se filtraran? ¿Por qué?_

Las cuentas bancarias e información de los usuarios como sus roles.

---

## Ficha 1 · El contenedor

| Campo | Respuesta |
|---|---|
| Roles | Operador: B · Evidencia: C · Revisor: A |
| **Encontrar** — ¿Qué problemas encontraste en el `Dockerfile` y en la imagen? (lista) | |
| ¿Cómo los encontraste? (lectura del archivo / Trivy con su ID / prueba en vivo) | |
| Evidencia ANTES (archivos en `evidencias/`) | |
| ¿Cuántas vulnerabilidades HIGH y CRITICAL tenía la imagen heredada? | |
| **Interpretar** — ¿Quién podría ver el secreto? ¿Qué podría hacer con él? | |
| ¿Por qué el mismo código es más o menos seguro según cómo se empaqueta? | |
| **Corregir** — ¿Qué cambiaste y por qué? | |
| Commit (código corto de `git log --oneline`) | |
| **Verificar** — ¿Qué evidencia DESPUÉS demuestra que funciona? | |
| ¿Cuántas HIGH y CRITICAL tiene ahora? ¿Por qué no llegó a cero? | |
| ¿Qué NO cubre esta corrección? | |
| Investiga (respuesta y fuente) | |

---

## Ficha 2 · Un usuario normal entra a funciones de administrador (S02)

| Campo | Respuesta |
|---|---|
| Roles | Operador: C · Evidencia: A · Revisor: B |
| **Encontrar** — ¿Qué estaba mal y dónde? (archivo y línea) | |
| ¿Cómo lo encontraste? (prueba, matriz, lectura del código) | |
| Evidencia ANTES | |
| **Interpretar** — ¿Es falla de autenticación o de autorización? ¿Por qué? | |
| ¿A quién afectaba y qué podía pasar? | |
| **Corregir** — ¿Qué cambiaste y por qué? | |
| Commit | |
| **Verificar** — Evidencia DESPUÉS | |
| ¿Qué NO cubre esta corrección? | |

---

## Ficha 3 · Un cliente puede ver la cuenta de otro (BOLA, S04)

| Campo | Respuesta |
|---|---|
| Roles | Operador: A · Evidencia: B · Revisor: C |
| **Encontrar** — ¿Qué estaba mal y dónde? | |
| ¿Cómo lo encontraste? | |
| Evidencia ANTES (matriz y captura de ZAP) | |
| **Interpretar** — ¿De quién eran los datos expuestos? ¿Qué datos? | |
| ¿Respondes 403 o 404 a una cuenta ajena? ¿Por qué? | |
| **Corregir** — ¿Qué cambiaste y por qué? | |
| Commit | |
| **Verificar** — Evidencia DESPUÉS | |
| ¿Qué NO cubre esta corrección? | |
| Investiga (respuesta y fuente) | |

---

## Ficha 4 · XSS reflejado y encabezados de seguridad (S11–S13)

| Campo | Respuesta |
|---|---|
| Roles | Operador: B · Evidencia: C · Revisor: A |
| **Encontrar** — ¿Qué alertas mostró ZAP? (nombre y riesgo) | |
| Evidencia ANTES (reporte ZAP) | |
| **Interpretar** — ¿A quién afecta: al servidor o al usuario que abre el enlace? ¿Qué podría pasar? | |
| **Corregir** — ¿Qué cambiaste y por qué? | |
| Commit | |
| **Verificar** — Evidencia DESPUÉS (reporte ZAP y pruebas S11–S13) | |
| ¿Qué alerta quedó en el reporte DESPUÉS? ¿Es verdadera, falso positivo o informativa? | |
| Investiga (respuesta y fuente) | |

---

## Fase 5 · Comparación de métodos

Marca con ✔ el método que detectó cada hallazgo.

| Hallazgo | Leer el código o el archivo | Trivy | Pruebas automatizadas | Prueba manual (matriz) | ZAP |
|---|---|---|---|---|---|
| Vulnerabilidades (CVE) de la imagen base | | | | | |
| Secreto dentro de la imagen | | | | | |
| Contenedor que corre como root | | | | | |
| Usuario normal en ruta de administrador (S02) | | | | | |
| Cuenta ajena visible (BOLA, S04) | | | | | |
| XSS reflejado (S11) | | | | | |
| Encabezados de seguridad ausentes (S12, S13) | | | | | |

**Conclusión del equipo (3 a 5 líneas):** ¿qué no detecta cada método? ¿Por qué se necesitan varios?

---

## Hallazgos identificados pero NO corregidos

Encontrarlos y explicarlos también cuenta (por ejemplo, el secreto escrito en `app.js` o la inyección SQL).

| Hallazgo | Dónde | ¿Por qué es un riesgo? | ¿Qué lo resolvería? |
|---|---|---|---|
| | | | |

## Bitácora de roles

| Parte | Operador | Evidencia | Revisor |
|---|---|---|---|
| Fase 1 · Reconocer | A | B | C |
| Control 1 · Contenedor | B | C | A |
| Control 2 · Rol de administrador | C | A | B |
| Control 3 · Cuentas ajenas | A | B | C |
| Control 4 · XSS y encabezados | B | C | A |
