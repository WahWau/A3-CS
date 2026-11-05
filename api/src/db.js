// CrediNube · base de datos de laboratorio (en memoria, datos 100% ficticios).
// Usa el módulo nativo node:sqlite (Node 22.13+), sin dependencias nativas que compilar.
const { DatabaseSync } = require('node:sqlite');

function crearBD() {
  const db = new DatabaseSync(':memory:');

  db.exec(`
    CREATE TABLE usuarios (
      id       INTEGER PRIMARY KEY,
      usuario  TEXT UNIQUE NOT NULL,
      password TEXT NOT NULL,          -- ⚠ hallazgo heredado: ¿cómo se guarda?
      rol      TEXT NOT NULL CHECK (rol IN ('user','admin'))
    );
    CREATE TABLE cuentas (
      id         INTEGER PRIMARY KEY,
      usuario_id INTEGER NOT NULL REFERENCES usuarios(id),
      clabe      TEXT NOT NULL,
      saldo      REAL NOT NULL
    );
    CREATE TABLE clientes (
      id     INTEGER PRIMARY KEY,
      nombre TEXT NOT NULL,
      ciudad TEXT NOT NULL
    );
  `);

  const insU = db.prepare('INSERT INTO usuarios (id, usuario, password, rol) VALUES (?, ?, ?, ?)');
  insU.run(1, 'admin', 'Admin#2026', 'admin');
  insU.run(2, 'ana',   'Ana#2026',   'user');
  insU.run(3, 'luis',  'Luis#2026',  'user');

  const insC = db.prepare('INSERT INTO cuentas (id, usuario_id, clabe, saldo) VALUES (?, ?, ?, ?)');
  insC.run(101, 2, '000000000000000101', 15200.5);
  insC.run(102, 3, '000000000000000102', 98000.0);

  const insCl = db.prepare('INSERT INTO clientes (nombre, ciudad) VALUES (?, ?)');
  [['Ana Ficticia', 'Monterrey'], ['Luis Ejemplo', 'Puebla'],
   ['Marta Prueba', 'Mérida'], ['Jorge Demo', 'Tlaxcala']].forEach(r => insCl.run(...r));

  return db;
}

module.exports = { crearBD };
