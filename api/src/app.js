// CrediNube API · versión HEREDADA (intencionalmente vulnerable).
// Tu misión (controles 2, 3 y 4): encontrar, explicar, corregir y PROBAR cada falla.
// Ejecútala solo en tu equipo (127.0.0.1). Nunca la publiques.
const express = require('express');
const jwt = require('jsonwebtoken');
const { crearBD } = require('./db');
const helmet = require('helmet'); 

const SECRET = 'secreto123'; // TODO revisar

const escaparHTML = (s) => String(s).replace(/[&<>"']/g, (c) => ({
  '&': '&amp;',
  '<': '&lt;',
  '>': '&gt;',
  '"': '&quot;',
  "'": '&#39;',
}[c]));

function createApp() {
  const app = express();
  const db = crearBD();
  app.disable('x-powered-by');        // quita el encabezado que revela "Express"
  app.use(helmet()); 
  app.use(express.json());

  // ---------- Middlewares de autenticación ----------
    function autenticar(req, res, next) {
    const h = req.headers.authorization || '';
    const token = h.replace('Bearer ', '');
    if (!token) return res.status(401).json({ error: 'Falta token' });
    req.user = jwt.verify(token, SECRET); // si falla, lanza excepción
    next();
  }

  const requiereRol = (rol) => (req, res, next) =>
  req.user?.rol === rol ? next() : res.status(403).json({ error: 'Prohibido' });




  // ---------- Salud ----------
  app.get('/api/health', (req, res) => res.json({ status: 'ok' }));

  // ---------- Autenticación ----------
  app.post('/api/login', (req, res) => {
    const { usuario, password } = req.body || {};
    const u = db.prepare('SELECT * FROM usuarios WHERE usuario = ?').get(usuario);
    if (!u || u.password !== password) {
      return res.status(401).json({ error: 'Credenciales inválidas' });
    }
    const token = jwt.sign({ sub: u.id, usuario: u.usuario, rol: u.rol }, SECRET);
    res.json({ token });
  });

  // ---------- Cuentas ----------
  app.get('/api/cuentas/:id', autenticar, (req, res) => {
    const id = Number.parseInt(req.params.id, 10);
    const c = db.prepare('SELECT id, clabe, saldo FROM cuentas WHERE id = ? AND usuario_id = ?')
  .get(id, Number(req.user.sub));
  if (!c) return res.status(404).json({ error: 'No encontrado' }); 
    res.json(c);
  });

  // ---------- Búsqueda de clientes ----------
  app.get('/api/clientes', autenticar, (req, res) => {
    const nombre = req.query.nombre || '';
    const sql = "SELECT id, nombre, ciudad FROM clientes WHERE nombre = '" + nombre + "'";
    res.json(db.prepare(sql).all());
  });

  // ---------- Administración ----------
  app.get('/api/admin/usuarios', autenticar, requiereRol('admin'), (req, res) => {
    res.json(db.prepare('SELECT id, usuario, rol FROM usuarios').all());
  });

  // ---------- Reporte HTML para el portal interno ----------
  app.get('/reportes/buscar', (req, res) => {
    const q = req.query.q || '';
    res.send(`<!doctype html><html><body>
      <h1>Reportes CrediNube</h1>
      <p>Resultados para: ${escaparHTML(q)}</p>
    </body></html>`);
  });

  // ---------- Manejo de errores ----------
  app.use((err, req, res, next) => {
    res.status(500).json({ error: err.message, stack: err.stack });
  });

  return app;
}

module.exports = { createApp, SECRET };
