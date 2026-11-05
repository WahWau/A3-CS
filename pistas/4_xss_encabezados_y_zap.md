# Control 4 · XSS reflejado y encabezados de seguridad → pruebas S11, S12, S13

## 1. Escapar la salida HTML (S11 · XSS reflejado)

En `api/src/app.js`, antes de `createApp`, agrega una función que convierta los 5 caracteres peligrosos
en entidades HTML:

```js
const escaparHTML = (s) => String(s).replace(/[&<>"']/g, (c) => ({
  '&': '&amp;',
  '<': '____',
  '>': '____',
  '"': '&quot;',
  "'": '&#39;',
}[c]));
```
Úsala en `/reportes/buscar`:  `<p>Resultados para: ${escaparHTML(q)}</p>`

> **Investiga:** ¿por qué el escapado depende del contexto (dentro de HTML, de un atributo o de JavaScript)?

## 2. Encabezados de seguridad y CSP (S12, S13)

`helmet` ya está en `package.json`. Al inicio de `createApp`, antes de las rutas:

```js
const helmet = require('helmet');        // arriba, junto a los otros require
// …
app.disable('____________');             // quita el encabezado que revela "Express"
app.use(helmet());                       // agrega CSP, X-Content-Type-Options y otros
```

> **Investiga:** abre las herramientas de desarrollador del navegador (pestaña Red) y anota qué
> encabezados agrega `helmet`. Explica en una línea qué hace `Content-Security-Policy` y qué hace
> `X-Content-Type-Options: nosniff`.

## 3. Comprueba

```bash
cd api && npm test                         # S11–S13 en verde
cd .. && ./pruebas_manuales.sh             # la fila XSS debe mostrar &lt;script&gt;
```

## 4. Clasificar alertas de ZAP

| Alerta de ZAP | Riesgo | ¿Verdadero positivo, falso positivo o informativa? | Justificación (1 línea) |
|---|---|---|---|
| | | | |

Pista: una alerta es **falso positivo** si ZAP sospecha algo que, al revisarlo, no ocurre en tu aplicación.
Es **informativa** si describe un dato útil que no es una vulnerabilidad por sí solo.
