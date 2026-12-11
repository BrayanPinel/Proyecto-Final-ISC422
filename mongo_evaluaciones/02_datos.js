/* Evaluaciones: un 30% de las matriculas de Citus evalua al docente de su seccion, en el tercer mes del periodo academico. Lee secciones.csv y matriculas.csv de proyecto/compartido. Desde la raiz del repo:
   docker exec mongo mkdir -p /tmp/t/repo
   docker cp ../compartido mongo:/tmp/t/
   docker cp mongo_evaluaciones mongo:/tmp/t/repo/
   docker exec -w /tmp/t/repo mongo mongosh mongodb://localhost:27017/evaluacion mongo_evaluaciones/02_datos.js */
const fs = require('fs');
const carpeta = '../compartido/';
function leerCsv(archivo) {
  const lineas = fs.readFileSync(carpeta + archivo, 'utf8').split(/\r?\n/).filter(l => l.trim() !== '');
  const encabezado = lineas[0].split(',').map(c => c.replace(/"/g, '').trim().toLowerCase());
  return lineas.slice(1).map(l => { const v = l.split(',').map(c => c.replace(/"/g, '').trim()); const fila = {}; encabezado.forEach((c, i) => fila[c] = v[i]); return fila; });
}
const secciones = {};
leerCsv('secciones.csv').forEach(s => secciones[s.id_seccion] = s);
const matriculas = leerCsv('matriculas.csv');
const comentarios = ['Explica bien', 'Muy puntual', 'Deberia dar mas ejemplos', 'Excelente docente', 'Las clases son dificiles de seguir', ''];
db = db.getSiblingDB('evaluacion');
let lote = [];
let total = 0;
matriculas.forEach(m => {
  const s = secciones[m.id_seccion];
  if (!s || Math.random() >= 0.3) return;
  const anio = parseInt(s.cod_periodo.substring(0, 4));
  const pac = parseInt(s.cod_periodo.substring(5));
  const fecha = new Date(Date.UTC(anio, pac * 4 - 2, 1 + Math.floor(Math.random() * 28), 8 + Math.floor(Math.random() * 10), Math.floor(Math.random() * 60)));
  if (fecha > new Date()) return;
  const respuestas = [1, 2, 3, 4, 5].map(p => ({ pregunta: p, puntaje: 2 + Math.floor(Math.random() * 4) }));
  const promedio = Math.round(respuestas.reduce((a, r) => a + r.puntaje, 0) / respuestas.length * 100) / 100;
  const documento = { id_seccion: parseInt(m.id_seccion), cod_periodo: s.cod_periodo, num_empleado: parseInt(s.num_empleado), cuenta_estudiante: m.cuenta_estudiante, fecha: fecha, respuestas: respuestas, promedio: promedio, id_cuestionario: 1 };
  const comentario = comentarios[Math.floor(Math.random() * comentarios.length)];
  if (comentario !== '') documento.comentario = comentario;
  lote.push(documento);
  if (lote.length === 1000) { db.evaluaciones.insertMany(lote); total += lote.length; lote = []; }
});
if (lote.length > 0) { db.evaluaciones.insertMany(lote); total += lote.length; }
print('Evaluaciones insertadas: ' + total);
print('Total en la coleccion: ' + db.evaluaciones.countDocuments());
