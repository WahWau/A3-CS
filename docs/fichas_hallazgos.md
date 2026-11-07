# Fichas de hallazgo · CrediNube · Equipo JDM

Integrantes:  A = Daniella Hernández Hernández   B = Juan Manuel Díaz Rivas   C = Mauricio Hernández Quintanar <3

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
| **Encontrar** — ¿Qué problemas encontraste en el `Dockerfile` y en la imagen? (lista) | Muchas Vulnerabilidades y Expuestos |
| ¿Cómo los encontraste? (lectura del archivo / Trivy con su ID / prueba en vivo) | Con trivy e ID |
| Evidencia ANTES (archivos en `evidencias/`) | [c1_antes_dockerfile.txt](./evidencias/c1_antes_dockerfile.txt) |
| ¿Cuántas vulnerabilidades HIGH y CRITICAL tenía la imagen heredada? | 566: 545 Altas y 21 Críticas |
| **Interpretar** — ¿Quién podría ver el secreto? ¿Qué podría hacer con él? | Cualquiera con acceso a la imagen (se guardan los pasos dockerfile; incluyendo el JWT_SECRET); podría falsificar los tokens de sesión y saltarse la autorización y permisos de la api, recursos, etc. |
| ¿Por qué el mismo código es más o menos seguro según cómo se empaqueta? | Por los secretos filtrados, permisos de usuario, directorios y archivos empaquetados, y configuración general del empaquetado. |
| **Corregir** — ¿Qué cambiaste y por qué? | El dockerfile se arregló, los permisos (node), versiones desactualizadas, se añadió un healthcheck. Los secretos se manejan adecuadamente desde docker-compose.yml. |
| Commit (código corto de `git log --oneline`) | [16289e8](https://github.com/WahWau/A3-CS/tree/16289e8652a5eb34e3cf0931dee8631f66d55701) |
| **Verificar** — ¿Qué evidencia DESPUÉS demuestra que funciona? | Los comandos con podman no encontraron el archivo .env; el usuario es node. |
| ¿Cuántas HIGH y CRITICAL tiene ahora? ¿Por qué no llegó a cero? | 45 altas. Algunas librerías recientes aún tienen vulnerabilidades. |
| ¿Qué NO cubre esta corrección? | Son vulnerabilidades sin parches conocidos, las librerías no tienen versión de fix. |
| Investiga (respuesta y fuente) | Cuando el autor de un paquete npm aún no publica una versión parchada, se puede solucionar temporalmente forzando una versión segura con `override`  (Gomez, M. 2026; xygeni) |

---

## Ficha 2 · Un usuario normal entra a funciones de administrador (S02)

| Campo | Respuesta |
|---|---|
| Roles | Operador: C · Evidencia: A · Revisor: B |
| **Encontrar** — ¿Qué estaba mal y dónde? (archivo y línea) | Falta de validación en el endpoint `admin/usuarios` |
| ¿Cómo lo encontraste? (prueba, matriz, lectura del código) | Fue un error identificado en la matriz de pruebas. |
| Evidencia ANTES (archivos en `evidencias/`) | [f3_matriz_antes.png](https://github.com/WahWau/A3-CS/blob/main/evidencias/f3_matriz_antes.png)  |
| **Interpretar** — ¿Es falla de autenticación o de autorización? ¿Por qué? | Es falta de autorización; sí se solicita un usuario registrado, pero no se valida el rol. |
| ¿A quién afectaba y qué podía pasar? | Los usuarios con una cuenta podían acceder a la información de todos. |
| **Corregir** — ¿Qué cambiaste y por qué? | Se añadió una función en las rutas que valida el rol de administrador cuando se requiere. |
| Commit | [23b232b](https://github.com/WahWau/A3-CS/commit/23b232b58a598b381b01abbfc787d3d1415dd198) |
| ¿Qué NO cubre esta corrección? | [f3_matriz_antes.txt](https://github.com/WahWau/A3-CS/blob/main/evidencias/f3_matriz_antes.txt) |
| **Verificar** — Evidencia DESPUÉS (archivo en `evidencias/`) | [f3_matriz_despues.txt](https://github.com/WahWau/A3-CS/blob/main/evidencias/f3_matriz_despues.txt) |
| ¿Qué NO cubre esta corrección? | Falsificación de tokens. |

---

## Ficha 3 · Un cliente puede ver la cuenta de otro (BOLA, S04)

| Campo | Respuesta |
|---|---|
| Roles | Operador: A · Evidencia: B · Revisor: C |
| **Encontrar** — ¿Qué estaba mal y dónde? | En el endpoint para obtener una cuenta. |
| ¿Cómo lo encontraste? | Con los resultados de la matriz de prueba y el análisis con zap.  |
| Evidencia ANTES (matriz y captura de ZAP) (archivos en `evidencias/`) | [f3_matriz_antes.txt](https://github.com/WahWau/A3-CS/blob/main/evidencias/f3_matriz_antes.txt) y [f3_zap_alertas_antes.png](https://github.com/WahWau/A3-CS/blob/main/evidencias/f3_zap_alertas_antes.png) |
| **Interpretar** — ¿De quién eran los datos expuestos? ¿Qué datos? | En el ejemplo del prueba del usuario Luis (user 102) |
| ¿Respondes 403 o 404 a una cuenta ajena? ¿Por qué? | 404 para no confirmar la existencia de la cuenta 
| **Corregir** — ¿Qué cambiaste y por qué? |validacion en la busqueda de una cuenta ; se compra el usuario eactual con el solcicitado |
| Commit |808dc6b | [808dc6b](https://github.com/WahWau/A3-CS/tree/808dc6be7f3be2bda5fb6672f1e5c15670cd6968) |
| **Verificar** — Evidencia DESPUÉS (archivos en `evidencias/`) | [fichas_hallazgos.md](https://github.com/WahWau/A3-CS/edit/main/docs/fichas_hallazgos.md) |
| ¿Qué NO cubre esta corrección? | Los casos en donde el ID es extraído desde la misma petición. |
| Investiga (respuesta y fuente) | Encontrar el UUID, número o identificador en la petición no es muy complicado, cualquiera puede falsificar la autenticación con acceder a él sin alertar al sistema. Una buena API tiene otros mecanismos para validar las peticiones (OWASP, 2023). |

---

## Ficha 4 · XSS reflejado y encabezados de seguridad (S11–S13)

| Campo | Respuesta |
|---|---|
| Roles | Operador: B · Evidencia: C · Revisor: A |
| **Encontrar** — ¿Qué alertas mostró ZAP? (nombre y riesgo) | Cross Site Scripting (Crítica), CSP: Failure to Define Directive with No Fallback (Medio), Cabecera Content Security Policy (CSP) no configurada (Medio), Falta de cabecera Anti-Clickjacking (Media), El servidor divulga información mediante [...] ""X-Powered-By"" (Bajo), Falta encabezado X-Content-Type-Options (Bajo) |
| Evidencia ANTES (reporte ZAP; archivo en `evidencias/`) | [f3_zap_alertas_antes.png](https://github.com/WahWau/A3-CS/blob/main/evidencias/f3_zap_alertas_antes.png) |
| **Interpretar** — ¿A quién afecta: al servidor o al usuario que abre el enlace? ¿Qué podría pasar? | A la persona que abre el enlace, podría extraer las contraseñas o datos del usuario y redirigirlas a otro sitio. |
| **Corregir** — ¿Qué cambiaste y por qué? | Escapado de caracteres utilizados en scripts e implementación de Helmet. |
| Commit | [df443ec](https://github.com/WahWau/A3-CS/commit/df443ecb5f10fedbd4caae290846b0bd1df5e950) |
| **Verificar** — Evidencia DESPUÉS (reporte ZAP y pruebas S11–S13; archivos en `evidencias/`) | [c4_zap_despues.html](https://github.com/WahWau/A3-CS/blob/main/evidencias/c4_zap_despues.html), [c4_pruebas_despues.txt](https://github.com/WahWau/A3-CS/blob/main/evidencias/c4_pruebas_despues.txt) |
| ¿Qué alerta quedó en el reporte DESPUÉS? ¿Es verdadera, falso positivo o informativa? | Directiva Wildcard, de riesgo medio (ID 10055-4); es verdadera. |
| Investiga (respuesta y fuente) | Ocurre cuando se implementa la cabecera Content-Security-Policy pero no se configura o se hace de forma deficiente (zaproxt.org, 2026). |

---

## Fase 5 · Comparación de métodos

Marca con ✔ el método que detectó cada hallazgo.

| Hallazgo | Leer el código o el archivo | Trivy | Pruebas automatizadas | Prueba manual (matriz) | ZAP |
|---|---|---|---|---|---|
| Vulnerabilidades (CVE) de la imagen base | | ✔ | | | |
| Secreto dentro de la imagen | ✔ | | | | |
| Contenedor que corre como root | | ✔ | | | |
| Usuario normal en ruta de administrador (S02) | | | ✔ | ✔ | |
| Cuenta ajena visible (BOLA, S04) | | | | ✔ | ✔ |
| XSS reflejado (S11) | | | | | ✔ |
| Encabezados de seguridad ausentes (S12, S13) | | | ✔ | | ✔ |

**Conclusión del equipo (3 a 5 líneas):** ¿qué no detecta cada método? ¿Por qué se necesitan varios?
Cada método está limitado a un área o busca vulnerabilidades diferentes: lógica del negocio, parámetros en las respuestas y solicitudes, seguridad en los endpoints, etc. Es importante tener varias herramientas para cubrir el funcionamiento completo del software: desde la imagen y el código hasta la página en vivo.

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
