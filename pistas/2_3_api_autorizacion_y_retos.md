# Controles 2 y 3 · Autorización en la API (obligatorios) + retos opcionales

Trabaja en `api/src/app.js`. Después de cada cambio: `npm run resumen`.
Los `____` son huecos que debes completar; las preguntas **Investiga** van en tu ficha de hallazgo.

**Obligatorio:** Controles 2 y 3 (primera sección).
**Retos opcionales** (solo si terminaste los 4 controles y sus fichas): retos A, C, D y E (al final de este archivo).

---

## Control 2 · Autorización por rol → S02

Y más abajo, **Control 3 · Autorización por objeto (BOLA) → S04**.

**Control 2 (S02) · Autenticado no significa administrador.** Crea un middleware y úsalo en la ruta de administración:

```js
const requiereRol = (rol) => (req, res, next) =>
  req.user?.rol === rol ? next() : res.status(____).json({ error: 'Prohibido' });

app.get('/api/admin/usuarios', autenticar, ____________, (req, res) => { /* … */ });
```

**Control 3 (S04) · BOLA: la cuenta debe ser del usuario del token.** En `/api/cuentas/:id`, el dueño va **en la consulta**:

```js
const id = Number.parseInt(req.params.id, 10);
const c = db.prepare('SELECT id, clabe, saldo FROM cuentas WHERE id = ? AND ________ = ?')
  .get(id, Number(req.user.sub));
if (!c) return res.status(____).json({ error: 'No encontrado' });   // ¿403 o 404? justifica
```

> **Investiga:** OWASP API Security Top 10:2023, riesgo API1 (BOLA). ¿Por qué ningún escáner automático lo detecta?

---

# Retos opcionales

## Reto A · Secreto, token y errores → S05, S06, S07, S08, S09, S14

**1. El secreto sale del entorno, no del código.** Borra `const SECRET = 'secreto123'` y agrega:

```js
function obtenerSecreto() {
  const s = process.env.____;              // nombre de la variable de entorno
  if (!s || s.length < ____) {             // mínimo de caracteres razonable para HS256
    throw new Error('JWT_SECRET ausente o demasiado corto');   // la app NO arranca: "falla cerrada"
  }
  return s;
}
```
Llama a `obtenerSecreto()` **dentro** de `createApp()` y guarda el resultado en `const SECRET`.
Quita `SECRET` del `module.exports`.

**2. El token expira y dice quién lo emitió y para quién.** En `/api/login`:

```js
const token = jwt.sign(
  { sub: String(u.id), usuario: u.usuario, rol: u.rol },
  SECRET,
  { algorithm: 'HS256', expiresIn: '____', issuer: 'credinube-api', audience: 'credinube-portal' }
);                               // ^ S05 exige 1 hora o menos
```

**3. Verificación estricta y error controlado.** Reemplaza el cuerpo de `autenticar`:

```js
function autenticar(req, res, next) {
  const [esquema, token] = (req.headers.authorization || '').split(' ');
  if (esquema !== 'Bearer' || !token) return res.status(____).json({ error: 'No autenticado' });
  try {
    req.user = jwt.verify(token, SECRET, {
      algorithms: [____],                 // lista de algoritmos PERMITIDOS
      issuer: 'credinube-api',
      audience: 'credinube-portal',
    });
    return next();
  } catch {
    return res.status(____).json({ error: 'No autenticado' });   // nunca 500, nunca stack
  }
}
```

**4. El manejador de errores no debe revelar el stack.** Cambia el último `app.use((err, …))` para que
responda `500` con `{ error: 'Error interno' }` y escriba el detalle solo con `console.error`.

> **Investiga:** ¿qué es el ataque "alg: none" en JWT y qué línea de tu código lo impide?

---

## Reto C · Inyección SQL → S10

```js
app.get('/api/clientes', autenticar, (req, res) => {
  const nombre = String(req.query.nombre ?? '');
  // Defensa adicional: lista de permitidos (letras, espacio, punto, apóstrofo, guion), máx. 60
  if (nombre.length > 60 || !/^[\p{L} .'-]*$/u.test(nombre)) {
    return res.status(400).json({ error: 'nombre inválido' });
  }
  // Defensa principal: consulta PARAMETRIZADA (sin concatenar)
  res.json(db.prepare('SELECT id, nombre, ciudad FROM clientes WHERE nombre = ____').all(____));
});
```
Comprueba que la prueba funcional "Ana Ficticia" sigue en verde.

> **Investiga:** ¿por qué una consulta parametrizada impide la inyección aunque el texto traiga comillas?

---

## Reto D · Fuerza bruta → S15 (6 intentos fallidos seguidos → 429)

Aquí no hay código para completar: **diseña tu solución**. Requisitos mínimos:
1. Contar intentos fallidos por usuario (o por IP + usuario) dentro de una ventana de tiempo.
2. Al llegar a 5 fallos, responder `429` sin revisar la contraseña.
3. Reiniciar el contador cuando el login sea exitoso o pase la ventana.

Pista: un `Map` dentro de `createApp()` basta para el laboratorio.

> **Investiga:** ¿qué problema tendría este contador si la API corre en 3 contenedores a la vez? ¿Qué usan las empresas (por ejemplo, `express-rate-limit` con un almacén compartido, o un API Gateway)?

---

## Reto E · Contraseñas (ninguna prueba lo revisa) → hallazgo manual

En `api/src/db.js` las contraseñas se guardan en texto plano. Usa el módulo nativo `crypto` de Node:

```js
const crypto = require('node:crypto');
function hashPassword(plano) {
  const sal = crypto.randomBytes(16);
  const hash = crypto.scryptSync(plano, sal, 64);
  return `scrypt$${sal.toString('hex')}$${hash.toString('hex')}`;
}
// verificarPassword(plano, guardado): separa sal y hash, recalcula con scryptSync
// y compara con crypto.____________(esperado, calculado)   ← comparación en tiempo constante
```
Usa `hashPassword()` al insertar los usuarios y `verificarPassword()` en `/api/login`.

> **Investiga:** ¿por qué no se debe comparar hashes con `===`?
