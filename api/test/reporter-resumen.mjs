// Reporte corto y legible de las pruebas: una línea por prueba y un resumen final.
// Se usa con:  npm run resumen
// Controles obligatorios de la práctica. Las demás pruebas de seguridad son retos opcionales.
const CONTROL = { S02: 'control 2', S04: 'control 3', S11: 'control 4', S12: 'control 4', S13: 'control 4' };

export default async function* resumen(source) {
  let ok = 0, mal = 0, malSeg = 0, malFun = 0, malObl = 0;
  yield '\nResultado de las pruebas de CrediNube\n\n';
  for await (const ev of source) {
    if (ev.type !== 'test:pass' && ev.type !== 'test:fail') continue;
    const d = ev.data;
    if (d.details?.type === 'suite') continue;
    const id = (d.name.match(/^S\d\d/) || [])[0];
    if (ev.type === 'test:pass') { ok++; yield `  ✔ ${d.name}\n`; continue; }
    mal++;
    if (id) malSeg++; else malFun++;
    if (id && CONTROL[id]) malObl++;
    const err = d.details?.error?.cause ?? d.details?.error;
    let msg = String(err?.message ?? '').split('\n').map(s => s.trim()).filter(Boolean)[0] ?? '';
    if (err && err.operator === 'strictEqual') msg = `respondió ${JSON.stringify(err.actual)}, se esperaba ${JSON.stringify(err.expected)}`;
    if (msg.length > 90) msg = msg.slice(0, 87) + '...';
    const cuando = !id ? '  [¡FUNCIONAL! revisa tu última corrección]' : CONTROL[id] ? `  [${CONTROL[id]}]` : '  [reto opcional]';
    yield `  ✖ ${d.name}${cuando}\n      → ${msg}\n`;
  }
  yield `\nTotal: ${ok} en verde · ${mal} en rojo (${malSeg} de seguridad, ${malFun} funcionales)\n`;
  if (malFun > 0) {
    yield 'ATENCIÓN: una prueba FUNCIONAL está en rojo. Una corrección de seguridad rompió algo que el negocio necesita.\n';
  } else if (malObl > 0) {
    yield `Faltan ${malObl} prueba(s) de los controles obligatorios (S02, S04, S11–S13). Las demás en rojo son retos opcionales.\n`;
  } else if (malSeg > 0) {
    yield 'Controles obligatorios de la API completos ✔. Las pruebas en rojo restantes son retos opcionales.\n';
  } else {
    yield '¡Todas en verde! La API pasa los 22 controles.\n';
  }
}
